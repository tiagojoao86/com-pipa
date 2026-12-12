import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/services/tts_settings.dart';
import '../../board/board_providers.dart';
import '../../board/domain/entities/board.dart';
import '../../board/domain/entities/board_button.dart';
import '../../board/domain/entities/board_page.dart';
import '../../board/domain/entities/sidebar_button.dart';
import '../../board/domain/repositories/board_repository.dart';
import '../../auth/providers/auth_providers.dart';
import '../../auth/providers/auth_state.dart';
import '../../sync/providers/sync_providers.dart';
import 'player_state.dart';
import '../../../core/platform.dart';

const _uuid = Uuid();

/// Campos para edição em lote. Campos sem flag `change*` usam o valor nulo
/// como sentinela "não alterar". Campos que podem ser nulos precisam da flag.
class BatchEdit {
  final String? textDisplay;
  final bool changeTextTts;
  final String? textTts;
  final bool changeBgColor;
  final int? bgColor;
  final bool changeBorderColor;
  final int? borderColor;
  final bool changeActionVocalize;
  final bool? actionVocalize;
  final bool changeActionNavigate;
  final String? actionNavigateToPageId;

  const BatchEdit({
    this.textDisplay,
    this.changeTextTts = false,
    this.textTts,
    this.changeBgColor = false,
    this.bgColor,
    this.changeBorderColor = false,
    this.borderColor,
    this.changeActionVocalize = false,
    this.actionVocalize,
    this.changeActionNavigate = false,
    this.actionNavigateToPageId,
  });
}

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(service.stop);

  // Aplica configurações salvas sempre que mudarem
  final settings = ref.watch(ttsSettingsProvider);
  service.applySettings(settings);

  return service;
});

final playerNotifierProvider =
    StateNotifierProvider<PlayerNotifier, PlayerState>((ref) {
      return PlayerNotifier(
        ref.watch(boardRepositoryProvider),
        ref.watch(ttsServiceProvider),
        // Sem conta e sem pranchas: começa pela prancha inicial
        ensureStarter: () async =>
            ref.read(authStateProvider) is AuthGuest &&
            await ref.read(syncServiceProvider).ensureStarter(),
        // No portal o banco local é só cache: abre a prancha depois do
        // primeiro sync, senão ela aparece incompleta ou desatualizada
        waitForSync: kInPortal,
      );
    });

class PlayerNotifier extends StateNotifier<PlayerState> {
  final BoardRepository _repository;
  final TtsService _tts;
  final Future<bool> Function()? _ensureStarter;

  PlayerNotifier(
    this._repository,
    this._tts, {
    this._ensureStarter,
    bool waitForSync = false,
  }) : super(const PlayerState()) {
    if (waitForSync) {
      state = state.copyWith(isLoading: true);
    } else {
      _init();
    }
  }

  // ─── Init ───────────────────────────────────────────────────────────────

  /// Abre a prancha depois do primeiro sync (`waitForSync`).
  Future<void> start() => _init();

  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    try {
      var boards = await _repository.getAllBoards();
      if (boards.isEmpty && await (_ensureStarter?.call() ?? Future.value(false))) {
        boards = await _repository.getAllBoards();
      }
      state = state.copyWith(allBoards: boards);
      if (boards.isEmpty) {
        state = state.copyWith(isLoading: false);
        return;
      }
      // O portal abre o app numa prancha específica (?prancha=<id>)
      final wanted = kInPortal ? Uri.base.queryParameters['prancha'] : null;
      await _loadBoard(
        boards.where((b) => b.id == wanted).firstOrNull ?? boards.first,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _loadBoard(Board board) async {
    final pages = await _repository.getPagesForBoard(board.id);
    final sidebar = await _repository.getSidebarButtonsForBoard(board.id);
    final boards = await _repository.getAllBoards();

    if (pages.isEmpty) {
      state = state.copyWith(
        board: board,
        allBoards: boards,
        pages: pages,
        currentPageId: null,
        currentPageButtons: [],
        sidebarButtons: sidebar,
        isLoading: false,
      );
      return;
    }

    final firstPage = pages.first;
    final buttons = await _repository.getButtonsForPage(firstPage.id);

    state = state.copyWith(
      board: board,
      allBoards: boards,
      pages: pages,
      currentPageId: firstPage.id,
      currentSubPageIndex: 0,
      currentPageButtons: buttons,
      sidebarButtons: sidebar,
      activityBarItems: [],
      isLoading: false,
    );
  }

  // ─── Navigation ─────────────────────────────────────────────────────────

  Future<void> navigateToPage(String pageId) async {
    if (pageId == state.currentPageId) return;
    final buttons = await _repository.getButtonsForPage(pageId);
    state = state.copyWith(
      currentPageId: pageId,
      currentSubPageIndex: 0,
      currentPageButtons: buttons,
    );
  }

  void setSubPageIndex(int index) {
    if (state.currentSubPageIndex != index) {
      state = state.copyWith(currentSubPageIndex: index);
    }
  }

  // ─── Button actions ──────────────────────────────────────────────────────

  Future<void> onButtonTap(BoardButton button) async {
    if (button.actionVocalize) {
      final text = button.textTts ?? button.textDisplay;
      await _tts.speak(text);
      state = state.copyWith(
        activityBarItems: [...state.activityBarItems, button],
      );
    }
    if (button.actionNavigateToPageId != null) {
      await navigateToPage(button.actionNavigateToPageId!);
    }
  }

  /// Forma escolhida no popup de conjugação: fala só o verbo ("comi") e o
  /// coloca na barra de frase ("eu comi").
  Future<void> onConjugationSelected(
    BoardButton button, {
    required String display,
    required String spoken,
  }) async {
    await _tts.speak(spoken);
    state = state.copyWith(
      activityBarItems: [
        ...state.activityBarItems,
        button.copyWith(textDisplay: display, textTts: spoken),
      ],
    );
    if (button.actionNavigateToPageId != null) {
      await navigateToPage(button.actionNavigateToPageId!);
    }
  }

  /// Última palavra da barra de frase (para o filtro de pronome da conjugação).
  String? get lastPhraseWord => state.activityBarItems.lastOrNull?.textDisplay;

  Future<void> onSidebarButtonTap(SidebarButton button) async {
    if (button.actionVocalize) {
      await _tts.speak(button.textTts ?? button.textDisplay);
    }
    if (button.actionNavigateToPageId != null) {
      await navigateToPage(button.actionNavigateToPageId!);
    }
  }

  Future<void> vocalizeSequence() async {
    if (state.activityBarItems.isEmpty) return;
    final words = state.activityBarItems
        .map((b) => b.textTts ?? b.textDisplay)
        .toList();
    await _tts.speakSequence(words);
  }

  void clearActivityBar() {
    state = state.copyWith(activityBarItems: []);
  }

  // ─── Board management ────────────────────────────────────────────────────

  Future<void> switchBoard(String boardId) async {
    final board = await _repository.getBoardById(boardId);
    if (board == null) return;
    state = state.copyWith(activityBarItems: []);
    await _loadBoard(board);
  }

  Future<void> createNewBoard({
    required String title,
    int rows = 4,
    int cols = 4,
  }) async {
    final board = Board(
      id: _uuid.v4(),
      title: title,
      defaultLayoutRows: rows,
      defaultLayoutCols: cols,
      showActivityBar: true,
      showSidebar: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _repository.saveBoard(board);

    // Cria a primeira página automaticamente
    final page = BoardPage(
      id: _uuid.v4(),
      boardId: board.id,
      title: 'Página 1',
      sortOrder: 0,
      bgColor: 0xFFFFFFFF,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _repository.savePage(page);
    await _loadBoard(board);
  }

  Future<void> renameCurrentBoard(String newTitle) async {
    if (!_canEdit) return;
    final board = state.board;
    if (board == null || newTitle.trim().isEmpty) return;
    final updated = board.copyWith(
      title: newTitle.trim(),
      updatedAt: DateTime.now(),
    );
    await _repository.saveBoard(updated);
    final boards = await _repository.getAllBoards();
    state = state.copyWith(board: updated, allBoards: boards);
  }

  /// Só o dono exclui; quem recebeu a prancha usa "Sair da prancha".
  Future<void> deleteCurrentBoard() async {
    final board = state.board;
    if (board == null || !board.isOwner) return;
    await _repository.deleteBoard(board.id);
    final remaining = await _repository.getAllBoards();
    state = state.copyWith(allBoards: remaining);
    if (remaining.isNotEmpty) {
      await _loadBoard(remaining.first);
    } else {
      state = state.copyWith(
        board: null,
        pages: [],
        currentPageId: null,
        currentPageButtons: [],
        sidebarButtons: [],
        isLoading: false,
      );
      await _init(); // sem conta: recria a prancha inicial
    }
  }

  Future<void> updateBoardSettings({
    bool? showActivityBar,
    bool? showSidebar,
    int? defaultLayoutRows,
    int? defaultLayoutCols,
    int? sidebarRows,
    bool? useTu,
    bool? conjugationLongPress,
  }) async {
    if (!_canEdit) return;
    final board = state.board;
    if (board == null) return;
    final updated = board.copyWith(
      showActivityBar: showActivityBar ?? board.showActivityBar,
      showSidebar: showSidebar ?? board.showSidebar,
      defaultLayoutRows: defaultLayoutRows ?? board.defaultLayoutRows,
      defaultLayoutCols: defaultLayoutCols ?? board.defaultLayoutCols,
      sidebarRows: sidebarRows ?? board.sidebarRows,
      useTu: useTu ?? board.useTu,
      conjugationLongPress: conjugationLongPress ?? board.conjugationLongPress,
      updatedAt: DateTime.now(),
    );
    await _repository.saveBoard(updated);
    final boards = await _repository.getAllBoards();
    state = state.copyWith(board: updated, allBoards: boards);
  }

  // ─── Page management ─────────────────────────────────────────────────────

  Future<void> createPage({
    required String title,
    int bgColor = 0xFFFFFFFF,
    int? layoutRows,
    int? layoutCols,
  }) async {
    if (!_canEdit) return;
    final board = state.board;
    if (board == null) return;
    final page = BoardPage(
      id: _uuid.v4(),
      boardId: board.id,
      title: title.trim(),
      sortOrder: state.pages.length,
      bgColor: bgColor,
      layoutRows: layoutRows,
      layoutCols: layoutCols,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _repository.savePage(page);
    final pages = await _repository.getPagesForBoard(board.id);
    state = state.copyWith(pages: pages);
    await navigateToPage(page.id);
  }

  Future<void> copyPage(String pageId) async {
    if (!_canEdit) return;
    final board = state.board;
    if (board == null) return;
    final original = await _repository.getPageById(pageId);
    if (original == null) return;

    final newPage = original.copyWith(
      id: _uuid.v4(),
      title: 'Cópia de ${original.title}',
      sortOrder: state.pages.length,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _repository.savePage(newPage);

    final buttons = await _repository.getButtonsForPage(pageId);
    for (final btn in buttons) {
      await _repository.saveButton(
        btn.copyWith(
          id: _uuid.v4(),
          pageId: newPage.id,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    }

    final pages = await _repository.getPagesForBoard(board.id);
    state = state.copyWith(pages: pages);
  }

  Future<void> reorderPages(List<String> orderedIds) async {
    if (!_canEdit) return;
    final board = state.board;
    if (board == null) return;
    await _repository.reorderPages(board.id, orderedIds);
    final pages = await _repository.getPagesForBoard(board.id);
    state = state.copyWith(pages: pages);
  }

  Future<void> deletePage(String pageId) async {
    if (!_canEdit) return;
    final board = state.board;
    if (board == null) return;
    await _repository.deletePage(pageId);
    final pages = await _repository.getPagesForBoard(board.id);

    if (pageId == state.currentPageId) {
      if (pages.isNotEmpty) {
        final buttons = await _repository.getButtonsForPage(pages.first.id);
        state = state.copyWith(
          pages: pages,
          currentPageId: pages.first.id,
          currentSubPageIndex: 0,
          currentPageButtons: buttons,
        );
      } else {
        state = state.copyWith(
          pages: pages,
          currentPageId: null,
          currentPageButtons: [],
        );
      }
    } else {
      state = state.copyWith(pages: pages);
    }
  }

  Future<void> updateCurrentPage({
    String? title,
    int? bgColor,
    int? layoutRows,
    int? layoutCols,
    bool clearLayoutOverride = false,
  }) async {
    if (!_canEdit) return;
    final pageId = state.currentPageId;
    if (pageId == null) return;
    final page = state.pages.where((p) => p.id == pageId).firstOrNull;
    if (page == null) return;

    final updated = BoardPage(
      id: page.id,
      boardId: page.boardId,
      title: title?.trim() ?? page.title,
      sortOrder: page.sortOrder,
      bgColor: bgColor ?? page.bgColor,
      coverImageRef: page.coverImageRef,
      layoutRows: clearLayoutOverride ? null : (layoutRows ?? page.layoutRows),
      layoutCols: clearLayoutOverride ? null : (layoutCols ?? page.layoutCols),
      createdAt: page.createdAt,
      updatedAt: DateTime.now(),
    );
    await _repository.savePage(updated);
    final pages = await _repository.getPagesForBoard(page.boardId);
    state = state.copyWith(pages: pages);
  }

  // ─── Edit mode ───────────────────────────────────────────────────────────

  void toggleEditMode() {
    if (!state.isEditMode && !_canEdit) return;
    state = state.copyWith(
      isEditMode: !state.isEditMode,
      selectedButtonIds: const [],
    );
  }

  void toggleButtonSelection(String buttonId) {
    final selected = List<String>.from(state.selectedButtonIds);
    if (selected.contains(buttonId)) {
      selected.remove(buttonId);
    } else {
      selected.add(buttonId);
    }
    state = state.copyWith(selectedButtonIds: selected);
  }

  void clearSelection() {
    state = state.copyWith(selectedButtonIds: const []);
  }

  Future<void> saveButton(BoardButton button) async {
    if (!_canEdit) return;
    await _repository.saveButton(button);
    if (button.pageId == state.currentPageId) {
      final buttons = await _repository.getButtonsForPage(button.pageId);
      state = state.copyWith(currentPageButtons: buttons);
    }
  }

  /// Move o botão para a posição (arrastar e soltar no modo edição). Se já
  /// houver um botão lá, os dois trocam de lugar.
  Future<void> moveButton(
    BoardButton button, {
    required int subPageIndex,
    required int row,
    required int col,
  }) async {
    if (!_canEdit) return;
    if (button.subPageIndex == subPageIndex &&
        button.row == row &&
        button.col == col) {
      return;
    }
    final now = DateTime.now();
    final other = state.currentPageButtons
        .where(
          (b) =>
              b.id != button.id &&
              b.subPageIndex == subPageIndex &&
              b.row == row &&
              b.col == col,
        )
        .firstOrNull;
    await _repository.saveButton(
      button.copyWith(
        subPageIndex: subPageIndex,
        row: row,
        col: col,
        updatedAt: now,
      ),
    );
    if (other != null) {
      await _repository.saveButton(
        other.copyWith(
          subPageIndex: button.subPageIndex,
          row: button.row,
          col: button.col,
          updatedAt: now,
        ),
      );
    }
    final buttons = await _repository.getButtonsForPage(button.pageId);
    state = state.copyWith(currentPageButtons: buttons);
  }

  /// Exclui vários botões da página atual (atalho Delete no modo edição).
  Future<void> deleteButtons(List<String> buttonIds) async {
    if (!_canEdit) return;
    for (final id in buttonIds) {
      await _repository.deleteButton(id);
    }
    final pageId = state.currentPageId;
    state = state.copyWith(
      selectedButtonIds: const [],
      currentPageButtons: pageId == null
          ? const []
          : await _repository.getButtonsForPage(pageId),
    );
  }

  Future<void> deleteButton(String buttonId) async {
    if (!_canEdit) return;
    await _repository.deleteButton(buttonId);
    final pageId = state.currentPageId;
    if (pageId == null) return;
    final buttons = await _repository.getButtonsForPage(pageId);
    state = state.copyWith(currentPageButtons: buttons);
  }

  Future<void> saveSidebarButton(SidebarButton button) async {
    if (!_canEdit) return;
    await _repository.saveSidebarButton(button);
    final boardId = state.board?.id;
    if (boardId == null) return;
    final sidebar = await _repository.getSidebarButtonsForBoard(boardId);
    state = state.copyWith(sidebarButtons: sidebar);
  }

  Future<void> deleteSidebarButton(String id) async {
    if (!_canEdit) return;
    await _repository.deleteSidebarButton(id);
    final boardId = state.board?.id;
    if (boardId == null) return;
    final sidebar = await _repository.getSidebarButtonsForBoard(boardId);
    state = state.copyWith(sidebarButtons: sidebar);
  }

  Future<void> reorderSidebarButtons(List<String> orderedIds) async {
    if (!_canEdit) return;
    final boardId = state.board?.id;
    if (boardId == null) return;
    await _repository.reorderSidebarButtons(boardId, orderedIds);
    final sidebar = await _repository.getSidebarButtonsForBoard(boardId);
    state = state.copyWith(sidebarButtons: sidebar);
  }

  Future<void> applyBatchEdit(BatchEdit edit) async {
    if (!_canEdit) return;
    final pageId = state.currentPageId;
    if (pageId == null) return;

    for (final buttonId in state.selectedButtonIds) {
      final btn = state.currentPageButtons
          .where((b) => b.id == buttonId)
          .firstOrNull;
      if (btn == null) continue;

      final updated = BoardButton(
        id: btn.id,
        pageId: btn.pageId,
        subPageIndex: btn.subPageIndex,
        row: btn.row,
        col: btn.col,
        textDisplay: edit.textDisplay ?? btn.textDisplay,
        textTts: edit.changeTextTts ? edit.textTts : btn.textTts,
        bgColor: edit.changeBgColor ? edit.bgColor : btn.bgColor,
        borderColor: edit.changeBorderColor
            ? edit.borderColor
            : btn.borderColor,
        actionVocalize: edit.changeActionVocalize
            ? (edit.actionVocalize ?? btn.actionVocalize)
            : btn.actionVocalize,
        actionNavigateToPageId: edit.changeActionNavigate
            ? edit.actionNavigateToPageId
            : btn.actionNavigateToPageId,
        conjugateVerb: btn.conjugateVerb,
        createdAt: btn.createdAt,
        updatedAt: DateTime.now(),
      );
      await _repository.saveButton(updated);
    }

    final buttons = await _repository.getButtonsForPage(pageId);
    state = state.copyWith(
      currentPageButtons: buttons,
      selectedButtonIds: const [],
    );
  }

  /// Recarrega do banco local após sync/importação, sem tirar o usuário de
  /// onde está: mantém prancha, página e tela atuais se ainda existirem.
  Future<void> reloadBoards() async {
    final boards = await _repository.getAllBoards();
    final board = boards.where((b) => b.id == state.board?.id).firstOrNull;
    if (board == null) {
      // Prancha atual sumiu (excluída ou acesso removido) — abre a primeira
      state = state.copyWith(isEditMode: false, selectedButtonIds: const []);
      await _init();
      return;
    }

    final pages = await _repository.getPagesForBoard(board.id);
    final sidebar = await _repository.getSidebarButtonsForBoard(board.id);
    final samePage = pages.any((p) => p.id == state.currentPageId);
    final pageId = samePage ? state.currentPageId : pages.firstOrNull?.id;
    final buttons = pageId == null
        ? <BoardButton>[]
        : await _repository.getButtonsForPage(pageId);
    final buttonIds = buttons.map((b) => b.id).toSet();

    state = state.copyWith(
      board: board,
      allBoards: boards,
      pages: pages,
      currentPageId: pageId,
      currentSubPageIndex: samePage ? state.currentSubPageIndex : 0,
      currentPageButtons: buttons,
      sidebarButtons: sidebar,
      // Virou leitor enquanto editava: sai do modo edição
      isEditMode: board.canEdit && state.isEditMode,
      selectedButtonIds: state.selectedButtonIds
          .where(buttonIds.contains)
          .toList(),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  /// Leitor não edita (o servidor também recusaria a alteração).
  bool get _canEdit => state.board?.canEdit ?? true;

  int get subPageCount {
    if (state.currentPageButtons.isEmpty) return 1;
    return state.currentPageButtons.map((b) => b.subPageIndex).reduce(max) + 1;
  }

  (int rows, int cols) get currentLayout {
    final board = state.board;
    if (board == null) return (4, 4);
    final page = state.pages
        .where((p) => p.id == state.currentPageId)
        .firstOrNull;
    return (
      page?.layoutRows ?? board.defaultLayoutRows,
      page?.layoutCols ?? board.defaultLayoutCols,
    );
  }

  BoardPage? get currentPage =>
      state.pages.where((p) => p.id == state.currentPageId).firstOrNull;
}
