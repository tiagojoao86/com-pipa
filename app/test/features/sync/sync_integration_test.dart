// Sync de ponta a ponta contra o backend real (dois "tablets" = dois bancos
// SQLite em memória). Só roda com a API no ar:
//
//   cd deploy && docker compose up -d
//   PIPA_TEST_API=http://localhost:8088 flutter test test/features/sync/sync_integration_test.dart
@Tags(['integration'])
library;

import 'dart:ffi';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pipa/core/database/app_database.dart';
import 'package:pipa/core/images/user_image_store.dart';
import 'package:pipa/core/network/api_client.dart';
import 'package:pipa/core/network/token_store.dart';
import 'package:pipa/features/auth/data/repositories/api_auth_repository.dart';
import 'package:pipa/features/board/data/datasources/board_local_datasource.dart';
import 'package:pipa/features/board/data/repositories/board_repository_impl.dart';
import 'package:pipa/features/board/domain/entities/board.dart';
import 'package:pipa/features/board/domain/entities/board_button.dart';
import 'package:pipa/features/board/domain/entities/board_page.dart';
import 'package:pipa/features/board/domain/entities/sidebar_button.dart';
import 'package:pipa/features/board/starter_board.dart';
import 'package:pipa/features/sync/data/sync_service.dart';
import 'package:sqlite3/open.dart';
import 'package:uuid/uuid.dart';

final _apiUrl = Platform.environment['PIPA_TEST_API'] ?? '';
const _uuid = Uuid();
const _password = 'senha-de-teste-123';

class _MemoryTokenStore extends TokenStore {
  StoredSession? _s;
  @override
  StoredSession? get session => _s;
  @override
  Future<void> load() async {}
  @override
  Future<void> save(StoredSession session) async => _s = session;
  @override
  Future<void> clear() async => _s = null;
}

/// Um tablet: banco local + sessão + sync.
class _Tablet {
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  final tokens = _MemoryTokenStore();
  late final ApiClient api = ApiClient(baseUrl: _apiUrl, tokens: tokens);
  late final ApiAuthRepository auth = ApiAuthRepository(api, tokens);
  late final BoardLocalDatasource ds = BoardLocalDatasource(db);
  late final UserImageStore images;
  late final SyncService sync;

  _Tablet() {
    images = UserImageStore(
      Directory.systemTemp.createTempSync('pipa_img_'),
      api,
    );
    sync = SyncService(
      db,
      api,
      images,
      createStarter: () => createStarterBoard(BoardRepositoryImpl(ds)),
    );
  }

  String get userId => tokens.session!.userId;
  Future<SyncReport> run({bool? importLocal}) =>
      sync.sync(userId, importLocal: importLocal);

  /// Sair da conta como o app faz: desvincula e encerra a sessão.
  Future<void> signOut() async {
    await sync.detach();
    await auth.signOut();
  }

  Future<List<String>> titles() async =>
      [for (final b in await ds.getAllBoards()) b.title]..sort();

  Future<List<String>> serverTitles() async =>
      [for (final b in (await api.get('/boards') as List)) b['title'] as String]
        ..sort();
  Future<void> dispose() async {
    await db.close();
    images.dir.deleteSync(recursive: true);
  }
}

String _email(String who) =>
    '$who-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 20)}@teste.pipa';

Future<String> _newAccount(_Tablet t, String who) async {
  final email = _email(who);
  await t.auth.signUp(email: email, password: _password);
  return email;
}

final _now = DateTime.now();

Board _board(String id, String title) => Board(
  id: id,
  title: title,
  defaultLayoutRows: 3,
  defaultLayoutCols: 4,
  showActivityBar: true,
  showSidebar: true,
  createdAt: _now,
  updatedAt: _now,
);

BoardPage _page(String id, String boardId, String title, int order) =>
    BoardPage(
      id: id,
      boardId: boardId,
      title: title,
      sortOrder: order,
      bgColor: 0xFFFFF9C4,
      createdAt: _now,
      updatedAt: _now,
    );

BoardButton _button(
  String id,
  String pageId,
  String text, {
  int row = 0,
  int col = 0,
  String? nav,
  String? image,
}) => BoardButton(
  id: id,
  pageId: pageId,
  subPageIndex: 0,
  row: row,
  col: col,
  textDisplay: text,
  imageRef: image,
  actionVocalize: true,
  actionNavigateToPageId: nav,
  createdAt: _now,
  updatedAt: _now,
);

/// PNG 1×1 válido (o servidor confere o tipo pelos bytes).
const _png = [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52, //
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4, //
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0xF8,
  0xCF,
  0xC0,
  0xF0, //
  0x1F,
  0x00,
  0x05,
  0x00,
  0x01,
  0xFF,
  0x89,
  0x99,
  0x3D,
  0x1D,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45, //
  0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
];

void main() {
  setUpAll(() {
    if (Platform.isLinux) {
      open.overrideFor(
        OperatingSystem.linux,
        () => DynamicLibrary.open('libsqlite3.so.0'),
      );
    }
  });

  final skip = _apiUrl.isEmpty
      ? 'defina PIPA_TEST_API (ex.: http://localhost:8088)'
      : null;
  final tablets = <_Tablet>[];
  _Tablet tablet() => _Tablet()..also(tablets.add);

  tearDown(() async {
    for (final t in tablets) {
      await t.dispose();
    }
    tablets.clear();
  });

  test(
    'prancha criada offline chega a outro tablet da mesma conta, com foto',
    () async {
      final a = tablet();
      final b = tablet();

      // Conteúdo criado antes do login (como no app hoje)
      final boardId = _uuid.v4(), p1 = _uuid.v4(), p2 = _uuid.v4();
      final photo = File('${a.images.dir.path}/foto.png')
        ..writeAsBytesSync(_png);
      await a.ds.saveBoard(_board(boardId, 'Rotina'));
      await a.ds.savePage(_page(p1, boardId, 'Início', 0));
      await a.ds.savePage(_page(p2, boardId, 'Comida', 1));
      await a.ds.saveButton(
        _button(_uuid.v4(), p1, 'comer', nav: p2, image: photo.path),
      );
      await a.ds.saveSidebarButton(
        SidebarButton(
          id: _uuid.v4(),
          boardId: boardId,
          sortOrder: 0,
          textDisplay: 'início',
          actionVocalize: false,
          actionNavigateToPageId: p1,
          createdAt: _now,
          updatedAt: _now,
        ),
      );

      final email = await _newAccount(a, 'dono');
      final report = await a.run();
      expect(report.pushed, 5);
      expect(report.rejected, 0);
      expect(await a.sync.pendingCount(), 0);

      // A foto local virou referência do servidor
      final sentButton = (await a.ds.getButtonsForPage(p1)).single;
      expect(sentButton.imageRef, startsWith('image:'));

      // Segundo tablet, mesma conta: recebe tudo
      await b.auth.signIn(email: email, password: _password);
      await b.run();
      final board = (await b.ds.getBoardById(boardId))!;
      expect(board.title, 'Rotina');
      expect(board.role, BoardRole.owner);
      expect((await b.ds.getPagesForBoard(boardId)).map((p) => p.title), [
        'Início',
        'Comida',
      ]);
      final got = (await b.ds.getButtonsForPage(p1)).single;
      expect(got.actionNavigateToPageId, p2);
      expect(got.imageRef, sentButton.imageRef);
      expect(
        b.images.localFile(got.imageRef!)!.readAsBytesSync(),
        _png,
        reason: 'imagem baixada para uso offline',
      );
      expect(
        (await b.ds.getSidebarButtonsForBoard(
          boardId,
        )).single.actionNavigateToPageId,
        p1,
      );
    },
    skip: skip,
  );

  test(
    'editor edita no tablet dele e o dono recebe; exclusão também',
    () async {
      final owner = tablet();
      final editor = tablet();
      await _newAccount(owner, 'dono');
      final editorEmail = await _newAccount(editor, 'editor');

      final boardId = _uuid.v4(),
          pageId = _uuid.v4(),
          b1 = _uuid.v4(),
          b2 = _uuid.v4();
      await owner.ds.saveBoard(_board(boardId, 'Compartilhada'));
      await owner.ds.savePage(_page(pageId, boardId, 'Página', 0));
      await owner.ds.saveButton(_button(b1, pageId, 'água'));
      await owner.ds.saveButton(_button(b2, pageId, 'suco', col: 1));
      await owner.run();

      await owner.api.post('/boards/$boardId/members', {
        'email': editorEmail,
        'role': 'EDITOR',
      });
      await editor.run();
      final shared = (await editor.ds.getBoardById(boardId))!;
      expect(shared.role, BoardRole.editor);
      expect(await editor.ds.getButtonsForPage(pageId), hasLength(2));

      // Editor altera um botão e exclui outro
      final agua = (await editor.ds.getButtonsForPage(
        pageId,
      )).firstWhere((b) => b.id == b1);
      await editor.ds.saveButton(
        agua.copyWith(textDisplay: 'água gelada', updatedAt: DateTime.now()),
      );
      await editor.ds.deleteButton(b2);
      final r = await editor.run();
      expect(r.rejected, 0);

      await owner.run();
      final buttons = await owner.ds.getButtonsForPage(pageId);
      expect(buttons.map((b) => b.textDisplay), ['água gelada']);
      expect((await owner.ds.getBoardById(boardId))!.role, BoardRole.owner);
    },
    skip: skip,
  );

  test(
    'leitor: edição local é recusada e a versão do servidor volta',
    () async {
      final owner = tablet();
      final viewer = tablet();
      await _newAccount(owner, 'dono');
      final viewerEmail = await _newAccount(viewer, 'leitor');

      final boardId = _uuid.v4(), pageId = _uuid.v4(), btn = _uuid.v4();
      await owner.ds.saveBoard(_board(boardId, 'Só leitura'));
      await owner.ds.savePage(_page(pageId, boardId, 'Página', 0));
      await owner.ds.saveButton(_button(btn, pageId, 'original'));
      await owner.run();
      await owner.api.post('/boards/$boardId/members', {
        'email': viewerEmail,
        'role': 'VIEWER',
      });

      await viewer.run();
      expect((await viewer.ds.getBoardById(boardId))!.canEdit, isFalse);

      // A interface não deixa, mas simula um dado alterado localmente
      final b = (await viewer.ds.getButtonsForPage(pageId)).single;
      await viewer.ds.saveButton(b.copyWith(textDisplay: 'hackeado'));
      await viewer.ds.deletePage(pageId);
      final r = await viewer.run();
      expect(
        r.rejected,
        1,
        reason: "a exclusão da página já descarta a edição do botão dela",
      );
      expect(
        await viewer.sync.pendingCount(),
        0,
        reason: 'recusada sai da fila',
      );

      // Prancha baixada de novo: página e botão restaurados
      expect(
        (await viewer.ds.getButtonsForPage(pageId)).single.textDisplay,
        'original',
      );

      await owner.run();
      expect(
        (await owner.ds.getButtonsForPage(pageId)).single.textDisplay,
        'original',
      );
    },
    skip: skip,
  );

  test('papel muda e acesso removido: o tablet acompanha', () async {
    final owner = tablet();
    final other = tablet();
    await _newAccount(owner, 'dono');
    final otherEmail = await _newAccount(other, 'outro');

    final boardId = _uuid.v4(), pageId = _uuid.v4();
    await owner.ds.saveBoard(_board(boardId, 'Temporária'));
    await owner.ds.savePage(_page(pageId, boardId, 'Página', 0));
    await owner.run();
    final member =
        await owner.api.post('/boards/$boardId/members', {
              'email': otherEmail,
              'role': 'EDITOR',
            })
            as Map<String, dynamic>;

    await other.run();
    expect((await other.ds.getBoardById(boardId))!.role, BoardRole.editor);

    await owner.api.patch('/boards/$boardId/members/${member['id']}', {
      'role': 'VIEWER',
    });
    await other.run();
    expect((await other.ds.getBoardById(boardId))!.role, BoardRole.viewer);

    await owner.api.delete('/boards/$boardId/members/${member['id']}');
    await other.run();
    expect(await other.ds.getBoardById(boardId), isNull);
    expect(await other.ds.getPagesForBoard(boardId), isEmpty);
  }, skip: skip);

  test('página excluída pelo dono vence a edição do editor', () async {
    final owner = tablet();
    final editor = tablet();
    await _newAccount(owner, 'dono');
    final editorEmail = await _newAccount(editor, 'editor');

    final boardId = _uuid.v4(), pageId = _uuid.v4(), btn = _uuid.v4();
    await owner.ds.saveBoard(_board(boardId, 'Conflito'));
    await owner.ds.savePage(_page(pageId, boardId, 'Página', 0));
    await owner.ds.saveButton(_button(btn, pageId, 'oi'));
    await owner.run();
    await owner.api.post('/boards/$boardId/members', {
      'email': editorEmail,
      'role': 'EDITOR',
    });
    await editor.run();

    // Ao mesmo tempo: dono exclui a página, editor edita o botão dela
    await owner.ds.deletePage(pageId);
    final b = (await editor.ds.getButtonsForPage(pageId)).single;
    await editor.ds.saveButton(b.copyWith(textDisplay: 'olá'));

    await owner.run();
    final r = await editor.run();
    expect(r.rejected, 1);
    expect(await editor.ds.getPageById(pageId), isNull);
    expect(await editor.ds.getButtonsForPage(pageId), isEmpty);
  }, skip: skip);

  // ── Uso sem conta (F3.1) ──────────────────────────────────

  test(
    'sem conta: prancha inicial nasce fora da fila e vai para a conta nova',
    () async {
      final t = tablet();
      expect(await t.sync.ensureStarter(), isTrue);
      expect(await t.sync.ensureStarter(), isFalse, reason: 'só uma vez');
      expect(await t.titles(), ['Minha prancha']);
      expect(await t.sync.pendingCount(), 0, reason: '"nunca editada"');

      await _newAccount(t, 'nova');
      final r = await t.run();
      expect(r.needsDecision, isNull, reason: 'conta vazia: sem pergunta');
      expect(r.rejected, 0);
      expect(await t.serverTitles(), ['Minha prancha']);
      expect(await t.sync.pendingCount(), 0);
    },
    skip: skip,
  );

  test(
    'prancha inicial nunca editada some ao entrar numa conta com pranchas',
    () async {
      final a = tablet();
      final email = await _newAccount(a, 'dona');
      await a.ds.saveBoard(_board(_uuid.v4(), 'Rotina'));
      await a.run();

      final t = tablet();
      await t.sync.ensureStarter();
      await t.auth.signIn(email: email, password: _password);
      final r = await t.run();
      expect(r.needsDecision, isNull);
      expect(await t.titles(), ['Rotina']);
      expect(await t.serverTitles(), ['Rotina']);
    },
    skip: skip,
  );

  test(
    'sem conta → conta com pranchas: pergunta; importar renomeia nome repetido',
    () async {
      final a = tablet();
      final email = await _newAccount(a, 'dona');
      await a.ds.saveBoard(_board(_uuid.v4(), 'Rotina'));
      await a.run();

      final t = tablet();
      final local = _uuid.v4(), page = _uuid.v4();
      await t.ds.saveBoard(_board(local, 'Rotina'));
      await t.ds.savePage(_page(page, local, 'Início', 0));
      await t.ds.saveButton(_button(_uuid.v4(), page, 'comer'));
      await t.ds.saveBoard(_board(_uuid.v4(), 'Escola'));

      await t.auth.signIn(email: email, password: _password);
      final ask = await t.run();
      expect(ask.needsDecision!.count, 2);
      expect(ask.needsDecision!.localOnly, 2);
      expect(await t.serverTitles(), ['Rotina'], reason: 'nada enviado ainda');

      final r = await t.run(importLocal: true);
      expect(r.rejected, 0);
      expect(await t.titles(), ['Escola', 'Rotina', 'Rotina (versão local)']);
      expect(await t.serverTitles(), [
        'Escola',
        'Rotina',
        'Rotina (versão local)',
      ]);
      // Tablet nunca teve conta: ids mantidos
      expect((await t.ds.getBoardById(local))!.title, 'Rotina (versão local)');
      expect(await t.ds.getButtonsForPage(page), hasLength(1));
    },
    skip: skip,
  );

  test(
    'excluir a conta pelo app: senha conferida, tablet volta sem conta',
    () async {
      final a = tablet();
      final email = await _newAccount(a, 'excluir');
      await a.ds.saveBoard(_board(_uuid.v4(), 'Rotina'));
      await a.run();

      await expectLater(
        a.auth.deleteAccount('senha-errada'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Senha incorreta.',
          ),
        ),
      );
      expect(a.auth.currentUser, isNotNull, reason: 'senha errada não exclui');

      await a.auth.deleteAccount(_password);
      expect(a.auth.currentUser, isNull);
      await expectLater(
        a.auth.signIn(email: email, password: _password),
        throwsA(isA<ApiException>()),
      );

      // Como o app faz depois de excluir: limpa o tablet e abre a inicial
      await a.sync.clearLocalData();
      expect(await a.sync.ensureStarter(), isTrue);
      expect(await a.titles(), ['Minha prancha']);
    },
    skip: skip,
  );

  test('sair apagando do aparelho: some do tablet, fica na conta', () async {
    final a = tablet();
    final email = await _newAccount(a, 'sair-apagar');
    await a.ds.saveBoard(_board(_uuid.v4(), 'Rotina'));
    await a.run();
    final photo = File('${a.images.dir.path}/foto.jpg')..writeAsStringSync('x');

    // Como o app faz: limpa o tablet (sem enviar nada) e encerra a sessão
    await a.sync.clearLocalData();
    await a.auth.signOut();
    expect(photo.existsSync(), isFalse, reason: 'fotos saem do tablet');
    expect(await a.sync.ensureStarter(), isTrue);
    expect(await a.titles(), ['Minha prancha']);

    // A conta continua com a prancha e ela volta ao entrar de novo
    final b = tablet();
    await b.auth.signIn(email: email, password: _password);
    expect(await b.serverTitles(), ['Rotina']);
    await a.auth.signIn(email: email, password: _password);
    await a.run(importLocal: false);
    expect(await a.titles(), ['Rotina']);
  }, skip: skip);

  test('remover: pranchas locais somem e a conta não recebe nada', () async {
    final a = tablet();
    final email = await _newAccount(a, 'dona');
    await a.ds.saveBoard(_board(_uuid.v4(), 'Rotina'));
    await a.run();

    final t = tablet();
    await t.ds.saveBoard(_board(_uuid.v4(), 'Escola'));
    await t.auth.signIn(email: email, password: _password);
    expect((await t.run()).needsDecision, isNotNull);

    // Enquanto não decide, o sync automático não faz nada
    expect((await t.run()).needsDecision, isNotNull);

    await t.run(importLocal: false);
    expect(await t.titles(), ['Rotina']);
    expect(await t.serverTitles(), ['Rotina']);
    expect(await t.sync.pendingCount(), 0);
  }, skip: skip);

  test('remover numa conta vazia deixa a prancha inicial', () async {
    final a = tablet();
    await _newAccount(a, 'primeira');
    await a.ds.saveBoard(_board(_uuid.v4(), 'Da primeira'));
    await a.run();
    await a.signOut();

    await _newAccount(a, 'segunda');
    final ask = await a.run();
    expect(ask.needsDecision!.titles, ['Da primeira']);
    expect(ask.needsDecision!.localOnly, 0, reason: 'continua na outra conta');

    await a.run(importLocal: false);
    expect(await a.titles(), ['Minha prancha']);
    await a.run();
    expect(await a.serverTitles(), ['Minha prancha']);
  }, skip: skip);

  test(
    'sair e voltar sem alterar: nada é perguntado e o papel volta',
    () async {
      final owner = tablet();
      final viewer = tablet();
      await _newAccount(owner, 'dono');
      final viewerEmail = await _newAccount(viewer, 'leitor');
      final boardId = _uuid.v4();
      await owner.ds.saveBoard(_board(boardId, 'Compartilhada'));
      await owner.run();
      await owner.api.post('/boards/$boardId/members', {
        'email': viewerEmail,
        'role': 'VIEWER',
      });
      await viewer.run();
      expect((await viewer.ds.getBoardById(boardId))!.role, BoardRole.viewer);

      await viewer.signOut();
      // Sem conta: tudo no tablet é editável
      expect((await viewer.ds.getBoardById(boardId))!.role, BoardRole.owner);

      await viewer.auth.signIn(email: viewerEmail, password: _password);
      final r = await viewer.run();
      expect(r.needsDecision, isNull);
      expect(r.rejected, 0);
      final back = (await viewer.ds.getBoardById(boardId))!;
      expect(back.role, BoardRole.viewer);
      expect(await viewer.titles(), ['Compartilhada']);
    },
    skip: skip,
  );

  test(
    'sair, editar e voltar: a edição vira "(versão local)" e a original fica',
    () async {
      final t = tablet();
      final email = await _newAccount(t, 'dona');
      final boardId = _uuid.v4(), page = _uuid.v4(), btn = _uuid.v4();
      await t.ds.saveBoard(_board(boardId, 'Rotina'));
      await t.ds.savePage(_page(page, boardId, 'Início', 0));
      await t.ds.saveButton(_button(btn, page, 'comer'));
      await t.run();

      await t.signOut();
      final b = (await t.ds.getButtonsForPage(page)).single;
      await t.ds.saveButton(
        b.copyWith(textDisplay: 'comer muito', updatedAt: DateTime.now()),
      );

      await t.auth.signIn(email: email, password: _password);
      final ask = await t.run();
      expect(ask.needsDecision!.count, 1);
      expect(ask.needsDecision!.localOnly, 1);

      final r = await t.run(importLocal: true);
      expect(r.rejected, 0);
      expect(await t.titles(), ['Rotina', 'Rotina (versão local)']);
      expect(
        (await t.ds.getButtonsForPage(page)).single.textDisplay,
        'comer',
        reason: 'original veio do servidor, sem a edição',
      );
      final copy = (await t.ds.getAllBoards()).firstWhere(
        (x) => x.id != boardId,
      );
      final copyPage = (await t.ds.getPagesForBoard(copy.id)).single;
      expect(
        (await t.ds.getButtonsForPage(copyPage.id)).single.textDisplay,
        'comer muito',
      );
      expect(await t.serverTitles(), ['Rotina', 'Rotina (versão local)']);
    },
    skip: skip,
  );

  test(
    'outra conta importa as pranchas da anterior: ids novos e fotos reenviadas',
    () async {
      final t = tablet();
      await _newAccount(t, 'ana');
      final boardId = _uuid.v4(), page = _uuid.v4(), other = _uuid.v4();
      final photo = File('${t.images.dir.path}/foto.png')
        ..writeAsBytesSync(_png);
      await t.ds.saveBoard(_board(boardId, 'Da Ana'));
      await t.ds.savePage(_page(page, boardId, 'Início', 0));
      await t.ds.savePage(_page(other, boardId, 'Outra', 1));
      await t.ds.saveButton(
        _button(_uuid.v4(), page, 'cachorro', image: photo.path, nav: other),
      );
      await t.run();
      final anaRef = (await t.ds.getButtonsForPage(page)).single.imageRef!;
      expect(anaRef, startsWith('image:'));

      // Sessão expira e o Bruno entra (sem logout explícito)
      await t.tokens.clear();
      final bruno = await _newAccount(t, 'bruno');
      final ask = await t.run();
      expect(ask.needsDecision!.titles, ['Da Ana']);

      final r = await t.run(importLocal: true);
      expect(r.rejected, 0);
      final copy = (await t.ds.getAllBoards()).single;
      expect(copy.id, isNot(boardId));
      expect(copy.title, 'Da Ana');
      final pages = await t.ds.getPagesForBoard(copy.id);
      final btn = (await t.ds.getButtonsForPage(pages.first.id)).single;
      expect(btn.imageRef, startsWith('image:'));
      expect(
        btn.actionNavigateToPageId,
        pages.last.id,
        reason: 'navegação remapeada',
      );

      // Outro tablet do Bruno recebe a prancha com a foto
      final t2 = tablet();
      await t2.auth.signIn(email: bruno, password: _password);
      await t2.run();
      final got = (await t2.ds.getButtonsForPage(pages.first.id)).single;
      expect(t2.images.localFile(got.imageRef!)!.readAsBytesSync(), _png);
    },
    skip: skip,
  );

  test('rodar o sync de novo sem mudanças não envia nem recebe nada', () async {
    final t = tablet();
    await _newAccount(t, 'idem');
    await t.ds.saveBoard(_board(_uuid.v4(), 'Uma'));
    await t.run();
    final again = await t.run();
    expect((again.pushed, again.received), (0, 0));
  }, skip: skip);

  test('alteração feita durante o envio não se perde', () async {
    final t = tablet();
    await _newAccount(t, 'durante');
    final boardId = _uuid.v4();
    await t.ds.saveBoard(_board(boardId, 'v1'));
    // Simula edição concorrente: entrada da fila com horário diferente do enviado
    final running = t.run();
    await t.ds.saveBoard(_board(boardId, 'v2'));
    await running;
    await t.run();
    final server = await t.api.get('/boards/$boardId') as Map<String, dynamic>;
    expect((server['board'] as Map)['title'], 'v2');
    expect(await t.sync.pendingCount(), 0);
  }, skip: skip);

  test(
    'cursor salvo: pull incremental após muitos registros (várias páginas)',
    () async {
      final a = tablet();
      final b = tablet();
      final email = await _newAccount(a, 'muitos');
      final boardId = _uuid.v4(), pageId = _uuid.v4();
      await a.ds.saveBoard(_board(boardId, 'Grande'));
      await a.ds.savePage(_page(pageId, boardId, 'Página', 0));
      for (var i = 0; i < 1200; i++) {
        await a.ds.saveButton(
          _button(
            _uuid.v4(),
            pageId,
            'b$i',
            row: i % 16,
            col: (i ~/ 16) % 16,
          ).copyWith(subPageIndex: i ~/ 256),
        );
      }
      // Página editada depois dos botões: no pull ela vem por último, depois
      // dos filhos — testa os "órfãos" esperando o pai entre páginas do pull
      await a.ds.savePage(_page(pageId, boardId, 'Página renomeada', 0));
      await a.run();

      await b.auth.signIn(email: email, password: _password);
      await b.run();
      expect(await b.ds.getButtonsForPage(pageId), hasLength(1200));
      expect((await b.ds.getPageById(pageId))!.title, 'Página renomeada');
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test('pull aplicado não volta para a fila', () async {
    final a = tablet();
    final b = tablet();
    final email = await _newAccount(a, 'fila');
    await a.ds.saveBoard(_board(_uuid.v4(), 'X'));
    await a.run();
    await b.auth.signIn(email: email, password: _password);
    await b.run();
    expect(await b.sync.pendingCount(), 0);
    expect(await b.db.select(b.db.outbox).get(), isEmpty);
    // Papel gravado vindo do servidor
    final row = await b.db.select(b.db.boards).getSingle();
    expect(row.role, 'OWNER');
  }, skip: skip);
}

extension<T> on T {
  void also(void Function(T) f) => f(this);
}
