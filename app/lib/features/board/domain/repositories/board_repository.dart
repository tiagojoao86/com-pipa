import '../entities/board.dart';
import '../entities/board_button.dart';
import '../entities/board_page.dart';
import '../entities/sidebar_button.dart';

abstract class BoardRepository {
  // Boards
  Future<List<Board>> getAllBoards();
  Future<Board?> getBoardById(String id);
  Future<void> saveBoard(Board board);
  Future<void> deleteBoard(String id);

  // Pages
  Future<List<BoardPage>> getPagesForBoard(String boardId);
  Future<BoardPage?> getPageById(String id);
  Future<void> savePage(BoardPage page);
  Future<void> deletePage(String id);
  Future<void> reorderPages(String boardId, List<String> orderedPageIds);

  // Buttons
  Future<List<BoardButton>> getButtonsForPage(String pageId);
  Future<void> saveButton(BoardButton button);
  Future<void> deleteButton(String id);

  // Sidebar buttons
  Future<List<SidebarButton>> getSidebarButtonsForBoard(String boardId);
  Future<void> saveSidebarButton(SidebarButton button);
  Future<void> deleteSidebarButton(String id);
  Future<void> reorderSidebarButtons(String boardId, List<String> orderedIds);
}
