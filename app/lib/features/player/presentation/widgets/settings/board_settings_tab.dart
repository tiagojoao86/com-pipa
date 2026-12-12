import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/platform.dart';
import '../../../../../features/board/board_providers.dart';
import '../../../../../features/sharing/data/import_service.dart';
import '../../../../../features/sharing/providers/sharing_providers.dart';
import '../../../../../features/sync/providers/sync_providers.dart';
import '../../../providers/player_providers.dart';
import '../../../providers/player_state.dart';
import 'settings_drawer.dart';

class BoardSettingsTab extends ConsumerWidget {
  const BoardSettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playerNotifierProvider);
    final notifier = ref.read(playerNotifierProvider.notifier);
    final canEdit = state.board?.canEdit ?? true;

    return ListView(
      children: [
        _BoardHeader(state: state, notifier: notifier),
        if (!canEdit) const _ReadOnlyBanner(),
        if (canEdit) ...[
          _VisibilitySection(state: state, notifier: notifier),
          _DefaultLayoutSection(state: state, notifier: notifier),
          _ConjugationSection(state: state, notifier: notifier),
          _PagesSection(state: state, notifier: notifier),
        ],
        // No portal: .pipa e troca de prancha ficam na lista do portal
        if (!kInPortal) ...[
          _SharingSection(state: state, notifier: notifier),
          _BoardSwitcherSection(state: state, notifier: notifier),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

// ─── Somente leitura ─────────────────────────────────────────────────────────

class _ReadOnlyBanner extends StatelessWidget {
  const _ReadOnlyBanner();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const ListTile(
        leading: Icon(Icons.visibility_outlined),
        title: Text('Somente leitura'),
        subtitle: Text(
          'Esta prancha foi compartilhada com você como leitor. '
          'Para modificá-la, faça uma cópia no portal ou peça ao dono '
          'permissão de editor.',
        ),
      ),
    );
  }
}

// ─── Header: nome da prancha + excluir ──────────────────────────────────────

class _BoardHeader extends ConsumerWidget {
  final PlayerState state;
  final PlayerNotifier notifier;

  const _BoardHeader({required this.state, required this.notifier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = state.board;
    if (board == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Nenhuma prancha carregada.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              board.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (!board.isOwner)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Chip(
                label: Text(board.role.label),
                visualDensity: VisualDensity.compact,
              ),
            ),
          if (board.canEdit)
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Renomear',
            onPressed: () async {
              final name = await showRenameDialog(
                context,
                title: 'Renomear prancha',
                currentValue: board.title,
              );
              if (name != null && name.isNotEmpty) {
                notifier.renameCurrentBoard(name);
              }
            },
          ),
          if (!board.isOwner && !kInPortal)
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              tooltip: 'Sair da prancha',
              onPressed: () => _leave(context, ref),
            ),
          if (board.isOwner && !kInPortal)
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Excluir prancha',
            onPressed: () async {
              final ok = await confirmDelete(
                context,
                'Excluir "${board.title}"? Todas as páginas e botões serão removidos.',
              );
              if (!context.mounted) return;
              if (ok) {
                await notifier.deleteCurrentBoard();
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final board = state.board!;
    final ok = await confirmDelete(
      context,
      'Sair de "${board.title}"? Ela será removida deste tablet e você perde '
      'o acesso. O dono pode compartilhar de novo.',
      title: 'Sair da prancha',
      confirmLabel: 'Sair',
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(syncNotifierProvider.notifier).leaveBoard(board.id);
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível sair da prancha: $e')),
        );
      }
    }
  }
}

// ─── Visibilidade ────────────────────────────────────────────────────────────

class _VisibilitySection extends StatelessWidget {
  final PlayerState state;
  final PlayerNotifier notifier;

  const _VisibilitySection({required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final board = state.board;
    if (board == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeader('Visibilidade'),
        SwitchListTile(
          value: board.showActivityBar,
          title: const Text('Barra de atividades'),
          dense: true,
          onChanged: (v) =>
              notifier.updateBoardSettings(showActivityBar: v),
        ),
        SwitchListTile(
          value: board.showSidebar,
          title: const Text('Barra lateral'),
          dense: true,
          onChanged: (v) =>
              notifier.updateBoardSettings(showSidebar: v),
        ),
        if (board.showSidebar) _SidebarRowsSlider(state: state, notifier: notifier),
      ],
    );
  }
}

// ─── Conjugação de verbos ────────────────────────────────────────────────────

class _ConjugationSection extends StatelessWidget {
  final PlayerState state;
  final PlayerNotifier notifier;

  const _ConjugationSection({required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final board = state.board;
    if (board == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeader('Conjugação de verbos'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Você')),
              ButtonSegment(value: true, label: Text('Tu')),
            ],
            selected: {board.useTu},
            showSelectedIcon: false,
            onSelectionChanged: (v) =>
                notifier.updateBoardSettings(useTu: v.first),
          ),
        ),
        SwitchListTile(
          value: board.conjugationLongPress,
          title: const Text('Toque longo mostra as conjugações'),
          subtitle: Text(
            board.conjugationLongPress
                ? 'O toque curto fala o verbo.'
                : 'O toque curto já mostra as conjugações.',
          ),
          dense: true,
          onChanged: (v) =>
              notifier.updateBoardSettings(conjugationLongPress: v),
        ),
      ],
    );
  }
}

class _SidebarRowsSlider extends StatelessWidget {
  final PlayerState state;
  final PlayerNotifier notifier;

  const _SidebarRowsSlider({required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final rows = state.board?.sidebarRows ?? 4;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        children: [
          const Text('Linhas da barra lateral', style: TextStyle(fontSize: 14)),
          Expanded(
            child: Slider(
              value: rows.toDouble(),
              min: 2,
              max: 10,
              divisions: 8,
              label: rows.toString(),
              onChanged: (v) =>
                  notifier.updateBoardSettings(sidebarRows: v.round()),
            ),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$rows',
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Layout padrão ───────────────────────────────────────────────────────────

class _DefaultLayoutSection extends StatelessWidget {
  final PlayerState state;
  final PlayerNotifier notifier;

  const _DefaultLayoutSection({required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final board = state.board;
    if (board == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeader('Layout padrão da prancha'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              CounterRow(
                label: 'Linhas',
                value: board.defaultLayoutRows,
                onChanged: (v) =>
                    notifier.updateBoardSettings(defaultLayoutRows: v),
              ),
              const SizedBox(width: 24),
              CounterRow(
                label: 'Colunas',
                value: board.defaultLayoutCols,
                onChanged: (v) =>
                    notifier.updateBoardSettings(defaultLayoutCols: v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Páginas ─────────────────────────────────────────────────────────────────

class _PagesSection extends StatelessWidget {
  final PlayerState state;
  final PlayerNotifier notifier;

  const _PagesSection({required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 8, 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'PÁGINAS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    letterSpacing: 1,
                  ),
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Nova página'),
                onPressed: () => _createPage(context),
              ),
            ],
          ),
        ),
        if (state.pages.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Nenhuma página. Crie uma acima.',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.pages.length,
            onReorderItem: (oldIndex, newIndex) {
              final reordered = [...state.pages];
              final item = reordered.removeAt(oldIndex);
              reordered.insert(newIndex, item);
              notifier.reorderPages(reordered.map((p) => p.id).toList());
            },
            itemBuilder: (context, index) {
              final page = state.pages[index];
              final isCurrent = page.id == state.currentPageId;
              return ListTile(
                key: ValueKey(page.id),
                dense: true,
                leading: const Icon(Icons.drag_handle, color: Colors.grey),
                title: Text(
                  page.title,
                  style: TextStyle(
                    fontWeight:
                        isCurrent ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCurrent)
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(Icons.check_circle,
                            size: 16, color: Colors.green),
                      ),
                    IconButton(
                      icon: const Icon(Icons.copy_outlined, size: 18),
                      tooltip: 'Copiar página',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => notifier.copyPage(page.id),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: Colors.red),
                      tooltip: 'Excluir página',
                      visualDensity: VisualDensity.compact,
                      onPressed: () async {
                        if (state.pages.length == 1) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'A prancha precisa ter ao menos uma página.'),
                            ),
                          );
                          return;
                        }
                        final ok = await confirmDelete(
                          context,
                          'Excluir "${page.title}"? Os botões também serão removidos.',
                        );
                        if (ok) notifier.deletePage(page.id);
                      },
                    ),
                  ],
                ),
                onTap: () {
                  notifier.navigateToPage(page.id);
                  Navigator.pop(context);
                },
              );
            },
          ),
      ],
    );
  }

  Future<void> _createPage(BuildContext context) async {
    final name = await showRenameDialog(
      context,
      title: 'Nova página',
      currentValue: '',
      label: 'Título da página',
    );
    if (name != null && name.isNotEmpty) {
      notifier.createPage(title: name);
    }
  }
}

// ─── Exportar / Importar ─────────────────────────────────────────────────────

class _SharingSection extends ConsumerStatefulWidget {
  final PlayerState state;
  final PlayerNotifier notifier;

  const _SharingSection({required this.state, required this.notifier});

  @override
  ConsumerState<_SharingSection> createState() => _SharingSectionState();
}

class _SharingSectionState extends ConsumerState<_SharingSection> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final board = widget.state.board;
    if (board == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeader('Compartilhar'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.upload, size: 18),
                label: const Text('Exportar prancha'),
                onPressed: _busy ? null : _exportBoard,
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Importar'),
                onPressed: _busy ? null : _import,
              ),
            ],
          ),
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }

  Future<void> _exportBoard() async {
    setState(() => _busy = true);
    try {
      final state = widget.state;
      final board = state.board!;
      final pages = state.pages;
      final repository = ref.read(boardRepositoryProvider);

      // Busca botões de todas as páginas diretamente do repositório
      final buttonsByPage = <String, List<dynamic>>{};
      for (final page in pages) {
        buttonsByPage[page.id] = await repository.getButtonsForPage(page.id);
      }

      await ref.read(exportServiceProvider).shareBoard(
            board,
            pages,
            Map.fromEntries(buttonsByPage.entries
                .map((e) => MapEntry(e.key, e.value.cast()))),
            state.sidebarButtons,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao exportar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pipa'],
    );
    if (result == null || result.files.single.path == null) return;
    if (!mounted) return;

    setState(() => _busy = true);
    try {
      final bytes = await File(result.files.single.path!).readAsBytes();
      final service = ref.read(importServiceProvider);
      final imported = await service.importFromBytes(
        bytes,
        // Página importada entra na prancha atual — não numa de leitor
        currentBoardId: (widget.state.board?.canEdit ?? false)
            ? widget.state.board?.id
            : null,
      );

      await widget.notifier.reloadBoards();

      if (mounted) {
        final msg = switch (imported) {
          ImportedBoard(board: final b) =>
            'Prancha "${b.title}" importada com sucesso.',
          ImportedPage(page: final pg) =>
            'Página "${pg.title}" adicionada à prancha atual.',
        };
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao importar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

// ─── Trocar prancha ──────────────────────────────────────────────────────────

class _BoardSwitcherSection extends StatelessWidget {
  final PlayerState state;
  final PlayerNotifier notifier;

  const _BoardSwitcherSection({required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 8, 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'PRANCHAS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    letterSpacing: 1,
                  ),
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Nova prancha'),
                onPressed: () => _createBoard(context),
              ),
            ],
          ),
        ),
        ...state.allBoards.map((board) {
          final isActive = board.id == state.board?.id;
          return ListTile(
            dense: true,
            leading: Icon(
              isActive ? Icons.check_circle : Icons.grid_view_outlined,
              color: isActive
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
              size: 20,
            ),
            title: Text(board.title),
            subtitle: board.isOwner
                ? null
                : Text('Compartilhada · ${board.role.label}'),
            onTap: isActive
                ? null
                : () async {
                    await notifier.switchBoard(board.id);
                    if (context.mounted) Navigator.pop(context);
                  },
          );
        }),
      ],
    );
  }

  Future<void> _createBoard(BuildContext context) async {
    final name = await showRenameDialog(
      context,
      title: 'Nova prancha',
      currentValue: '',
      label: 'Nome da prancha',
    );
    if (name != null && name.isNotEmpty) {
      await notifier.createNewBoard(title: name);
      if (context.mounted) Navigator.pop(context);
    }
  }
}
