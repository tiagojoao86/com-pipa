import 'dart:ffi';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart';
import 'package:pipa/core/database/app_database.dart';
import 'package:pipa/features/board/data/datasources/board_local_datasource.dart';
import 'package:pipa/features/board/data/repositories/board_repository_impl.dart';
import 'package:pipa/features/board/domain/entities/board.dart';
import 'package:pipa/features/board/domain/entities/board_button.dart';
import 'package:pipa/features/board/domain/entities/board_page.dart';
import 'package:pipa/features/board/domain/entities/sidebar_button.dart';
import 'package:pipa/features/board/domain/repositories/board_repository.dart';
import 'package:uuid/uuid.dart';

void main() {
  setUpAll(() {
    if (Platform.isLinux) {
      open.overrideFor(
        OperatingSystem.linux,
        () => DynamicLibrary.open('libsqlite3.so.0'),
      );
    }
  });

  late AppDatabase db;
  late BoardRepository repo;
  const uuid = Uuid();

  final now = DateTime(2026, 6, 15);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BoardRepositoryImpl(BoardLocalDatasource(db));
  });

  tearDown(() async => db.close());

  Board makeBoard({String? id, String title = 'Teste'}) => Board(
        id: id ?? uuid.v4(),
        title: title,
        defaultLayoutRows: 3,
        defaultLayoutCols: 4,
        showActivityBar: true,
        showSidebar: true,
        createdAt: now,
        updatedAt: now,
      );

  BoardPage makePage(
    String boardId, {
    String? id,
    String title = 'Página',
    int sortOrder = 0,
  }) =>
      BoardPage(
        id: id ?? uuid.v4(),
        boardId: boardId,
        title: title,
        sortOrder: sortOrder,
        bgColor: 0xFFFFFFFF,
        createdAt: now,
        updatedAt: now,
      );

  BoardButton makeButton(
    String pageId, {
    String? id,
    int subPageIndex = 0,
    int row = 0,
    int col = 0,
    String text = 'botão',
    bool vocalize = true,
    String? navPageId,
  }) =>
      BoardButton(
        id: id ?? uuid.v4(),
        pageId: pageId,
        subPageIndex: subPageIndex,
        row: row,
        col: col,
        textDisplay: text,
        actionVocalize: vocalize,
        actionNavigateToPageId: navPageId,
        createdAt: now,
        updatedAt: now,
      );

  // ─────────────────────────────────────────────
  group('Board', () {
    test('salva e lê uma prancha', () async {
      final board = makeBoard(title: 'Minha Prancha');
      await repo.saveBoard(board);

      final loaded = await repo.getBoardById(board.id);
      expect(loaded?.title, 'Minha Prancha');
      expect(loaded?.defaultLayoutRows, 3);
      expect(loaded?.showActivityBar, true);
    });

    test('lista todas as pranchas', () async {
      await repo.saveBoard(makeBoard(title: 'A'));
      await repo.saveBoard(makeBoard(title: 'B'));

      final boards = await repo.getAllBoards();
      expect(boards.length, 2);
    });

    test('atualiza prancha com mesmo id', () async {
      final board = makeBoard(title: 'Original');
      await repo.saveBoard(board);
      await repo.saveBoard(board.copyWith(title: 'Atualizada'));

      final loaded = await repo.getBoardById(board.id);
      expect(loaded?.title, 'Atualizada');
    });

    test('exclui prancha', () async {
      final board = makeBoard();
      await repo.saveBoard(board);
      await repo.deleteBoard(board.id);

      expect(await repo.getBoardById(board.id), isNull);
    });

    test('retorna null para id inexistente', () async {
      expect(await repo.getBoardById('nao-existe'), isNull);
    });
  });

  // ─────────────────────────────────────────────
  group('Page', () {
    late Board board;

    setUp(() async {
      board = makeBoard();
      await repo.saveBoard(board);
    });

    test('salva e lê páginas de uma prancha', () async {
      await repo.savePage(makePage(board.id, title: 'Ações'));

      final pages = await repo.getPagesForBoard(board.id);
      expect(pages.length, 1);
      expect(pages.first.title, 'Ações');
    });

    test('páginas retornam ordenadas por sortOrder', () async {
      await repo.savePage(makePage(board.id, title: 'C', sortOrder: 2));
      await repo.savePage(makePage(board.id, title: 'A', sortOrder: 0));
      await repo.savePage(makePage(board.id, title: 'B', sortOrder: 1));

      final titles = (await repo.getPagesForBoard(board.id))
          .map((p) => p.title)
          .toList();
      expect(titles, ['A', 'B', 'C']);
    });

    test('reordena páginas', () async {
      final p1 = makePage(board.id, title: 'Primeira', sortOrder: 0);
      final p2 = makePage(board.id, title: 'Segunda', sortOrder: 1);
      await repo.savePage(p1);
      await repo.savePage(p2);

      await repo.reorderPages(board.id, [p2.id, p1.id]);

      final pages = await repo.getPagesForBoard(board.id);
      expect(pages.first.title, 'Segunda');
      expect(pages.last.title, 'Primeira');
    });

    test('exclui página', () async {
      final page = makePage(board.id);
      await repo.savePage(page);
      await repo.deletePage(page.id);

      expect(await repo.getPagesForBoard(board.id), isEmpty);
    });

    test('excluir prancha exclui páginas em cascade', () async {
      final page = makePage(board.id);
      await repo.savePage(page);
      await repo.deleteBoard(board.id);

      expect(await repo.getPageById(page.id), isNull);
    });
  });

  // ─────────────────────────────────────────────
  group('Button', () {
    late Board board;
    late BoardPage page;

    setUp(() async {
      board = makeBoard();
      await repo.saveBoard(board);
      page = makePage(board.id);
      await repo.savePage(page);
    });

    test('salva e lê botões de uma página', () async {
      await repo.saveButton(makeButton(page.id, text: 'comer'));

      final buttons = await repo.getButtonsForPage(page.id);
      expect(buttons.length, 1);
      expect(buttons.first.textDisplay, 'comer');
    });

    test('botões ordenados por subPageIndex → row → col', () async {
      await repo.saveButton(
          makeButton(page.id, subPageIndex: 1, row: 0, col: 0, text: 'D'));
      await repo.saveButton(
          makeButton(page.id, subPageIndex: 0, row: 1, col: 0, text: 'C'));
      await repo.saveButton(
          makeButton(page.id, subPageIndex: 0, row: 0, col: 1, text: 'B'));
      await repo.saveButton(
          makeButton(page.id, subPageIndex: 0, row: 0, col: 0, text: 'A'));

      final texts = (await repo.getButtonsForPage(page.id))
          .map((b) => b.textDisplay)
          .toList();
      expect(texts, ['A', 'B', 'C', 'D']);
    });

    test('botões de telas diferentes ficam separados', () async {
      await repo.saveButton(
          makeButton(page.id, subPageIndex: 0, text: 'tela 0'));
      await repo.saveButton(
          makeButton(page.id, subPageIndex: 1, text: 'tela 1'));

      final buttons = await repo.getButtonsForPage(page.id);
      expect(buttons.where((b) => b.subPageIndex == 0).length, 1);
      expect(buttons.where((b) => b.subPageIndex == 1).length, 1);
    });

    test('persiste todos os campos do botão', () async {
      final button = BoardButton(
        id: uuid.v4(),
        pageId: page.id,
        subPageIndex: 0,
        row: 1,
        col: 2,
        textDisplay: 'exibido',
        textTts: 'falado',
        imageRef: 'assets/image-bank/comer.webp',
        bgColor: 0xFFFF0000,
        borderColor: 0xFF0000FF,
        actionVocalize: true,
        actionNavigateToPageId: null,
        createdAt: now,
        updatedAt: now,
      );
      await repo.saveButton(button);

      final loaded = (await repo.getButtonsForPage(page.id)).first;
      expect(loaded.textTts, 'falado');
      expect(loaded.imageRef, 'assets/image-bank/comer.webp');
      expect(loaded.bgColor, 0xFFFF0000);
      expect(loaded.borderColor, 0xFF0000FF);
      expect(loaded.row, 1);
      expect(loaded.col, 2);
    });

    test('excluir página exclui botões em cascade', () async {
      await repo.saveButton(makeButton(page.id));
      await repo.deletePage(page.id);

      expect(await repo.getButtonsForPage(page.id), isEmpty);
    });

    test('excluir botão individualmente', () async {
      final b1 = makeButton(page.id, col: 0, text: 'A');
      final b2 = makeButton(page.id, col: 1, text: 'B');
      await repo.saveButton(b1);
      await repo.saveButton(b2);

      await repo.deleteButton(b1.id);

      final buttons = await repo.getButtonsForPage(page.id);
      expect(buttons.length, 1);
      expect(buttons.first.textDisplay, 'B');
    });
  });

  // ─────────────────────────────────────────────
  group('SidebarButton', () {
    late Board board;

    setUp(() async {
      board = makeBoard();
      await repo.saveBoard(board);
    });

    test('salva e lê botões da sidebar', () async {
      final button = SidebarButton(
        id: uuid.v4(),
        boardId: board.id,
        sortOrder: 0,
        textDisplay: 'início',
        actionVocalize: false,
        createdAt: now,
        updatedAt: now,
      );
      await repo.saveSidebarButton(button);

      final buttons = await repo.getSidebarButtonsForBoard(board.id);
      expect(buttons.length, 1);
      expect(buttons.first.textDisplay, 'início');
    });

    test('excluir prancha exclui sidebar em cascade', () async {
      await repo.saveSidebarButton(SidebarButton(
        id: uuid.v4(),
        boardId: board.id,
        sortOrder: 0,
        textDisplay: 'início',
        actionVocalize: false,
        createdAt: now,
        updatedAt: now,
      ));

      await repo.deleteBoard(board.id);

      expect(await repo.getSidebarButtonsForBoard(board.id), isEmpty);
    });

    test('excluir página tira a navegação de quem levava a ela', () async {
      final home = makePage(board.id, title: 'Início');
      final food = makePage(board.id, title: 'Comida', sortOrder: 1);
      await repo.savePage(home);
      await repo.savePage(food);
      final goFood = makeButton(home.id, text: 'comida', navPageId: food.id);
      final stays = makeButton(home.id, col: 1, text: 'casa', navPageId: home.id);
      await repo.saveButton(goFood);
      await repo.saveButton(stays);
      final side = SidebarButton(
        id: uuid.v4(),
        boardId: board.id,
        sortOrder: 0,
        textDisplay: 'comida',
        actionVocalize: false,
        actionNavigateToPageId: food.id,
        createdAt: now,
        updatedAt: now,
      );
      await repo.saveSidebarButton(side);
      await db.delete(db.outbox).go();

      await repo.deletePage(food.id);

      final buttons = await repo.getButtonsForPage(home.id);
      expect(
        buttons.firstWhere((b) => b.id == goFood.id).actionNavigateToPageId,
        isNull,
      );
      expect(
        buttons.firstWhere((b) => b.id == stays.id).actionNavigateToPageId,
        home.id,
      );
      final sidebar = await repo.getSidebarButtonsForBoard(board.id);
      expect(sidebar.single.actionNavigateToPageId, isNull);

      // As mudanças vão para o servidor no próximo sync
      final queued = await db.select(db.outbox).get();
      expect(
        queued.map((o) => '${o.entity}:${o.op}:${o.entityId}'),
        containsAll([
          'page:delete:${food.id}',
          'button:upsert:${goFood.id}',
          'sidebarButton:upsert:${side.id}',
        ]),
      );
    });
  });
}
