import '../../domain/entities/board.dart';
import '../../domain/entities/board_button.dart';
import '../../domain/entities/board_page.dart';
import '../../domain/entities/sidebar_button.dart';
import '../../domain/repositories/board_repository.dart';
import '../datasources/board_local_datasource.dart';

class BoardRepositoryImpl implements BoardRepository {
  final BoardLocalDatasource _datasource;

  BoardRepositoryImpl(this._datasource);

  @override
  Future<List<Board>> getAllBoards() => _datasource.getAllBoards();

  @override
  Future<Board?> getBoardById(String id) => _datasource.getBoardById(id);

  @override
  Future<void> saveBoard(Board board) => _datasource.saveBoard(board);

  @override
  Future<void> deleteBoard(String id) => _datasource.deleteBoard(id);

  @override
  Future<List<BoardPage>> getPagesForBoard(String boardId) =>
      _datasource.getPagesForBoard(boardId);

  @override
  Future<BoardPage?> getPageById(String id) => _datasource.getPageById(id);

  @override
  Future<void> savePage(BoardPage page) => _datasource.savePage(page);

  @override
  Future<void> deletePage(String id) => _datasource.deletePage(id);

  @override
  Future<void> reorderPages(String boardId, List<String> orderedPageIds) =>
      _datasource.reorderPages(boardId, orderedPageIds);

  @override
  Future<List<BoardButton>> getButtonsForPage(String pageId) =>
      _datasource.getButtonsForPage(pageId);

  @override
  Future<void> saveButton(BoardButton button) => _datasource.saveButton(button);

  @override
  Future<void> deleteButton(String id) => _datasource.deleteButton(id);

  @override
  Future<List<SidebarButton>> getSidebarButtonsForBoard(String boardId) =>
      _datasource.getSidebarButtonsForBoard(boardId);

  @override
  Future<void> saveSidebarButton(SidebarButton button) =>
      _datasource.saveSidebarButton(button);

  @override
  Future<void> deleteSidebarButton(String id) =>
      _datasource.deleteSidebarButton(id);

  @override
  Future<void> reorderSidebarButtons(
          String boardId, List<String> orderedIds) =>
      _datasource.reorderSidebarButtons(boardId, orderedIds);
}
