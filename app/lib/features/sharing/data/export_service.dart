import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/images/user_image_store.dart';
import '../../board/domain/entities/board.dart';
import '../../board/domain/entities/board_button.dart';
import '../../board/domain/entities/board_page.dart';
import '../../board/domain/entities/sidebar_button.dart';

// Formato do arquivo .pipa:
//   4 bytes  — magic "PIPA"
//   1 byte   — versão (0x01)
//   16 bytes — IV aleatório
//   restante — AES-256-CBC(PKCS7) do JSON UTF-8

const _magic = [0x50, 0x49, 0x50, 0x41]; // "PIPA"
const _version = 0x01;
const _exportKey = String.fromEnvironment('PIPA_EXPORT_KEY');

class BoardExportService {
  final UserImageStore _images;

  BoardExportService(this._images);

  // ── Exportar prancha completa ─────────────────────────────────────────────

  Future<void> shareBoard(
    Board board,
    List<BoardPage> pages,
    Map<String, List<BoardButton>> buttonsByPage,
    List<SidebarButton> sidebarButtons,
  ) async {
    final json = await _buildBoardJson(board, pages, buttonsByPage, sidebarButtons);
    final bytes = _encrypt(json);
    final title = _safeName(board.title);
    await _shareFile(bytes, '$title.pipa', 'Prancha PIPA: ${board.title}');
  }

  // ── Exportar página única ─────────────────────────────────────────────────

  Future<void> sharePage(BoardPage page, List<BoardButton> buttons) async {
    final json = await _buildPageJson(page, buttons);
    final bytes = _encrypt(json);
    final title = _safeName(page.title);
    await _shareFile(bytes, '$title.pipa', 'Página PIPA: ${page.title}');
  }

  // ── JSON builders ─────────────────────────────────────────────────────────

  Future<String> _buildBoardJson(
    Board board,
    List<BoardPage> pages,
    Map<String, List<BoardButton>> buttonsByPage,
    List<SidebarButton> sidebarButtons,
  ) async {
    // Mapeia ID real → exportId estável ("page-0", "page-1", …)
    final pageExportIds = {
      for (int i = 0; i < pages.length; i++) pages[i].id: 'page-$i',
    };

    final pagesJson = <Map<String, dynamic>>[];
    for (int i = 0; i < pages.length; i++) {
      final page = pages[i];
      final buttons = buttonsByPage[page.id] ?? [];
      final buttonsJson = <Map<String, dynamic>>[];
      for (final b in buttons) {
        buttonsJson.add(await _buttonToJson(b, pageExportIds));
      }
      pagesJson.add({
        'exportId': pageExportIds[page.id],
        'title': page.title,
        'sortOrder': page.sortOrder,
        'bgColor': page.bgColor,
        'layoutRows': page.layoutRows,
        'layoutCols': page.layoutCols,
        'buttons': buttonsJson,
      });
    }

    final sbJson = <Map<String, dynamic>>[];
    for (final b in sidebarButtons) {
      sbJson.add(await _sidebarButtonToJson(b, pageExportIds));
    }

    return jsonEncode({
      'version': 1,
      'type': 'board',
      'exportedAt': DateTime.now().toIso8601String(),
      'board': {
        'title': board.title,
        'defaultLayoutRows': board.defaultLayoutRows,
        'defaultLayoutCols': board.defaultLayoutCols,
        'showActivityBar': board.showActivityBar,
        'showSidebar': board.showSidebar,
        'sidebarRows': board.sidebarRows,
        'useTu': board.useTu,
        'conjugationLongPress': board.conjugationLongPress,
      },
      'pages': pagesJson,
      'sidebarButtons': sbJson,
    });
  }

  Future<String> _buildPageJson(BoardPage page, List<BoardButton> buttons) async {
    final buttonsJson = <Map<String, dynamic>>[];
    for (final b in buttons) {
      // Navegação entre páginas não faz sentido em export de página única
      buttonsJson.add(await _buttonToJson(b, {}));
    }
    return jsonEncode({
      'version': 1,
      'type': 'page',
      'exportedAt': DateTime.now().toIso8601String(),
      'page': {
        'title': page.title,
        'bgColor': page.bgColor,
        'layoutRows': page.layoutRows,
        'layoutCols': page.layoutCols,
      },
      'buttons': buttonsJson,
    });
  }

  Future<Map<String, dynamic>> _buttonToJson(
    BoardButton b,
    Map<String, String> pageExportIds,
  ) async {
    return {
      'row': b.row,
      'col': b.col,
      'subPageIndex': b.subPageIndex,
      'textDisplay': b.textDisplay,
      'textTts': b.textTts,
      'imageRef': _isAsset(b.imageRef) ? b.imageRef : null,
      'imageData': await _readImageAsBase64(b.imageRef),
      'bgColor': b.bgColor,
      'borderColor': b.borderColor,
      'actionVocalize': b.actionVocalize,
      'actionNavigateToPageId': b.actionNavigateToPageId != null
          ? pageExportIds[b.actionNavigateToPageId]
          : null,
      'conjugateVerb': b.conjugateVerb,
    };
  }

  Future<Map<String, dynamic>> _sidebarButtonToJson(
    SidebarButton b,
    Map<String, String> pageExportIds,
  ) async {
    return {
      'sortOrder': b.sortOrder,
      'textDisplay': b.textDisplay,
      'textTts': b.textTts,
      'imageRef': _isAsset(b.imageRef) ? b.imageRef : null,
      'imageData': await _readImageAsBase64(b.imageRef),
      'bgColor': b.bgColor,
      'borderColor': b.borderColor,
      'actionVocalize': b.actionVocalize,
      'actionNavigateToPageId': b.actionNavigateToPageId != null
          ? pageExportIds[b.actionNavigateToPageId]
          : null,
    };
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  bool _isAsset(String? ref) => ref != null && ref.startsWith('assets/');

  /// Foto local ou enviada (`image:<id>`, baixada se faltar) vai embutida.
  Future<String?> _readImageAsBase64(String? ref) async {
    if (ref == null || _isAsset(ref)) return null;
    final file = await _images.resolve(ref);
    if (file == null) return null;
    return base64Encode(await file.readAsBytes());
  }

  Uint8List _encrypt(String json) {
    assert(_exportKey.isNotEmpty, 'PIPA_EXPORT_KEY não definido no build');
    final key = enc.Key.fromBase64(_exportKey);
    final iv = enc.IV.fromSecureRandom(16);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final encrypted = encrypter.encrypt(json, iv: iv);
    return Uint8List.fromList([..._magic, _version, ...iv.bytes, ...encrypted.bytes]);
  }

  Future<void> _shareFile(Uint8List bytes, String filename, String subject) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, filename));
    await file.writeAsBytes(bytes);
    await Share.shareXFiles([XFile(file.path)], subject: subject);
  }

  String _safeName(String name) =>
      name.replaceAll(RegExp(r'[^\w\s-]'), '').trim().replaceAll(' ', '_');
}
