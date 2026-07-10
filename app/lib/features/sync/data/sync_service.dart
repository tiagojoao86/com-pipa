import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';

/// Prefixo usado no campo image_ref do Supabase para indicar imagem em Storage.
/// Ex.: "storage:abc123.jpg" → arquivo em user-images/{userId}/abc123.jpg
const _kStoragePrefix = 'storage:';

class SyncService {
  final SupabaseClient _supabase;
  final AppDatabase _db;

  SyncService(this._supabase, this._db);

  // ── API pública ─────────────────────────────────────────────

  /// Pull remoto → local, depois push local → remoto.
  Future<void> sync(String userId) async {
    await pull(userId);
    await push(userId);
  }

  /// Envia todos os dados locais ao Supabase.
  /// Apaga no remoto os registros que não existem mais localmente.
  Future<void> push(String userId) async {
    final imgDir = await _imgDir();

    final boards = await _db.select(_db.boards).get();
    final pages = await _db.select(_db.pages).get();
    final buttons = await _db.select(_db.buttons).get();
    final sbButtons = await _db.select(_db.sidebarButtons).get();

    // Upsert na ordem de dependência (boards antes de pages, etc.)
    if (boards.isNotEmpty) {
      await _supabase.from('boards').upsert(
        boards.map((r) => _boardToMap(r, userId)).toList(),
      );
    }

    if (pages.isNotEmpty) {
      await _supabase.from('pages').upsert(
        pages.map((r) => _pageToMap(r, userId, imgDir)).toList(),
      );
    }

    if (buttons.isNotEmpty) {
      final rows = await Future.wait(
        buttons.map((r) => _buttonToMap(r, userId, imgDir)),
      );
      await _supabase.from('buttons').upsert(rows);
    }

    if (sbButtons.isNotEmpty) {
      final rows = await Future.wait(
        sbButtons.map((r) => _sidebarButtonToMap(r, userId, imgDir)),
      );
      await _supabase.from('sidebar_buttons').upsert(rows);
    }

    // Apaga no remoto o que foi deletado localmente
    await _deleteRemoteOrphans(
      'boards', userId, boards.map((r) => r.id).toList(),
    );
    await _deleteRemoteOrphans(
      'pages', userId, pages.map((r) => r.id).toList(),
    );
    await _deleteRemoteOrphans(
      'buttons', userId, buttons.map((r) => r.id).toList(),
    );
    await _deleteRemoteOrphans(
      'sidebar_buttons', userId, sbButtons.map((r) => r.id).toList(),
    );
  }

  /// Baixa os dados remotos e mescla no local com last-write-wins por updatedAt.
  Future<void> pull(String userId) async {
    final imgDir = await _imgDir();

    // Busca remoto (RLS já filtra por user_id)
    final remoteBoards =
        await _supabase.from('boards').select() as List<dynamic>;
    final remotePages =
        await _supabase.from('pages').select() as List<dynamic>;
    final remoteButtons =
        await _supabase.from('buttons').select() as List<dynamic>;
    final remoteSbButtons =
        await _supabase.from('sidebar_buttons').select() as List<dynamic>;

    // Índices locais por id para comparação de updatedAt
    final localBoards = {
      for (final r in await _db.select(_db.boards).get()) r.id: r
    };
    final localPages = {
      for (final r in await _db.select(_db.pages).get()) r.id: r
    };
    final localButtons = {
      for (final r in await _db.select(_db.buttons).get()) r.id: r
    };
    final localSbButtons = {
      for (final r in await _db.select(_db.sidebarButtons).get()) r.id: r
    };

    await _db.transaction(() async {
      for (final m in remoteBoards.cast<Map<String, dynamic>>()) {
        final remote = DateTime.parse(m['updated_at'] as String);
        final local = localBoards[m['id'] as String]?.updatedAt;
        if (local == null || remote.isAfter(local)) {
          await _db.into(_db.boards).insertOnConflictUpdate(
            BoardsCompanion(
              id: Value(m['id'] as String),
              title: Value(m['title'] as String),
              defaultLayoutRows: Value(m['default_layout_rows'] as int),
              defaultLayoutCols: Value(m['default_layout_cols'] as int),
              showActivityBar: Value(m['show_activity_bar'] as bool),
              showSidebar: Value(m['show_sidebar'] as bool),
              sidebarRows: Value((m['sidebar_rows'] as int?) ?? 4),
              createdAt: Value(DateTime.parse(m['created_at'] as String)),
              updatedAt: Value(remote),
            ),
          );
        }
      }

      for (final m in remotePages.cast<Map<String, dynamic>>()) {
        final remote = DateTime.parse(m['updated_at'] as String);
        final local = localPages[m['id'] as String]?.updatedAt;
        if (local == null || remote.isAfter(local)) {
          final imageRef = await _resolveStorageRef(
            userId, m['cover_image_ref'] as String?, imgDir,
          );
          await _db.into(_db.pages).insertOnConflictUpdate(
            PagesCompanion(
              id: Value(m['id'] as String),
              boardId: Value(m['board_id'] as String),
              title: Value(m['title'] as String),
              sortOrder: Value(m['sort_order'] as int),
              bgColor: Value((m['bg_color'] as int?) ?? 0xFFFFFFFF),
              coverImageRef: Value(imageRef),
              layoutRows: Value(m['layout_rows'] as int?),
              layoutCols: Value(m['layout_cols'] as int?),
              createdAt: Value(DateTime.parse(m['created_at'] as String)),
              updatedAt: Value(remote),
            ),
          );
        }
      }

      for (final m in remoteButtons.cast<Map<String, dynamic>>()) {
        final remote = DateTime.parse(m['updated_at'] as String);
        final local = localButtons[m['id'] as String]?.updatedAt;
        if (local == null || remote.isAfter(local)) {
          final imageRef = await _resolveStorageRef(
            userId, m['image_ref'] as String?, imgDir,
          );
          await _db.into(_db.buttons).insertOnConflictUpdate(
            ButtonsCompanion(
              id: Value(m['id'] as String),
              pageId: Value(m['page_id'] as String),
              subPageIndex: Value(m['sub_page_index'] as int),
              gridRow: Value(m['grid_row'] as int),
              gridCol: Value(m['grid_col'] as int),
              textDisplay: Value(m['text_display'] as String),
              textTts: Value(m['text_tts'] as String?),
              imageRef: Value(imageRef),
              bgColor: Value(m['bg_color'] as int?),
              borderColor: Value(m['border_color'] as int?),
              actionVocalize: Value(m['action_vocalize'] as bool),
              actionNavigateToPageId:
                  Value(m['action_navigate_to_page_id'] as String?),
              createdAt: Value(DateTime.parse(m['created_at'] as String)),
              updatedAt: Value(remote),
            ),
          );
        }
      }

      for (final m in remoteSbButtons.cast<Map<String, dynamic>>()) {
        final remote = DateTime.parse(m['updated_at'] as String);
        final local = localSbButtons[m['id'] as String]?.updatedAt;
        if (local == null || remote.isAfter(local)) {
          final imageRef = await _resolveStorageRef(
            userId, m['image_ref'] as String?, imgDir,
          );
          await _db.into(_db.sidebarButtons).insertOnConflictUpdate(
            SidebarButtonsCompanion(
              id: Value(m['id'] as String),
              boardId: Value(m['board_id'] as String),
              sortOrder: Value(m['sort_order'] as int),
              textDisplay: Value(m['text_display'] as String),
              textTts: Value(m['text_tts'] as String?),
              imageRef: Value(imageRef),
              bgColor: Value(m['bg_color'] as int?),
              borderColor: Value(m['border_color'] as int?),
              actionVocalize: Value(m['action_vocalize'] as bool),
              actionNavigateToPageId:
                  Value(m['action_navigate_to_page_id'] as String?),
              createdAt: Value(DateTime.parse(m['created_at'] as String)),
              updatedAt: Value(remote),
            ),
          );
        }
      }
    });
  }

  // ── Helpers: to-map ─────────────────────────────────────────

  Map<String, dynamic> _boardToMap(BoardRow r, String userId) => {
        'id': r.id,
        'user_id': userId,
        'title': r.title,
        'default_layout_rows': r.defaultLayoutRows,
        'default_layout_cols': r.defaultLayoutCols,
        'show_activity_bar': r.showActivityBar,
        'show_sidebar': r.showSidebar,
        'sidebar_rows': r.sidebarRows,
        'created_at': r.createdAt.toIso8601String(),
        'updated_at': r.updatedAt.toIso8601String(),
      };

  Map<String, dynamic> _pageToMap(PageRow r, String userId, Directory imgDir) =>
      {
        'id': r.id,
        'user_id': userId,
        'board_id': r.boardId,
        'title': r.title,
        'sort_order': r.sortOrder,
        'bg_color': r.bgColor,
        'cover_image_ref': _toStorageRef(r.coverImageRef),
        'layout_rows': r.layoutRows,
        'layout_cols': r.layoutCols,
        'created_at': r.createdAt.toIso8601String(),
        'updated_at': r.updatedAt.toIso8601String(),
      };

  Future<Map<String, dynamic>> _buttonToMap(
    ButtonRow r,
    String userId,
    Directory imgDir,
  ) async {
    final imageRef = await _uploadIfNeeded(userId, r.imageRef, imgDir);
    return {
      'id': r.id,
      'user_id': userId,
      'page_id': r.pageId,
      'sub_page_index': r.subPageIndex,
      'grid_row': r.gridRow,
      'grid_col': r.gridCol,
      'text_display': r.textDisplay,
      'text_tts': r.textTts,
      'image_ref': imageRef,
      'bg_color': r.bgColor,
      'border_color': r.borderColor,
      'action_vocalize': r.actionVocalize,
      'action_navigate_to_page_id': r.actionNavigateToPageId,
      'created_at': r.createdAt.toIso8601String(),
      'updated_at': r.updatedAt.toIso8601String(),
    };
  }

  Future<Map<String, dynamic>> _sidebarButtonToMap(
    SidebarButtonRow r,
    String userId,
    Directory imgDir,
  ) async {
    final imageRef = await _uploadIfNeeded(userId, r.imageRef, imgDir);
    return {
      'id': r.id,
      'user_id': userId,
      'board_id': r.boardId,
      'sort_order': r.sortOrder,
      'text_display': r.textDisplay,
      'text_tts': r.textTts,
      'image_ref': imageRef,
      'bg_color': r.bgColor,
      'border_color': r.borderColor,
      'action_vocalize': r.actionVocalize,
      'action_navigate_to_page_id': r.actionNavigateToPageId,
      'created_at': r.createdAt.toIso8601String(),
      'updated_at': r.updatedAt.toIso8601String(),
    };
  }

  // ── Helpers: image ──────────────────────────────────────────

  /// Converte path local para chave de Storage (sem upload).
  /// Usado em campos sem async (pages.cover_image_ref que raramente tem imagem).
  String? _toStorageRef(String? imageRef) {
    if (imageRef == null) return null;
    if (imageRef.startsWith('assets/')) return imageRef;
    if (imageRef.startsWith(_kStoragePrefix)) return imageRef;
    // local file path → storage:filename
    return '$_kStoragePrefix${p.basename(imageRef)}';
  }

  /// Faz upload do arquivo local para Storage se necessário e retorna a chave.
  Future<String?> _uploadIfNeeded(
    String userId,
    String? imageRef,
    Directory imgDir,
  ) async {
    if (imageRef == null) return null;
    if (imageRef.startsWith('assets/')) return imageRef;
    if (imageRef.startsWith(_kStoragePrefix)) return imageRef;

    // Local file
    final file = File(imageRef);
    if (!file.existsSync()) return null;

    final filename = p.basename(imageRef);
    final storagePath = '$userId/$filename';

    try {
      // Remove antes de reenviar (upsert no storage)
      await _supabase.storage
          .from('user-images')
          .remove([storagePath]);
    } catch (_) {
      // Ignora se não existia
    }

    await _supabase.storage
        .from('user-images')
        .upload(storagePath, file);

    return '$_kStoragePrefix$filename';
  }

  /// Resolve uma chave de Storage para path local, baixando se necessário.
  Future<String?> _resolveStorageRef(
    String userId,
    String? imageRef,
    Directory imgDir,
  ) async {
    if (imageRef == null) return null;
    if (imageRef.startsWith('assets/')) return imageRef;
    if (!imageRef.startsWith(_kStoragePrefix)) return imageRef;

    final filename = imageRef.substring(_kStoragePrefix.length);
    final localPath = p.join(imgDir.path, filename);

    if (File(localPath).existsSync()) return localPath;

    try {
      final bytes = await _supabase.storage
          .from('user-images')
          .download('$userId/$filename');
      await File(localPath).writeAsBytes(bytes);
      return localPath;
    } catch (_) {
      return null;
    }
  }

  Future<Directory> _imgDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'user_images'));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  // ── Helpers: delete orphans ─────────────────────────────────

  Future<void> _deleteRemoteOrphans(
    String table,
    String userId,
    List<String> localIds,
  ) async {
    if (localIds.isEmpty) {
      // Apaga tudo do usuário nessa tabela
      await _supabase.from(table).delete().eq('user_id', userId);
    } else {
      await _supabase
          .from(table)
          .delete()
          .eq('user_id', userId)
          .not('id', 'in', localIds);
    }
  }
}
