import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/images/user_image_store.dart';
import '../../../core/network/api_client.dart';

/// Resultado de um ciclo de sync, para a tela de status.
class SyncReport {
  final int pushed;
  final int rejected;
  final int received;

  /// Conta ainda não vinculada e há pranchas locais: o usuário precisa
  /// escolher entre importá-las ou removê-las (nada foi sincronizado).
  final LinkPlan? needsDecision;

  /// O conteúdo local mudou de dono neste ciclo (pranchas importadas ou
  /// removidas): a tela precisa recarregar.
  final bool linked;

  const SyncReport({
    this.pushed = 0,
    this.rejected = 0,
    this.received = 0,
    this.needsDecision,
    this.linked = false,
  });
}

/// Pranchas do tablet que não estão vinculadas à conta que entrou
/// (criadas sem conta, editadas depois de sair ou vindas de outra conta).
class LinkPlan {
  final List<String> titles;

  /// Quantas existem só neste tablet (criadas ou editadas sem conta). As
  /// demais continuam na conta de onde vieram se forem removidas.
  final int localOnly;

  const LinkPlan({required this.titles, required this.localOnly});

  int get count => titles.length;
}

/// Sync incremental com o backend PIPA (contrato em docs/PORTAL_DESENVOLVIMENTO.md).
///
/// Ciclo: **push** do [Outbox] → **pull** a partir do cursor salvo, repetindo
/// enquanto `hasMore` → download das imagens que faltam.
class SyncService {
  final AppDatabase _db;
  final ApiClient _api;
  final UserImageStore _images;

  /// Cria a prancha inicial (pelo repositório, que já a coloca na fila) e
  /// devolve o id dela.
  final Future<String> Function()? _createStarter;

  static const _pushBatch = 500;
  static const _pullLimit = 500;
  static const _kCursor = 'cursor';
  static const _kAccount = 'account_id';
  static const _kLastAccount = 'last_account_id';
  static const _kStarter = 'starter_board_id';
  static const _uuid = Uuid();

  static final _uuidRe = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  SyncService(this._db, this._api, this._images, {this._createStarter});

  /// [importLocal]: resposta do usuário quando um ciclo anterior devolveu
  /// [SyncReport.needsDecision].
  Future<SyncReport> sync(String userId, {bool? importLocal}) async {
    var linked = false;
    if (await _meta(_kAccount) != userId) {
      final link = await _planLink(userId);
      if (link.plan != null && importLocal == null) {
        return SyncReport(needsDecision: link.plan);
      }
      await _link(userId, link, importLocal: importLocal ?? true);
      linked = true;
    }
    final (pushed, rejected) = await _push();
    final received = await _pull();
    await _prefetchImages();
    return SyncReport(
      pushed: pushed,
      rejected: rejected,
      received: received,
      linked: linked,
    );
  }

  Future<int> pendingCount() async {
    final count = _db.outbox.entityId.count();
    final row = await (_db.selectOnly(
      _db.outbox,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  /// Apaga todo o conteúdo local, inclusive a fila de envio: nada disso
  /// chega ao servidor (a conta continua com as pranchas).
  Future<void> clearLocalData() async {
    await _db.transaction(() async {
      await _db.delete(_db.outbox).go();
      await _db.delete(_db.syncMeta).go();
      await _db.delete(_db.boards).go(); // páginas e botões vão em cascata
    });
    await _images.clear();
  }

  /// Sair da conta: as pranchas ficam no tablet, sem sincronizar. O tablet
  /// lembra de qual conta elas vieram para reconhecê-las se ela voltar.
  Future<void> detach() async {
    final account = await _meta(_kAccount);
    if (account == null) return;
    await _db.transaction(() async {
      await _setMeta(_kLastAccount, account);
      await _deleteMeta(_kAccount);
      await _deleteMeta(_kCursor);
      // Sem conta, tudo é do tablet: compartilhadas viram cópias editáveis
      await _db
          .update(_db.boards)
          .write(const BoardsCompanion(role: Value('OWNER')));
    });
  }

  /// Sem conta e sem nenhuma prancha: cria a prancha inicial. Ela sai da
  /// fila para que "nunca editada" = sem entradas no outbox.
  Future<bool> ensureStarter() async {
    if (_createStarter == null || await _meta(_kAccount) != null) return false;
    final any = await (_db.select(_db.boards)..limit(1)).getSingleOrNull();
    if (any != null) return false;
    final id = await _createStarter();
    await _db.transaction(() async {
      await (_db.delete(_db.outbox)..where((t) => t.boardId.equals(id))).go();
      await _setMeta(_kStarter, id);
    });
    return true;
  }

  /// Sair de uma prancha compartilhada: remove o acesso no servidor e a
  /// apaga deste tablet (sem gerar exclusão no outbox).
  Future<void> leaveBoard(String boardId) async {
    await _api.delete('/boards/$boardId/members/me');
    await _deleteBoardLocally(boardId);
  }

  // ── Vincular o conteúdo local à conta ──────────────────────
  //
  // Regras em docs/PORTAL_PLANO.md, "Uso sem conta (F3.1)".

  Future<_Link> _planLink(String userId) async {
    final current = await _meta(_kAccount);
    if (current != null) {
      // Outra conta entrou sem a anterior ter saído (sessão expirou)
      await _setMeta(_kLastAccount, current);
      await _deleteMeta(_kAccount);
    }
    final last = await _meta(_kLastAccount);
    final starterId = await _meta(_kStarter);

    final server = ((await _api.get('/boards')) as List)
        .cast<Map<String, dynamic>>();
    final serverTitles = {
      for (final b in server) _titleKey(b['title'] as String),
    };

    final changed = {
      for (final r in await _db.select(_db.outbox).get()) r.boardId,
    };
    final link = _Link(
      serverEmpty: server.isEmpty,
      serverTitles: serverTitles,
      neverLinked: last == null,
    );

    for (final b in await _db.select(_db.boards).get()) {
      final edited = changed.contains(b.id);
      if (b.id == starterId && !edited) {
        link.starter = b.id;
      } else if (last == userId && !edited) {
        // Da própria conta, sem alteração: o pull traz a versão atual
        link.ownUnchanged.add(b.id);
      } else {
        link.candidates.add(b);
        if (edited) link.localOnly++;
      }
    }

    // Caso óbvio: quem usava sem conta acabou de criar a conta
    final obvious = last == null && server.isEmpty;
    if (link.candidates.isNotEmpty && !obvious) {
      link.plan = LinkPlan(
        titles: [for (final b in link.candidates) b.title],
        localOnly: link.localOnly,
      );
    }
    return link;
  }

  Future<void> _link(
    String userId,
    _Link link, {
    required bool importLocal,
  }) async {
    final toImport = [
      if (importLocal) ...link.candidates.map((b) => b.id),
      // Prancha inicial nunca editada só vai para uma conta vazia
      if (link.starter != null && link.serverEmpty) link.starter!,
    ];
    final toDelete = [
      ...link.ownUnchanged,
      if (!importLocal) ...link.candidates.map((b) => b.id),
      if (link.starter != null && !link.serverEmpty) link.starter!,
    ];

    await _db.transaction(() async {
      // Exclusões e edições feitas sem conta não são enviadas: o que vai
      // para a conta é recriado abaixo, com ids novos
      await _db.delete(_db.outbox).go();
      for (final id in toDelete) {
        await (_db.delete(_db.boards)..where((t) => t.id.equals(id))).go();
      }
      for (final id in toImport) {
        await _importBoard(id, link.serverTitles, keepIds: link.neverLinked);
      }
      await _deleteMeta(_kStarter);
      await _deleteMeta(_kCursor);
      await _deleteMeta(_kLastAccount);
      await _setMeta(_kAccount, userId);
    });

    // Removeu tudo numa conta vazia: começa da prancha inicial
    if (link.serverEmpty && toImport.isEmpty && _createStarter != null) {
      await _createStarter();
    }
  }

  /// Recria a prancha como prancha própria da conta e a coloca na fila.
  ///
  /// Se o tablet já teve conta, a prancha ganha ids novos: a original (na
  /// conta de onde veio) fica intacta e não há colisão no servidor. Num
  /// tablet que nunca teve conta, nada local existe no servidor e os ids
  /// são mantidos.
  Future<void> _importBoard(
    String boardId,
    Set<String> serverTitles, {
    required bool keepIds,
  }) async {
    String newId(String old) => keepIds ? old : _uuid.v4();
    final board = await (_db.select(
      _db.boards,
    )..where((t) => t.id.equals(boardId))).getSingle();
    final pages = await (_db.select(
      _db.pages,
    )..where((t) => t.boardId.equals(boardId))).get();
    final pageIds = {for (final p in pages) p.id: newId(p.id)};
    final buttons = pages.isEmpty
        ? <ButtonRow>[]
        : await (_db.select(
            _db.buttons,
          )..where((t) => t.pageId.isIn(pageIds.keys))).get();
    final sidebar = await (_db.select(
      _db.sidebarButtons,
    )..where((t) => t.boardId.equals(boardId))).get();

    final newBoardId = newId(boardId);
    final now = DateTime.now();
    final title = serverTitles.contains(_titleKey(board.title))
        ? '${board.title} (versão local)'
        : board.title;
    String? nav(String? pageId) => pageId == null ? null : pageIds[pageId];

    await (_db.delete(_db.boards)..where((t) => t.id.equals(boardId))).go();
    await _db
        .into(_db.boards)
        .insert(
          board.copyWith(
            id: newBoardId,
            title: title,
            role: 'OWNER',
            updatedAt: now,
          ),
        );
    await _queue('board', newBoardId, newBoardId);
    for (final p in pages) {
      final id = pageIds[p.id]!;
      await _db
          .into(_db.pages)
          .insert(
            p.copyWith(
              id: id,
              boardId: newBoardId,
              coverImageRef: Value(_portableImage(p.coverImageRef)),
              updatedAt: now,
            ),
          );
      await _queue('page', id, newBoardId);
    }
    for (final b in buttons) {
      final id = newId(b.id);
      await _db
          .into(_db.buttons)
          .insert(
            b.copyWith(
              id: id,
              pageId: pageIds[b.pageId]!,
              imageRef: Value(_portableImage(b.imageRef)),
              actionNavigateToPageId: Value(nav(b.actionNavigateToPageId)),
              updatedAt: now,
            ),
          );
      await _queue('button', id, newBoardId);
    }
    for (final b in sidebar) {
      final id = newId(b.id);
      await _db
          .into(_db.sidebarButtons)
          .insert(
            b.copyWith(
              id: id,
              boardId: newBoardId,
              imageRef: Value(_portableImage(b.imageRef)),
              actionNavigateToPageId: Value(nav(b.actionNavigateToPageId)),
              updatedAt: now,
            ),
          );
      await _queue('sidebarButton', id, newBoardId);
    }
  }

  /// `image:<id>` pode ser de outra conta (sem permissão de uso): volta a
  /// ser o arquivo em cache, que o push reenvia (o servidor deduplica).
  String? _portableImage(String? ref) {
    if (!UserImageStore.isRemote(ref)) return ref;
    return _images.localFile(ref!)?.path;
  }

  static String _titleKey(String title) => title.trim().toLowerCase();

  Future<void> _queue(String entity, String id, String boardId) async {
    final maxSeq = _db.outbox.seq.max();
    final row = await (_db.selectOnly(
      _db.outbox,
    )..addColumns([maxSeq])).getSingle();
    await _db
        .into(_db.outbox)
        .insertOnConflictUpdate(
          OutboxCompanion.insert(
            entity: entity,
            entityId: id,
            op: 'upsert',
            boardId: boardId,
            seq: (row.read(maxSeq) ?? 0) + 1,
            queuedAt: DateTime.now(),
          ),
        );
  }

  // ── Push ────────────────────────────────────────────────────

  Future<(int, int)> _push() async {
    var pushed = 0;
    var rejected = 0;
    final refetch = <String>{};

    while (true) {
      // Pais antes de filhos: o servidor reordena dentro de um lote, mas não
      // entre lotes (botão num lote anterior ao da página seria recusado)
      final entries =
          await (_db.select(_db.outbox)
                ..orderBy([
                  (t) => OrderingTerm.asc(_entityRank(t)),
                  (t) => OrderingTerm.asc(t.seq),
                ])
                ..limit(_pushBatch))
              .get();
      if (entries.isEmpty) break;

      final changes = <Map<String, dynamic>>[];
      final sent = <OutboxRow>[];
      final dropped = <OutboxRow>[];
      for (final e in entries) {
        final change = await _buildChange(e);
        if (change == null) {
          dropped.add(e);
        } else {
          changes.add(change);
          sent.add(e);
        }
      }

      if (changes.isNotEmpty) {
        final res =
            await _api.post('/sync/push', {'changes': changes})
                as Map<String, dynamic>;
        final results = (res['results'] as List).cast<Map<String, dynamic>>();
        for (var i = 0; i < results.length && i < sent.length; i++) {
          if (results[i]['status'] == 'ok') {
            pushed++;
          } else {
            rejected++;
            refetch.add(sent[i].boardId);
            debugPrint(
              '[Sync] rejeitado ${sent[i].entity} ${sent[i].entityId}: ${results[i]['reason']}',
            );
          }
        }
      }

      // Remove da fila o que foi enviado — exceto o que foi editado de novo
      // durante o envio (seq mudou), que vai no próximo ciclo
      await _db.transaction(() async {
        for (final e in [...sent, ...dropped]) {
          await (_db.delete(_db.outbox)..where(
                (t) =>
                    t.entity.equals(e.entity) &
                    t.entityId.equals(e.entityId) &
                    t.seq.equals(e.seq),
              ))
              .go();
        }
      });
      if (entries.length < _pushBatch) break;
    }

    // Alteração rejeitada (sem permissão, já excluída...): o servidor não
    // reenviará o estado dela no pull incremental, então baixa a prancha inteira
    for (final boardId in refetch) {
      await _refetchBoard(boardId);
    }
    return (pushed, rejected);
  }

  static Expression<int> _entityRank($OutboxTable t) => CaseWhenExpression<int>(
    cases: [
      CaseWhen(t.entity.equals('board'), then: const Constant(0)),
      CaseWhen(t.entity.equals('page'), then: const Constant(1)),
      CaseWhen(t.entity.equals('sidebarButton'), then: const Constant(2)),
    ],
    orElse: const Constant(3),
  );

  /// Monta a alteração a enviar. Null = descartar (registro sumiu ou id inválido).
  Future<Map<String, dynamic>?> _buildChange(OutboxRow e) async {
    if (!_uuidRe.hasMatch(e.entityId)) return null;
    final base = {'entity': e.entity, 'op': e.op, 'id': e.entityId};
    if (e.op == 'delete') return base;

    switch (e.entity) {
      case 'board':
        final r = await (_db.select(
          _db.boards,
        )..where((t) => t.id.equals(e.entityId))).getSingleOrNull();
        if (r == null) return null;
        return {...base, 'board': _boardJson(r)};
      case 'page':
        var r = await (_db.select(
          _db.pages,
        )..where((t) => t.id.equals(e.entityId))).getSingleOrNull();
        if (r == null) return null;
        final cover = await _uploadIfLocal(r.coverImageRef);
        if (cover != r.coverImageRef) {
          await (_db.update(_db.pages)..where((t) => t.id.equals(r!.id))).write(
            PagesCompanion(coverImageRef: Value(cover)),
          );
          r = r.copyWith(coverImageRef: Value(cover));
        }
        return {...base, 'page': _pageJson(r)};
      case 'button':
        var r = await (_db.select(
          _db.buttons,
        )..where((t) => t.id.equals(e.entityId))).getSingleOrNull();
        if (r == null) return null;
        final img = await _uploadIfLocal(r.imageRef);
        if (img != r.imageRef) {
          await (_db.update(_db.buttons)..where((t) => t.id.equals(r!.id)))
              .write(ButtonsCompanion(imageRef: Value(img)));
          r = r.copyWith(imageRef: Value(img));
        }
        return {...base, 'button': _buttonJson(r)};
      case 'sidebarButton':
        var r = await (_db.select(
          _db.sidebarButtons,
        )..where((t) => t.id.equals(e.entityId))).getSingleOrNull();
        if (r == null) return null;
        final img = await _uploadIfLocal(r.imageRef);
        if (img != r.imageRef) {
          await (_db.update(_db.sidebarButtons)
                ..where((t) => t.id.equals(r!.id)))
              .write(SidebarButtonsCompanion(imageRef: Value(img)));
          r = r.copyWith(imageRef: Value(img));
        }
        return {...base, 'sidebarButton': _sidebarJson(r)};
    }
    return null;
  }

  /// Foto local → envia e devolve `image:<id>`. Arquivo sumido ou recusado
  /// pelo servidor (tipo/tamanho) → sem imagem.
  Future<String?> _uploadIfLocal(String? ref) async {
    if (!UserImageStore.isLocalFile(ref)) return ref;
    try {
      return await _images.upload(ref!);
    } on ApiException catch (e) {
      if (e.isNetwork || e.isUnauthorized || e.statusCode >= 500) rethrow;
      debugPrint('[Sync] imagem recusada ($ref): ${e.message}');
      return null;
    }
  }

  // ── Pull ────────────────────────────────────────────────────

  Future<int> _pull() async {
    var cursor = int.tryParse(await _meta(_kCursor) ?? '') ?? 0;
    var received = 0;
    final orphans = _Orphans();

    while (true) {
      final res =
          await _api.get(
                '/sync/changes',
                query: {'cursor': '$cursor', 'limit': '$_pullLimit'},
              )
              as Map<String, dynamic>;
      received += await _applyChanges(res, orphans);
      cursor = (res['cursor'] as num).toInt();
      if (res['hasMore'] != true) break;
    }

    if (orphans.isNotEmpty) {
      debugPrint(
        '[Sync] ${orphans.length} registros sem prancha/página local descartados',
      );
    }
    // Cursor só avança com tudo aplicado: se o app fechar no meio, o próximo
    // pull repete (aplicar de novo é idempotente)
    await _setMeta(_kCursor, '$cursor');
    return received;
  }

  Future<int> _applyChanges(Map<String, dynamic> res, _Orphans orphans) async {
    List<Map<String, dynamic>> list(String key) =>
        ((res[key] as List?) ?? const []).cast<Map<String, dynamic>>();

    final boards = list('boards');
    orphans.pages.addAll(list('pages'));
    orphans.buttons.addAll(list('buttons'));
    orphans.sidebar.addAll(list('sidebarButtons'));
    final revoked = ((res['revokedBoards'] as List?) ?? const [])
        .cast<String>();
    final received =
        boards.length +
        list('pages').length +
        list('buttons').length +
        list('sidebarButtons').length +
        revoked.length;

    await _db.transaction(() async {
      final pending = await _pendingKeys();

      for (final id in revoked) {
        await _deleteBoardLocally(id);
      }

      for (final b in boards) {
        final id = b['id'] as String;
        if (b['deleted'] == true) {
          await _deleteBoardLocally(id);
        } else if (pending.contains(('board', id))) {
          // Edição local ainda não enviada: mantém, mas o papel vem do servidor
          await (_db.update(_db.boards)..where((t) => t.id.equals(id))).write(
            BoardsCompanion(role: Value(b['role'] as String? ?? 'OWNER')),
          );
        } else {
          await _db.into(_db.boards).insertOnConflictUpdate(_boardFromJson(b));
        }
      }

      // Filhos cujo pai ainda não chegou (o pull corta por versão) ficam para
      // a próxima página de resultados. Páginas antes de botões.
      await _applyEach(orphans.pages, (m) => _applyPage(m, pending));
      await _applyEach(orphans.buttons, (m) => _applyButton(m, pending));
      await _applyEach(orphans.sidebar, (m) => _applySidebar(m, pending));
    });
    return received;
  }

  /// Aplica cada item; os que não puderam ser aplicados ficam na lista.
  Future<void> _applyEach(
    List<Map<String, dynamic>> items,
    Future<bool> Function(Map<String, dynamic>) apply,
  ) async {
    final remaining = <Map<String, dynamic>>[];
    for (final m in items) {
      if (!await apply(m)) remaining.add(m);
    }
    items
      ..clear()
      ..addAll(remaining);
  }

  Future<bool> _applyPage(
    Map<String, dynamic> m,
    Set<(String, String)> pending,
  ) async {
    final id = m['id'] as String;
    if (m['deleted'] == true) {
      await (_db.delete(_db.pages)..where((t) => t.id.equals(id))).go();
      await _dropPending('page', id);
      return true;
    }
    if (pending.contains(('page', id))) return true;
    if (!await _hasBoard(m['boardId'] as String)) return false;
    await _db.into(_db.pages).insertOnConflictUpdate(_pageFromJson(m));
    return true;
  }

  Future<bool> _applyButton(
    Map<String, dynamic> m,
    Set<(String, String)> pending,
  ) async {
    final id = m['id'] as String;
    if (m['deleted'] == true) {
      await (_db.delete(_db.buttons)..where((t) => t.id.equals(id))).go();
      await _dropPending('button', id);
      return true;
    }
    if (pending.contains(('button', id))) return true;
    if (!await _hasPage(m['pageId'] as String)) return false;
    await _db.into(_db.buttons).insertOnConflictUpdate(_buttonFromJson(m));
    return true;
  }

  Future<bool> _applySidebar(
    Map<String, dynamic> m,
    Set<(String, String)> pending,
  ) async {
    final id = m['id'] as String;
    if (m['deleted'] == true) {
      await (_db.delete(
        _db.sidebarButtons,
      )..where((t) => t.id.equals(id))).go();
      await _dropPending('sidebarButton', id);
      return true;
    }
    if (pending.contains(('sidebarButton', id))) return true;
    if (!await _hasBoard(m['boardId'] as String)) return false;
    await _db
        .into(_db.sidebarButtons)
        .insertOnConflictUpdate(_sidebarFromJson(m));
    return true;
  }

  Future<Set<(String, String)>> _pendingKeys() async {
    final rows = await _db.select(_db.outbox).get();
    return {for (final r in rows) (r.entity, r.entityId)};
  }

  Future<void> _dropPending(String entity, String id) => (_db.delete(
    _db.outbox,
  )..where((t) => t.entity.equals(entity) & t.entityId.equals(id))).go();

  Future<bool> _hasBoard(String id) async =>
      await (_db.select(
        _db.boards,
      )..where((t) => t.id.equals(id))).getSingleOrNull() !=
      null;

  Future<bool> _hasPage(String id) async =>
      await (_db.select(
        _db.pages,
      )..where((t) => t.id.equals(id))).getSingleOrNull() !=
      null;

  Future<void> _deleteBoardLocally(String boardId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.boards)..where((t) => t.id.equals(boardId))).go();
      await (_db.delete(
        _db.outbox,
      )..where((t) => t.boardId.equals(boardId))).go();
    });
  }

  /// Substitui a prancha local pela versão do servidor (404 = sem acesso).
  Future<void> _refetchBoard(String boardId) async {
    Map<String, dynamic> content;
    try {
      content = await _api.get('/boards/$boardId') as Map<String, dynamic>;
    } on ApiException catch (e) {
      if (e.statusCode == 404) await _deleteBoardLocally(boardId);
      if (e.statusCode != 404) rethrow;
      return;
    }
    List<Map<String, dynamic>> list(String key) =>
        ((content[key] as List?) ?? const []).cast<Map<String, dynamic>>();

    await _db.transaction(() async {
      await _deleteBoardLocally(boardId);
      await _db
          .into(_db.boards)
          .insert(_boardFromJson(content['board'] as Map<String, dynamic>));
      for (final m in list('pages')) {
        await _db.into(_db.pages).insert(_pageFromJson(m));
      }
      for (final m in list('buttons')) {
        await _db.into(_db.buttons).insert(_buttonFromJson(m));
      }
      for (final m in list('sidebarButtons')) {
        await _db.into(_db.sidebarButtons).insert(_sidebarFromJson(m));
      }
    });
  }

  // ── Imagens ─────────────────────────────────────────────────

  /// Baixa as imagens que ainda não estão no tablet, para funcionar offline.
  Future<void> _prefetchImages() async {
    // Na web não há arquivos locais: o navegador baixa e guarda em cache
    if (kIsWeb) return;
    final rows = await _db.customSelect('''
      select image_ref as ref from buttons where image_ref like 'image:%'
      union select image_ref from sidebar_buttons where image_ref like 'image:%'
      union select cover_image_ref from pages where cover_image_ref like 'image:%'
    ''').get();
    for (final r in rows) {
      final ref = r.read<String>('ref');
      if (_images.localFile(ref) == null) await _images.resolve(ref);
    }
  }

  // ── Meta ────────────────────────────────────────────────────

  Future<String?> _meta(String key) async {
    final row = await (_db.select(
      _db.syncMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> _setMeta(String key, String value) => _db
      .into(_db.syncMeta)
      .insertOnConflictUpdate(SyncMetaCompanion.insert(key: key, value: value));

  Future<void> _deleteMeta(String key) =>
      (_db.delete(_db.syncMeta)..where((t) => t.key.equals(key))).go();

  // ── JSON ↔ linhas ───────────────────────────────────────────

  static String _ts(DateTime d) => d.toUtc().toIso8601String();
  static DateTime _date(Object? v) => DateTime.parse(v as String);
  static int? _int(Object? v) => (v as num?)?.toInt();

  Map<String, dynamic> _boardJson(BoardRow r) => {
    'id': r.id,
    'title': r.title,
    'defaultLayoutRows': r.defaultLayoutRows,
    'defaultLayoutCols': r.defaultLayoutCols,
    'showActivityBar': r.showActivityBar,
    'showSidebar': r.showSidebar,
    'sidebarRows': r.sidebarRows,
    'useTu': r.useTu,
    'conjugationLongPress': r.conjugationLongPress,
    'createdAt': _ts(r.createdAt),
  };

  Map<String, dynamic> _pageJson(PageRow r) => {
    'id': r.id,
    'boardId': r.boardId,
    'title': r.title,
    'sortOrder': r.sortOrder,
    'bgColor': r.bgColor,
    'coverImageRef': r.coverImageRef,
    'layoutRows': r.layoutRows,
    'layoutCols': r.layoutCols,
    'createdAt': _ts(r.createdAt),
  };

  Map<String, dynamic> _buttonJson(ButtonRow r) => {
    'id': r.id,
    'pageId': r.pageId,
    'subPageIndex': r.subPageIndex,
    'gridRow': r.gridRow,
    'gridCol': r.gridCol,
    'textDisplay': r.textDisplay,
    'textTts': r.textTts,
    'imageRef': r.imageRef,
    'bgColor': r.bgColor,
    'borderColor': r.borderColor,
    'actionVocalize': r.actionVocalize,
    'actionNavigateToPageId': r.actionNavigateToPageId,
    'conjugateVerb': r.conjugateVerb,
    'createdAt': _ts(r.createdAt),
  };

  Map<String, dynamic> _sidebarJson(SidebarButtonRow r) => {
    'id': r.id,
    'boardId': r.boardId,
    'sortOrder': r.sortOrder,
    'textDisplay': r.textDisplay,
    'textTts': r.textTts,
    'imageRef': r.imageRef,
    'bgColor': r.bgColor,
    'borderColor': r.borderColor,
    'actionVocalize': r.actionVocalize,
    'actionNavigateToPageId': r.actionNavigateToPageId,
    'createdAt': _ts(r.createdAt),
  };

  BoardsCompanion _boardFromJson(Map<String, dynamic> m) =>
      BoardsCompanion.insert(
        id: m['id'] as String,
        title: m['title'] as String,
        defaultLayoutRows: Value(_int(m['defaultLayoutRows'])!),
        defaultLayoutCols: Value(_int(m['defaultLayoutCols'])!),
        showActivityBar: Value(m['showActivityBar'] as bool),
        showSidebar: Value(m['showSidebar'] as bool),
        sidebarRows: Value(_int(m['sidebarRows']) ?? 4),
        useTu: Value(m['useTu'] as bool? ?? false),
        conjugationLongPress: Value(m['conjugationLongPress'] as bool? ?? false),
        role: Value(m['role'] as String? ?? 'OWNER'),
        createdAt: _date(m['createdAt']),
        updatedAt: _date(m['updatedAt']),
      );

  PagesCompanion _pageFromJson(Map<String, dynamic> m) => PagesCompanion.insert(
    id: m['id'] as String,
    boardId: m['boardId'] as String,
    title: m['title'] as String,
    sortOrder: _int(m['sortOrder'])!,
    bgColor: Value(_int(m['bgColor']) ?? 0xFFFFFFFF),
    coverImageRef: Value(m['coverImageRef'] as String?),
    layoutRows: Value(_int(m['layoutRows'])),
    layoutCols: Value(_int(m['layoutCols'])),
    createdAt: _date(m['createdAt']),
    updatedAt: _date(m['updatedAt']),
  );

  ButtonsCompanion _buttonFromJson(Map<String, dynamic> m) =>
      ButtonsCompanion.insert(
        id: m['id'] as String,
        pageId: m['pageId'] as String,
        subPageIndex: Value(_int(m['subPageIndex']) ?? 0),
        gridRow: _int(m['gridRow'])!,
        gridCol: _int(m['gridCol'])!,
        textDisplay: m['textDisplay'] as String,
        textTts: Value(m['textTts'] as String?),
        imageRef: Value(m['imageRef'] as String?),
        bgColor: Value(_int(m['bgColor'])),
        borderColor: Value(_int(m['borderColor'])),
        actionVocalize: Value(m['actionVocalize'] as bool),
        actionNavigateToPageId: Value(m['actionNavigateToPageId'] as String?),
        conjugateVerb: Value(m['conjugateVerb'] as bool? ?? false),
        createdAt: _date(m['createdAt']),
        updatedAt: _date(m['updatedAt']),
      );

  SidebarButtonsCompanion _sidebarFromJson(Map<String, dynamic> m) =>
      SidebarButtonsCompanion.insert(
        id: m['id'] as String,
        boardId: m['boardId'] as String,
        sortOrder: _int(m['sortOrder'])!,
        textDisplay: m['textDisplay'] as String,
        textTts: Value(m['textTts'] as String?),
        imageRef: Value(m['imageRef'] as String?),
        bgColor: Value(_int(m['bgColor'])),
        borderColor: Value(_int(m['borderColor'])),
        actionVocalize: Value(m['actionVocalize'] as bool),
        actionNavigateToPageId: Value(m['actionNavigateToPageId'] as String?),
        createdAt: _date(m['createdAt']),
        updatedAt: _date(m['updatedAt']),
      );
}

/// Classificação das pranchas locais ao vincular uma conta.
class _Link {
  final bool serverEmpty;
  final Set<String> serverTitles;
  final ownUnchanged = <String>[];
  final candidates = <BoardRow>[];
  String? starter;
  int localOnly = 0;
  LinkPlan? plan;

  /// O tablet nunca teve conta: nada local existe no servidor.
  final bool neverLinked;

  _Link({
    required this.serverEmpty,
    required this.serverTitles,
    required this.neverLinked,
  });
}

/// Registros recebidos cujo pai (prancha/página) ainda não existe localmente.
class _Orphans {
  final pages = <Map<String, dynamic>>[];
  final buttons = <Map<String, dynamic>>[];
  final sidebar = <Map<String, dynamic>>[];

  int get length => pages.length + buttons.length + sidebar.length;
  bool get isNotEmpty => length > 0;
}
