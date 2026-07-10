import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/board.dart';
import '../../domain/entities/board_button.dart';
import '../../domain/entities/board_page.dart';
import '../../domain/entities/sidebar_button.dart';

class BoardLocalDatasource {
  final AppDatabase _db;

  BoardLocalDatasource(this._db);

  // BOARDS

  Future<List<Board>> getAllBoards() async {
    final rows = await _db.select(_db.boards).get();
    return rows.map(_toBoard).toList();
  }

  Future<Board?> getBoardById(String id) async {
    final row = await (_db.select(_db.boards)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row != null ? _toBoard(row) : null;
  }

  Future<void> saveBoard(Board board) async {
    await _db.into(_db.boards).insertOnConflictUpdate(BoardsCompanion(
          id: Value(board.id),
          title: Value(board.title),
          defaultLayoutRows: Value(board.defaultLayoutRows),
          defaultLayoutCols: Value(board.defaultLayoutCols),
          showActivityBar: Value(board.showActivityBar),
          showSidebar: Value(board.showSidebar),
          sidebarRows: Value(board.sidebarRows),
          createdAt: Value(board.createdAt),
          updatedAt: Value(board.updatedAt),
        ));
  }

  Future<void> deleteBoard(String id) async {
    await (_db.delete(_db.boards)..where((t) => t.id.equals(id))).go();
  }

  // PAGES

  Future<List<BoardPage>> getPagesForBoard(String boardId) async {
    final rows = await (_db.select(_db.pages)
          ..where((t) => t.boardId.equals(boardId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    return rows.map(_toPage).toList();
  }

  Future<BoardPage?> getPageById(String id) async {
    final row = await (_db.select(_db.pages)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row != null ? _toPage(row) : null;
  }

  Future<void> savePage(BoardPage page) async {
    await _db.into(_db.pages).insertOnConflictUpdate(PagesCompanion(
          id: Value(page.id),
          boardId: Value(page.boardId),
          title: Value(page.title),
          sortOrder: Value(page.sortOrder),
          bgColor: Value(page.bgColor),
          coverImageRef: Value(page.coverImageRef),
          layoutRows: Value(page.layoutRows),
          layoutCols: Value(page.layoutCols),
          createdAt: Value(page.createdAt),
          updatedAt: Value(page.updatedAt),
        ));
  }

  Future<void> deletePage(String id) async {
    await (_db.delete(_db.pages)..where((t) => t.id.equals(id))).go();
  }

  Future<void> reorderPages(String boardId, List<String> orderedPageIds) async {
    await _db.transaction(() async {
      for (int i = 0; i < orderedPageIds.length; i++) {
        await (_db.update(_db.pages)
              ..where((t) => t.id.equals(orderedPageIds[i])))
            .write(PagesCompanion(sortOrder: Value(i)));
      }
    });
  }

  // BUTTONS

  Future<List<BoardButton>> getButtonsForPage(String pageId) async {
    final rows = await (_db.select(_db.buttons)
          ..where((t) => t.pageId.equals(pageId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.subPageIndex),
            (t) => OrderingTerm.asc(t.gridRow),
            (t) => OrderingTerm.asc(t.gridCol),
          ]))
        .get();
    return rows.map(_toButton).toList();
  }

  Future<void> saveButton(BoardButton button) async {
    await _db.into(_db.buttons).insertOnConflictUpdate(ButtonsCompanion(
          id: Value(button.id),
          pageId: Value(button.pageId),
          subPageIndex: Value(button.subPageIndex),
          gridRow: Value(button.row),
          gridCol: Value(button.col),
          textDisplay: Value(button.textDisplay),
          textTts: Value(button.textTts),
          imageRef: Value(button.imageRef),
          bgColor: Value(button.bgColor),
          borderColor: Value(button.borderColor),
          actionVocalize: Value(button.actionVocalize),
          actionNavigateToPageId: Value(button.actionNavigateToPageId),
          createdAt: Value(button.createdAt),
          updatedAt: Value(button.updatedAt),
        ));
  }

  Future<void> deleteButton(String id) async {
    await (_db.delete(_db.buttons)..where((t) => t.id.equals(id))).go();
  }

  // SIDEBAR BUTTONS

  Future<List<SidebarButton>> getSidebarButtonsForBoard(String boardId) async {
    final rows = await (_db.select(_db.sidebarButtons)
          ..where((t) => t.boardId.equals(boardId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    return rows.map(_toSidebarButton).toList();
  }

  Future<void> saveSidebarButton(SidebarButton button) async {
    await _db
        .into(_db.sidebarButtons)
        .insertOnConflictUpdate(SidebarButtonsCompanion(
          id: Value(button.id),
          boardId: Value(button.boardId),
          sortOrder: Value(button.sortOrder),
          textDisplay: Value(button.textDisplay),
          textTts: Value(button.textTts),
          imageRef: Value(button.imageRef),
          bgColor: Value(button.bgColor),
          borderColor: Value(button.borderColor),
          actionVocalize: Value(button.actionVocalize),
          actionNavigateToPageId: Value(button.actionNavigateToPageId),
          createdAt: Value(button.createdAt),
          updatedAt: Value(button.updatedAt),
        ));
  }

  Future<void> deleteSidebarButton(String id) async {
    await (_db.delete(_db.sidebarButtons)..where((t) => t.id.equals(id))).go();
  }

  Future<void> reorderSidebarButtons(
      String boardId, List<String> orderedIds) async {
    await _db.transaction(() async {
      for (int i = 0; i < orderedIds.length; i++) {
        await (_db.update(_db.sidebarButtons)
              ..where((t) => t.id.equals(orderedIds[i])))
            .write(SidebarButtonsCompanion(sortOrder: Value(i)));
      }
    });
  }

  // MAPPERS

  Board _toBoard(BoardRow r) => Board(
        id: r.id,
        title: r.title,
        defaultLayoutRows: r.defaultLayoutRows,
        defaultLayoutCols: r.defaultLayoutCols,
        showActivityBar: r.showActivityBar,
        showSidebar: r.showSidebar,
        sidebarRows: r.sidebarRows,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  BoardPage _toPage(PageRow r) => BoardPage(
        id: r.id,
        boardId: r.boardId,
        title: r.title,
        sortOrder: r.sortOrder,
        bgColor: r.bgColor,
        coverImageRef: r.coverImageRef,
        layoutRows: r.layoutRows,
        layoutCols: r.layoutCols,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  BoardButton _toButton(ButtonRow r) => BoardButton(
        id: r.id,
        pageId: r.pageId,
        subPageIndex: r.subPageIndex,
        row: r.gridRow,
        col: r.gridCol,
        textDisplay: r.textDisplay,
        textTts: r.textTts,
        imageRef: r.imageRef,
        bgColor: r.bgColor,
        borderColor: r.borderColor,
        actionVocalize: r.actionVocalize,
        actionNavigateToPageId: r.actionNavigateToPageId,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  SidebarButton _toSidebarButton(SidebarButtonRow r) => SidebarButton(
        id: r.id,
        boardId: r.boardId,
        sortOrder: r.sortOrder,
        textDisplay: r.textDisplay,
        textTts: r.textTts,
        imageRef: r.imageRef,
        bgColor: r.bgColor,
        borderColor: r.borderColor,
        actionVocalize: r.actionVocalize,
        actionNavigateToPageId: r.actionNavigateToPageId,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );
}
