import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/player_providers.dart';
import '../../providers/player_state.dart';
import 'board_button_widget.dart';
import 'button_editor_sheet.dart' show showSidebarButtonEditor;

class SidebarWidget extends ConsumerWidget {
  const SidebarWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buttons = ref.watch(
      playerNotifierProvider.select((s) => s.sidebarButtons),
    );
    final sidebarRows = ref.watch(
      playerNotifierProvider.select((s) => s.board?.sidebarRows ?? 4),
    );
    final isEditMode = ref.watch(
      playerNotifierProvider.select((s) => s.isEditMode),
    );
    final state = ref.read(playerNotifierProvider);
    final notifier = ref.read(playerNotifierProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: Colors.grey.shade300)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemExtent = constraints.maxHeight / sidebarRows;
          return isEditMode
              ? _EditableSidebar(
                  buttons: buttons,
                  itemExtent: itemExtent,
                  notifier: notifier,
                  state: state,
                )
              : _PlaySidebar(
                  buttons: buttons,
                  itemExtent: itemExtent,
                  notifier: notifier,
                );
        },
      ),
    );
  }
}

// ── Modo reprodução ───────────────────────────────────────────────────────────

class _PlaySidebar extends StatelessWidget {
  final List<dynamic> buttons;
  final double itemExtent;
  final PlayerNotifier notifier;

  const _PlaySidebar({
    required this.buttons,
    required this.itemExtent,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    if (buttons.isEmpty) return const SizedBox.expand();

    return ListView.builder(
      itemExtent: itemExtent,
      itemCount: buttons.length,
      itemBuilder: (context, index) {
        final button = buttons[index];
        return SizedBox(
          height: itemExtent,
          child: SidebarButtonWidget(
            button: button,
            onTap: () => notifier.onSidebarButtonTap(button),
          ),
        );
      },
    );
  }
}

// ── Modo edição ───────────────────────────────────────────────────────────────

class _EditableSidebar extends StatelessWidget {
  final List<dynamic> buttons;
  final double itemExtent;
  final PlayerNotifier notifier;
  final PlayerState state;

  const _EditableSidebar({
    required this.buttons,
    required this.itemExtent,
    required this.notifier,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    // Reserva altura para o botão "+"
    const addButtonHeight = 48.0;

    return Column(
      children: [
        Expanded(
          child: ReorderableListView.builder(
            itemExtent: itemExtent,
            itemCount: buttons.length,
            onReorderItem: (oldIndex, newIndex) {
              final ids = buttons.map((b) => b.id as String).toList();
              ids.insert(newIndex, ids.removeAt(oldIndex));
              notifier.reorderSidebarButtons(ids);
            },
            proxyDecorator: (child, index, animation) =>
                Material(elevation: 4, child: child),
            itemBuilder: (context, index) {
              final button = buttons[index];
              return _EditableSidebarButton(
                key: ValueKey(button.id),
                button: button,
                height: itemExtent,
                onTap: () => showSidebarButtonEditor(
                  context,
                  notifier: notifier,
                  state: state,
                  button: button,
                ),
              );
            },
          ),
        ),
        _AddButton(
          height: addButtonHeight,
          onTap: () => showSidebarButtonEditor(
            context,
            notifier: notifier,
            state: state,
          ),
        ),
      ],
    );
  }
}

class _EditableSidebarButton extends StatelessWidget {
  final dynamic button;
  final double height;
  final VoidCallback onTap;

  const _EditableSidebarButton({
    super.key,
    required this.button,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          SidebarButtonWidget(button: button, onTap: onTap),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.edit, size: 12, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final double height;
  final VoidCallback onTap;

  const _AddButton({required this.height, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
          color: Theme.of(context)
              .colorScheme
              .primaryContainer
              .withValues(alpha: 0.3),
        ),
        child: Icon(
          Icons.add,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
