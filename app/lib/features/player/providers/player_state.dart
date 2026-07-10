import 'package:freezed_annotation/freezed_annotation.dart';
import '../../board/domain/entities/board.dart';
import '../../board/domain/entities/board_button.dart';
import '../../board/domain/entities/board_page.dart';
import '../../board/domain/entities/sidebar_button.dart';

part 'player_state.freezed.dart';

@freezed
class PlayerState with _$PlayerState {
  const factory PlayerState({
    Board? board,
    @Default(<Board>[]) List<Board> allBoards,
    @Default(<BoardPage>[]) List<BoardPage> pages,
    String? currentPageId,
    @Default(0) int currentSubPageIndex,
    @Default(<BoardButton>[]) List<BoardButton> currentPageButtons,
    @Default(<SidebarButton>[]) List<SidebarButton> sidebarButtons,
    @Default(<BoardButton>[]) List<BoardButton> activityBarItems,
    @Default(false) bool isLoading,
    @Default(false) bool isEditMode,
    @Default(<String>[]) List<String> selectedButtonIds,
  }) = _PlayerState;
}
