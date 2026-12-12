import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/player_providers.dart';
import '../../../board/domain/entities/board_button.dart';
import 'board_button_widget.dart';
import 'button_editor_sheet.dart';
import 'sub_page_indicator.dart';
import 'verb_conjugation_dialog.dart';
import '../../../../core/theme/brand.dart';

class BoardGrid extends ConsumerStatefulWidget {
  final int rows;
  final int cols;

  const BoardGrid({super.key, required this.rows, required this.cols});

  @override
  ConsumerState<BoardGrid> createState() => _BoardGridState();
}

class _BoardGridState extends ConsumerState<BoardGrid> {
  late PageController _pageController;

  /// Sub-páginas que o editor mostra além das que têm botões: a criada pelo
  /// "+" fica na tela, vazia, até receber o primeiro botão.
  int _minSubPages = 1;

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

  void _goToSubPage(int index) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _showConjugation(BoardButton button) {
    final notifier = ref.read(playerNotifierProvider.notifier);
    showVerbConjugation(
      context,
      button: button,
      useTu: ref.read(playerNotifierProvider).board?.useTu ?? false,
      previousWord: notifier.lastPhraseWord,
      onSelect: (display, spoken) => notifier.onConjugationSelected(
        button,
        display: display,
        spoken: spoken,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(playerNotifierProvider.notifier);

    ref.listen<String?>(
      playerNotifierProvider.select((s) => s.currentPageId),
      (prev, next) {
        if (prev != next) {
          setState(() => _minSubPages = 1);
          if (_pageController.hasClients) _pageController.jumpToPage(0);
        }
      },
    );
    ref.listen<bool>(playerNotifierProvider.select((s) => s.isEditMode), (
      _,
      editing,
    ) {
      // Ao sair da edição, a sub-página vazia que sobrou some
      if (!editing) setState(() => _minSubPages = 1);
    });

    final playerState = ref.watch(playerNotifierProvider);
    final isEditMode = playerState.isEditMode;
    final subPageCount = isEditMode
        ? max(notifier.subPageCount, _minSubPages)
        : notifier.subPageCount;
    final bgColor = notifier.currentPage?.bgColor;
    final selectedIds = playerState.selectedButtonIds;

    return Container(
      color: bgColor != null ? Color(bgColor) : null,
      child: Stack(
        children: [
          Padding(
            // Margem própria para os controles de sub-página do editor
            padding: EdgeInsets.only(right: isEditMode ? 44 : 0),
            child: PageView.builder(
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
                conjugationLongPress:
                    playerState.board?.conjugationLongPress ?? false,
                selectedIds: selectedIds,
                onButtonTap: (button) {
                  if (!isEditMode) {
                    if (hasConjugation(button) &&
                        !(playerState.board?.conjugationLongPress ?? false)) {
                      _showConjugation(button);
                    } else {
                      notifier.onButtonTap(button);
                    }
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
                  if (isEditMode) {
                    notifier.toggleButtonSelection(button.id);
                  } else if (hasConjugation(button) &&
                      (playerState.board?.conjugationLongPress ?? false)) {
                    _showConjugation(button);
                  }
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
          ),
          if (isEditMode)
            Positioned(
              right: 2,
              top: 0,
              bottom: 0,
              child: Center(
                child: _SubPageControls(
                  count: subPageCount,
                  current: playerState.currentSubPageIndex,
                  onGoTo: _goToSubPage,
                  onAdd: () {
                    setState(() => _minSubPages = subPageCount + 1);
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _goToSubPage(subPageCount),
                    );
                  },
                ),
              ),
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

// ─── Controles de sub-página no editor ───────────────────────────────────────

/// Setas, posição e "+" (nova sub-página). No tablet a sub-página muda
/// deslizando; no modo edição o deslizar fica desligado (conflita com o
/// arrastar), então a navegação é por aqui. Arrastando um botão, parar sobre
/// uma seta passa para a sub-página vizinha.
class _SubPageControls extends StatelessWidget {
  final int count;
  final int current;
  final void Function(int index) onGoTo;
  final VoidCallback onAdd;

  const _SubPageControls({
    required this.count,
    required this.current,
    required this.onGoTo,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _DragFlipArrow(
          icon: Icons.keyboard_arrow_up,
          tooltip: 'Sub-página anterior',
          onFlip: current > 0 ? () => onGoTo(current - 1) : null,
        ),
        SubPageIndicator(count: count, current: current),
        _DragFlipArrow(
          icon: Icons.keyboard_arrow_down,
          tooltip: 'Próxima sub-página',
          onFlip: current < count - 1 ? () => onGoTo(current + 1) : null,
        ),
        IconButton(
          icon: Icon(Icons.add, color: color),
          tooltip: 'Nova sub-página',
          onPressed: onAdd,
        ),
      ],
    );
  }
}

/// Seta que também aceita um botão arrastado por cima: depois de um instante
/// parado sobre ela, troca de sub-página (e segue trocando se continuar ali).
class _DragFlipArrow extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onFlip;

  const _DragFlipArrow({
    required this.icon,
    required this.tooltip,
    required this.onFlip,
  });

  @override
  State<_DragFlipArrow> createState() => _DragFlipArrowState();
}

class _DragFlipArrowState extends State<_DragFlipArrow> {
  Timer? _timer;

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(milliseconds: 600),
      (_) => widget.onFlip?.call(),
    );
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DragTarget<BoardButton>(
      onWillAcceptWithDetails: (_) {
        if (widget.onFlip != null) _start();
        return false; // não recebe o botão: só troca de sub-página
      },
      onLeave: (_) => _stop(),
      builder: (context, _, _) => IconButton(
        icon: Icon(widget.icon),
        tooltip: widget.tooltip,
        color: Theme.of(context).colorScheme.primary,
        onPressed: widget.onFlip,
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
  final bool conjugationLongPress;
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
    required this.conjugationLongPress,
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
        // No modo de uso, só os verbos com conjugação no toque longo: nos
        // outros botões, segurar mais tempo continua falando a palavra
        onLongPress:
            isEditMode || (conjugationLongPress && hasConjugation(button))
            ? () => onButtonLongPress(button)
            : null,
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
                    color: VilaAzul.mare.withAlpha(30),
                    border: Border.all(color: VilaAzul.mare, width: 3),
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

// ─── Sinal de conjugação ─────────────────────────────────────────────────────

class _ConjugationMark extends StatelessWidget {
  const _ConjugationMark();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Tem conjugação',
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          color: VilaAzul.mare,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.more_horiz, color: Colors.white, size: 14),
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
  final VoidCallback? onLongPress;

  const _EditableButton({
    required this.button,
    required this.isEditMode,
    required this.isSelected,
    required this.inSelectionMode,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Um único GestureDetector dentro de BoardButtonWidget — sem aninhamento
        BoardButtonWidget(
          button: button,
          onTap: onTap,
          onLongPress: onLongPress,
        ),

        // Verbo com conjugação: sinal no canto (com o toque longo ligado,
        // é o que mostra a quem usa que vale segurar o botão)
        if (hasConjugation(button))
          const Positioned(
            top: 7,
            left: 7,
            child: IgnorePointer(child: _ConjugationMark()),
          ),

        // Overlay de seleção (não captura gestos)
        if (isEditMode && isSelected)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: VilaAzul.mare.withAlpha(40),
                  border: Border.all(color: VilaAzul.mare, width: 2.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.check_circle, color: VilaAzul.mare, size: 18),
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
