import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'domain/entities/board.dart';
import 'domain/entities/board_button.dart';
import 'domain/entities/board_page.dart';
import 'domain/entities/sidebar_button.dart';
import 'domain/repositories/board_repository.dart';

class DevSeeder {
  final BoardRepository _repository;
  static const _uuid = Uuid();

  DevSeeder(this._repository);

  Future<void> seed() async {
    final boards = await _repository.getAllBoards();
    if (boards.isNotEmpty) return;

    debugPrint('[DevSeeder] Inserindo dados de teste...');

    final now = DateTime.now();
    final boardId = _uuid.v4();

    await _repository.saveBoard(Board(
      id: boardId,
      title: 'Prancha de Teste',
      defaultLayoutRows: 3,
      defaultLayoutCols: 4,
      showActivityBar: true,
      showSidebar: true,
      createdAt: now,
      updatedAt: now,
    ));

    final page1Id = _uuid.v4();
    await _repository.savePage(BoardPage(
      id: page1Id,
      boardId: boardId,
      title: 'Ações',
      sortOrder: 0,
      bgColor: 0xFFFFFFFF,
      createdAt: now,
      updatedAt: now,
    ));

    final page2Id = _uuid.v4();
    await _repository.savePage(BoardPage(
      id: page2Id,
      boardId: boardId,
      title: 'Sentimentos',
      sortOrder: 1,
      bgColor: 0xFFFFF9C4,
      createdAt: now,
      updatedAt: now,
    ));

    // Página 1, tela 0 — 11 vocalizações + 1 navegação
    final List<(String, int, int, bool, String?)> screen0 = [
      ('comer',        0, 0, true,  null),
      ('beber',        0, 1, true,  null),
      ('dormir',       0, 2, true,  null),
      ('brincar',      0, 3, true,  null),
      ('andar',        1, 0, true,  null),
      ('correr',       1, 1, true,  null),
      ('parar',        1, 2, true,  null),
      ('ajuda',        1, 3, true,  null),
      ('sim',          2, 0, true,  null),
      ('não',          2, 1, true,  null),
      ('mais',         2, 2, true,  null),
      ('sentimentos',  2, 3, false, page2Id),
    ];

    for (final (text, row, col, vocalize, navId) in screen0) {
      await _repository.saveButton(BoardButton(
        id: _uuid.v4(),
        pageId: page1Id,
        subPageIndex: 0,
        row: row,
        col: col,
        textDisplay: text,
        actionVocalize: vocalize,
        actionNavigateToPageId: navId,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // Página 1, tela 1 — testa navegação entre telas
    final List<(String, int, int)> screen1 = [
      ('oi',        0, 0),
      ('obrigado',  0, 1),
      ('por favor', 0, 2),
      ('de nada',   0, 3),
    ];

    for (final (text, row, col) in screen1) {
      await _repository.saveButton(BoardButton(
        id: _uuid.v4(),
        pageId: page1Id,
        subPageIndex: 1,
        row: row,
        col: col,
        textDisplay: text,
        actionVocalize: true,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // Página 2 — sentimentos
    final List<(String, int, int)> feelings = [
      ('feliz',     0, 0),
      ('triste',    0, 1),
      ('com raiva', 0, 2),
      ('com medo',  0, 3),
      ('cansado',   1, 0),
      ('com dor',   1, 1),
    ];

    for (final (text, row, col) in feelings) {
      await _repository.saveButton(BoardButton(
        id: _uuid.v4(),
        pageId: page2Id,
        subPageIndex: 0,
        row: row,
        col: col,
        textDisplay: text,
        actionVocalize: true,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // Sidebar
    await _repository.saveSidebarButton(SidebarButton(
      id: _uuid.v4(),
      boardId: boardId,
      sortOrder: 0,
      textDisplay: 'início',
      actionVocalize: false,
      actionNavigateToPageId: page1Id,
      createdAt: now,
      updatedAt: now,
    ));

    debugPrint('[DevSeeder] Dados de teste inseridos.');
  }
}
