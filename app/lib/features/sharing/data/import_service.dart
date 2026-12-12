import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../board/domain/entities/board.dart';
import '../../board/domain/entities/board_button.dart';
import '../../board/domain/entities/board_page.dart';
import '../../board/domain/entities/sidebar_button.dart';
import '../../board/domain/repositories/board_repository.dart';

const _magic = [0x50, 0x49, 0x50, 0x41];
const _headerSize = 4 + 1 + 16; // magic + version + IV
const _exportKey = String.fromEnvironment('PIPA_EXPORT_KEY');
const _uuid = Uuid();

sealed class ImportResult {}

class ImportedBoard extends ImportResult {
  final Board board;
  ImportedBoard(this.board);
}

class ImportedPage extends ImportResult {
  final BoardPage page;
  ImportedPage(this.page);
}

class BoardImportService {
  final BoardRepository _repository;

  BoardImportService(this._repository);

  Future<ImportResult> importFromBytes(
    Uint8List bytes, {
    String? currentBoardId,
  }) async {
    final json = _decrypt(bytes);
    final data = jsonDecode(json) as Map<String, dynamic>;
    final type = data['type'] as String;

    switch (type) {
      case 'board':
        return _importBoard(data);
      case 'page':
        if (currentBoardId == null) {
          throw Exception('Nenhuma prancha aberta para receber a página.');
        }
        return _importPage(data, currentBoardId);
      default:
        throw Exception('Tipo desconhecido: $type');
    }
  }

  // ── Importar prancha ──────────────────────────────────────────────────────

  Future<ImportedBoard> _importBoard(Map<String, dynamic> data) async {
    final boardData = data['board'] as Map<String, dynamic>;
    final pagesData = (data['pages'] as List<dynamic>).cast<Map<String, dynamic>>();
    final sbData = (data['sidebarButtons'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    final now = DateTime.now();
    final boardId = _uuid.v4();

    final board = Board(
      id: boardId,
      title: boardData['title'] as String,
      defaultLayoutRows: boardData['defaultLayoutRows'] as int,
      defaultLayoutCols: boardData['defaultLayoutCols'] as int,
      showActivityBar: boardData['showActivityBar'] as bool,
      showSidebar: boardData['showSidebar'] as bool,
      sidebarRows: (boardData['sidebarRows'] as int?) ?? 4,
      useTu: boardData['useTu'] as bool? ?? false,
      conjugationLongPress: boardData['conjugationLongPress'] as bool? ?? false,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.saveBoard(board);

    // Cria páginas e monta mapa exportId → novo UUID
    final pageIdMap = <String, String>{};
    final createdPages = <BoardPage>[];
    for (final pd in pagesData) {
      final newId = _uuid.v4();
      pageIdMap[pd['exportId'] as String] = newId;
      final page = BoardPage(
        id: newId,
        boardId: boardId,
        title: pd['title'] as String,
        sortOrder: pd['sortOrder'] as int,
        bgColor: pd['bgColor'] as int,
        layoutRows: pd['layoutRows'] as int?,
        layoutCols: pd['layoutCols'] as int?,
        createdAt: now,
        updatedAt: now,
      );
      await _repository.savePage(page);
      createdPages.add(page);
    }

    // Cria botões com navegação remapeada
    for (int i = 0; i < pagesData.length; i++) {
      final pd = pagesData[i];
      final pageId = createdPages[i].id;
      for (final bd in (pd['buttons'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>()) {
        final imageRef = await _resolveImage(bd);
        final navExportId = bd['actionNavigateToPageId'] as String?;
        await _repository.saveButton(BoardButton(
          id: _uuid.v4(),
          pageId: pageId,
          subPageIndex: bd['subPageIndex'] as int,
          row: bd['row'] as int,
          col: bd['col'] as int,
          textDisplay: bd['textDisplay'] as String,
          textTts: bd['textTts'] as String?,
          imageRef: imageRef,
          bgColor: bd['bgColor'] as int?,
          borderColor: bd['borderColor'] as int?,
          actionVocalize: bd['actionVocalize'] as bool,
          actionNavigateToPageId: navExportId != null ? pageIdMap[navExportId] : null,
          conjugateVerb: bd['conjugateVerb'] as bool? ?? false,
          createdAt: now,
          updatedAt: now,
        ));
      }
    }

    // Cria botões da sidebar
    for (final sd in sbData) {
      final imageRef = await _resolveImage(sd);
      final navExportId = sd['actionNavigateToPageId'] as String?;
      await _repository.saveSidebarButton(SidebarButton(
        id: _uuid.v4(),
        boardId: boardId,
        sortOrder: sd['sortOrder'] as int,
        textDisplay: sd['textDisplay'] as String,
        textTts: sd['textTts'] as String?,
        imageRef: imageRef,
        bgColor: sd['bgColor'] as int?,
        borderColor: sd['borderColor'] as int?,
        actionVocalize: sd['actionVocalize'] as bool,
        actionNavigateToPageId: navExportId != null ? pageIdMap[navExportId] : null,
        createdAt: now,
        updatedAt: now,
      ));
    }

    return ImportedBoard(board);
  }

  // ── Importar página ───────────────────────────────────────────────────────

  Future<ImportedPage> _importPage(Map<String, dynamic> data, String boardId) async {
    final pd = data['page'] as Map<String, dynamic>;
    final buttonsData = (data['buttons'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    final now = DateTime.now();
    final existing = await _repository.getPagesForBoard(boardId);
    final pageId = _uuid.v4();

    final page = BoardPage(
      id: pageId,
      boardId: boardId,
      title: pd['title'] as String,
      sortOrder: existing.length,
      bgColor: pd['bgColor'] as int,
      layoutRows: pd['layoutRows'] as int?,
      layoutCols: pd['layoutCols'] as int?,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.savePage(page);

    for (final bd in buttonsData) {
      final imageRef = await _resolveImage(bd);
      await _repository.saveButton(BoardButton(
        id: _uuid.v4(),
        pageId: pageId,
        subPageIndex: bd['subPageIndex'] as int,
        row: bd['row'] as int,
        col: bd['col'] as int,
        textDisplay: bd['textDisplay'] as String,
        textTts: bd['textTts'] as String?,
        imageRef: imageRef,
        bgColor: bd['bgColor'] as int?,
        borderColor: bd['borderColor'] as int?,
        actionVocalize: bd['actionVocalize'] as bool,
        actionNavigateToPageId: null,
        conjugateVerb: bd['conjugateVerb'] as bool? ?? false,
        createdAt: now,
        updatedAt: now,
      ));
    }

    return ImportedPage(page);
  }

  // ── Crypto ────────────────────────────────────────────────────────────────

  String _decrypt(Uint8List bytes) {
    if (bytes.length < _headerSize) _fail();

    // Verifica magic "PIPA"
    for (int i = 0; i < 4; i++) {
      if (bytes[i] != _magic[i]) _fail();
    }
    // Versão
    if (bytes[4] != 0x01) _fail();

    final iv = enc.IV(bytes.sublist(5, 21));
    final ciphertext = bytes.sublist(21);

    try {
      final key = enc.Key.fromBase64(_exportKey);
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
      return encrypter.decrypt(enc.Encrypted(ciphertext), iv: iv);
    } catch (_) {
      _fail();
    }
  }

  Never _fail() => throw Exception(
      'Arquivo inválido ou gerado por uma versão diferente do PIPA.');

  // ── Imagens ───────────────────────────────────────────────────────────────

  Future<String?> _resolveImage(Map<String, dynamic> data) async {
    final ref = data['imageRef'] as String?;
    if (ref != null && ref.startsWith('assets/')) return ref;

    final imageData = data['imageData'] as String?;
    if (imageData == null) return null;

    final bytes = base64Decode(imageData);
    final dir = await getApplicationDocumentsDirectory();
    final imgDir = Directory(p.join(dir.path, 'user_images'));
    await imgDir.create(recursive: true);
    final file = File(p.join(imgDir.path, '${_uuid.v4()}.jpg'));
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
