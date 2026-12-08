import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/player_providers.dart';
import '../../providers/player_state.dart';
import '../widgets/activity_bar.dart';
import '../widgets/board_grid.dart';
import '../widgets/button_editor_sheet.dart';
import '../widgets/sidebar_widget.dart';
import '../widgets/settings/settings_drawer.dart' show confirmDelete;
import '../widgets/top_bar.dart';
import '../../../../core/platform.dart';
import '../../../../core/theme/brand.dart';
import '../../../sync/domain/entities/sync_status.dart';
import '../../../sync/providers/sync_providers.dart';

class PlayerPage extends ConsumerWidget {
  const PlayerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerNotifierProvider);

    if (playerState.isLoading) {
      return const Scaffold(body: _Loading());
    }

    if (playerState.board == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Nenhuma prancha disponível.',
            style: TextStyle(fontSize: 20),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: _EditShortcuts(
          child: Column(
            children: [
              const TopBar(),
              Expanded(child: _PlayerContent(playerState: playerState)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Atalhos de teclado no modo edição (computador, teclado no tablet) ──────

/// Esc: cancela a seleção ou, sem seleção, sai do modo edição.
/// Delete/Backspace: exclui os botões selecionados (com confirmação).
class _EditShortcuts extends ConsumerWidget {
  final Widget child;
  const _EditShortcuts({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(playerNotifierProvider.notifier);

    Future<void> deleteSelected() async {
      final ids = ref.read(playerNotifierProvider).selectedButtonIds;
      if (ids.isEmpty) return;
      final ok = await confirmDelete(
        context,
        ids.length == 1
            ? 'Excluir o botão selecionado?'
            : 'Excluir os ${ids.length} botões selecionados?',
      );
      if (ok) await notifier.deleteButtons(ids);
    }

    void escape() {
      final state = ref.read(playerNotifierProvider);
      if (state.selectedButtonIds.isNotEmpty) {
        notifier.clearSelection();
      } else if (state.isEditMode) {
        notifier.toggleEditMode();
      }
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): escape,
        const SingleActivator(LogicalKeyboardKey.delete): deleteSelected,
        const SingleActivator(LogicalKeyboardKey.backspace): deleteSelected,
      },
      // autofocus: recebe as teclas sem precisar clicar antes
      child: Focus(autofocus: true, child: child),
    );
  }
}

class _PlayerContent extends ConsumerWidget {
  final PlayerState playerState;

  const _PlayerContent({required this.playerState});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(playerNotifierProvider.notifier);
    final board = playerState.board!;
    final (rows, cols) = notifier.currentLayout;
    final isEditMode = playerState.isEditMode;
    final hasSelection = playerState.selectedButtonIds.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final sidebarWidth =
            board.showSidebar ? constraints.maxWidth / (cols + 1) : 0.0;

        return Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  // Barra de atividades no modo uso; barra de edição no modo edição
                  if (!isEditMode && board.showActivityBar)
                    const ActivityBar()
                  else if (isEditMode)
                    _EditModeBar(
                      selectedCount: playerState.selectedButtonIds.length,
                      onBatchEdit: hasSelection
                          ? () => showBatchButtonEditor(
                                context,
                                notifier: notifier,
                                state: playerState,
                              )
                          : null,
                      onClearSelection:
                          hasSelection ? notifier.clearSelection : null,
                    ),
                  Expanded(
                    child: BoardGrid(rows: rows, cols: cols),
                  ),
                ],
              ),
            ),
            if (board.showSidebar)
              SizedBox(
                width: sidebarWidth,
                child: const SidebarWidget(),
              ),
          ],
        );
      },
    );
  }
}

// ─── Barra do modo edição ─────────────────────────────────────────────────────

class _EditModeBar extends StatelessWidget {
  final int selectedCount;
  final VoidCallback? onBatchEdit;
  final VoidCallback? onClearSelection;

  const _EditModeBar({
    required this.selectedCount,
    this.onBatchEdit,
    this.onClearSelection,
  });

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedCount > 0;

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: hasSelection
            ? VilaAzul.nevoaClaro
            : VilaAzul.argilaClaro,
        border: Border(
          bottom: BorderSide(
            color: hasSelection
                ? VilaAzul.nevoa
                : VilaAzul.argila,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            hasSelection ? Icons.checklist : Icons.info_outline,
            size: 18,
            color: hasSelection
                ? VilaAzul.mare
                : VilaAzul.terracotaEscuro,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hasSelection
                  ? '$selectedCount ${selectedCount == 1 ? 'botão selecionado' : 'botões selecionados'}'
                  : 'Toque para editar • Arraste para mudar de lugar • Pressione longo para selecionar vários',
              style: TextStyle(
                fontSize: 12,
                color: hasSelection
                    ? VilaAzul.mare
                    : VilaAzul.terracotaEscuro,
              ),
            ),
          ),
          if (hasSelection) ...[
            TextButton.icon(
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Editar lote'),
              onPressed: onBatchEdit,
              style: TextButton.styleFrom(
                foregroundColor: VilaAzul.mare,
                visualDensity: VisualDensity.compact,
              ),
            ),
            TextButton(
              onPressed: onClearSelection,
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Cancelar'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Abrindo a prancha. No portal ela só abre depois do primeiro sync: mostra
/// o que está acontecendo e, se o sync falhar, deixa tentar de novo.
class _Loading extends ConsumerWidget {
  const _Loading();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kInPortal) return const Center(child: CircularProgressIndicator());
    final sync = ref.watch(syncNotifierProvider);
    final failed = sync.phase == SyncPhase.error;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (failed)
              const Icon(Icons.cloud_off, size: 40, color: VilaAzul.mare)
            else
              const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              failed
                  ? 'Não foi possível carregar a prancha.'
                  : 'Carregando a prancha…',
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            if (failed) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () =>
                    ref.read(syncNotifierProvider.notifier).sync(),
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar de novo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
