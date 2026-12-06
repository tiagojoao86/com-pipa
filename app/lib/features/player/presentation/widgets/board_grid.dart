import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/player_providers.dart';
import '../../../board/domain/entities/board_button.dart';
import 'board_button_widget.dart';
import 'button_editor_sheet.dart';
import 'sub_page_indicator.dart';

class BoardGrid extends ConsumerStatefulWidget {
  final int rows;
  final int cols;

  const BoardGrid({super.key, required this.rows, required this.cols});

  @override
  ConsumerState<BoardGrid> createState() => _BoardGridState();
}

class _BoardGridState extends ConsumerState<BoardGrid> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(playerNotifierProvider.notifier);

    ref.listen<String?>(
      playerNotifierProvider.select((s) => s.currentPageId),
      (prev, next) {
        if (prev != next && _pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      },
    );

    final playerState = ref.watch(playerNotifierProvider);
    final subPageCount = notifier.subPageCount;
    final bgColor = notifier.currentPage?.bgColor;
    final isEditMode = playerState.isEditMode;
    final selectedIds = playerState.selectedButtonIds;

    return Container(
      color: bgColor != null ? Color(bgColor) : null,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            // desabilita swipe no modo edição para não conflitar com drag
            physics: isEditMode
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            itemCount: subPageCount,
            onPageChanged: notifier.setSubPageIndex,
            itemBuilder: (context, subPageIndex) {
              final buttons = playerState.currentPageButtons
                  .where((b) => b.subPageIndex == subPageIndex)
                  .toList();
              return _SubPage(
                rows: widget.rows,
                cols: widget.cols,
                subPageIndex: subPageIndex,
                buttons: buttons,
                isEditMode: isEditMode,
                selectedIds: selectedIds,
                onButtonTap: (button) {
                  if (!isEditMode) {
                    notifier.onButtonTap(button);
                  } else if (selectedIds.isNotEmpty) {
                    notifier.toggleButtonSelection(button.id);
                  } else {
                    showSingleButtonEditor(
                      context,
                      notifier: notifier,
                      state: playerState,
                      button: button,
                    );
                  }
                },
                onButtonLongPress: (button) {
                  if (isEditMode) notifier.toggleButtonSelection(button.id);
                },
                onButtonDrop: (button, row, col) => notifier.moveButton(
                  button,
                  subPageIndex: subPageIndex,
                  row: row,
                  col: col,
                ),
                onEmptySlotTap: (row, col, subIdx) {
                  if (isEditMode && selectedIds.isEmpty) {
                    showSingleButtonEditor(
                      context,
                      notifier: notifier,
                      state: playerState,
                      row: row,
                      col: col,
                      subPageIndex: subIdx,
                    );
                  }
                },
              );
            },
          ),
          if (subPageCount > 1 && !isEditMode)
            Positioned(
              right: 8,
              top: 0,
              bottom: 0,
              child: Center(
                child: SubPageIndicator(
                  count: subPageCount,
                  current: playerState.currentSubPageIndex,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Sub-página ───────────────────────────────────────────────────────────────

class _SubPage extends StatelessWidget {
  final int rows;
  final int cols;
  final int subPageIndex;
  final List<BoardButton> buttons;
  final bool isEditMode;
  final List<String> selectedIds;
  final void Function(BoardButton) onButtonTap;
  final void Function(BoardButton) onButtonLongPress;
  final void Function(int row, int col, int subPageIndex) onEmptySlotTap;
  final void Function(BoardButton button, int row, int col) onButtonDrop;

  const _SubPage({
    required this.rows,
    required this.cols,
    required this.subPageIndex,
    required this.buttons,
    required this.isEditMode,
    required this.selectedIds,
    required this.onButtonTap,
    required this.onButtonLongPress,
    required this.onEmptySlotTap,
    required this.onButtonDrop,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(rows, (row) {
        return Expanded(
          child: Row(
            children: List.generate(cols, (col) {
              final button =
                  buttons.where((b) => b.row == row && b.col == col).firstOrNull;
              return Expanded(child: _buildSlot(button, row, col));
            }),
          ),
        );
      }),
    );
  }

  Widget _buildSlot(BoardButton? button, int row, int col) {
    final Widget slot;
    if (button == null) {
      if (!isEditMode) return const SizedBox.expand();
      slot = _EmptySlot(onTap: () => onEmptySlotTap(row, col, subPageIndex));
    } else {
      final editable = _EditableButton(
        button: button,
        isEditMode: isEditMode,
        isSelected: selectedIds.contains(button.id),
        inSelectionMode: selectedIds.isNotEmpty,
        onTap: () => onButtonTap(button),
        onLongPress: () => onButtonLongPress(button),
      );
      // Arrastar só no modo edição e sem seleção múltipla em andamento
      if (!isEditMode || selectedIds.isNotEmpty) return editable;
      slot = _DraggableButton(button: button, child: editable);
    }

    // Toda posição aceita um botão arrastado (vazia: move; ocupada: troca)
    return DragTarget<BoardButton>(
      onWillAcceptWithDetails: (details) =>
          details.data.row != row ||
          details.data.col != col ||
          details.data.subPageIndex != subPageIndex,
      onAcceptWithDetails: (details) => onButtonDrop(details.data, row, col),
      builder: (context, candidates, _) => Stack(
        children: [
          Positioned.fill(child: slot),
          if (candidates.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.blue.withAlpha(30),
                    border: Border.all(color: Colors.blue.shade600, width: 3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Botão arrastável no modo edição ─────────────────────────────────────────

/// Mouse: arrasta logo ao mover. Toque: também, ao deslizar o dedo; tocar
/// parado continua abrindo a edição e o toque longo continua selecionando.
class _DraggableButton extends StatelessWidget {
  final BoardButton button;
  final Widget child;

  const _DraggableButton({required this.button, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Draggable<BoardButton>(
        data: button,
        feedback: Opacity(
          opacity: 0.85,
          child: SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Material(
              color: Colors.transparent,
              elevation: 6,
              borderRadius: BorderRadius.circular(8),
              child: BoardButtonWidget(button: button, onTap: () {}),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: child),
        child: child,
      ),
    );
  }
}

// ─── Slot vazio no modo edição ────────────────────────────────────────────────

class _EmptySlot extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptySlot({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Icon(Icons.add, color: Colors.grey.shade400, size: 24),
        ),
      ),
    );
  }
}

// ─── Botão com suporte a edição e seleção ────────────────────────────────────

class _EditableButton extends StatelessWidget {
  final BoardButton button;
  final bool isEditMode;
  final bool isSelected;
  final bool inSelectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _EditableButton({
    required this.button,
    required this.isEditMode,
    required this.isSelected,
    required this.inSelectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Um único GestureDetector dentro de BoardButtonWidget — sem aninhamento
        BoardButtonWidget(
          button: button,
          onTap: onTap,
          onLongPress: isEditMode ? onLongPress : null,
        ),

        // Overlay de seleção (não captura gestos)
        if (isEditMode && isSelected)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.blue.withAlpha(40),
                  border: Border.all(color: Colors.blue.shade600, width: 2.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.check_circle, color: Colors.blue, size: 18),
                  ),
                ),
              ),
            ),
          ),

        // Indicador de edição quando sem seleção ativa
        if (isEditMode && !isSelected && !inSelectionMode)
          const Positioned(
            top: 6,
            right: 6,
            child: IgnorePointer(
              child: Icon(Icons.edit, color: Color(0x88888888), size: 13),
            ),
          ),
      ],
    );
  }
}
