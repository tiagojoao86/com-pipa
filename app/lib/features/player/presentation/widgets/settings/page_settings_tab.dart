import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/platform.dart';

import '../../../../../features/sharing/providers/sharing_providers.dart';
import '../../../providers/player_providers.dart';
import 'settings_drawer.dart';

const _bgColors = <Color>[
  Colors.white,
  Color(0xFFE3F2FD), // azul claro
  Color(0xFFE8F5E9), // verde claro
  Color(0xFFFFFDE7), // amarelo claro
  Color(0xFFFCE4EC), // rosa claro
  Color(0xFFF3E5F5), // lilás claro
  Color(0xFFFFF3E0), // laranja claro
  Color(0xFFF5F5F5), // cinza claro
];

class PageSettingsTab extends ConsumerStatefulWidget {
  const PageSettingsTab({super.key});

  @override
  ConsumerState<PageSettingsTab> createState() => _PageSettingsTabState();
}

class _PageSettingsTabState extends ConsumerState<PageSettingsTab> {
  bool _exporting = false;

  Future<void> _exportPage() async {
    final state = ref.read(playerNotifierProvider);
    final page = ref.read(playerNotifierProvider.notifier).currentPage;
    if (page == null) return;

    setState(() => _exporting = true);
    try {
      await ref.read(exportServiceProvider).sharePage(
            page,
            state.currentPageButtons,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erro ao exportar: $e')));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(playerNotifierProvider);
    final notifier = ref.read(playerNotifierProvider.notifier);
    final page = notifier.currentPage;
    final canEdit = state.board?.canEdit ?? true;

    if (page == null) {
      return Center(
        child: Text(
          'Nenhuma página selecionada.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      );
    }

    return ListView(
      children: [
        // ─── Título
        sectionHeader('Título'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  page.title,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              if (canEdit)
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final name = await showRenameDialog(
                    context,
                    title: 'Renomear página',
                    currentValue: page.title,
                  );
                  if (name != null && name.isNotEmpty) {
                    notifier.updateCurrentPage(title: name);
                  }
                },
              ),
            ],
          ),
        ),

        if (canEdit) ...[
        // ─── Cor de fundo
        sectionHeader('Cor de fundo'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _bgColors.map((color) {
              final isSelected = page.bgColor == color.toARGB32();
              return GestureDetector(
                onTap: () =>
                    notifier.updateCurrentPage(bgColor: color.toARGB32()),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey.shade400,
                      width: isSelected ? 2.5 : 1,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check,
                          size: 18,
                          color: Colors.grey.shade700,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ),

        // ─── Layout override
        sectionHeader('Layout (override da prancha)'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (page.layoutRows == null && page.layoutCols == null)
                Text(
                  'Usando layout da prancha (${state.board?.defaultLayoutRows ?? 4}×${state.board?.defaultLayoutCols ?? 4})',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                )
              else
                Row(
                  children: [
                    CounterRow(
                      label: 'Linhas',
                      value: page.layoutRows ??
                          (state.board?.defaultLayoutRows ?? 4),
                      onChanged: (v) =>
                          notifier.updateCurrentPage(layoutRows: v),
                    ),
                    const SizedBox(width: 24),
                    CounterRow(
                      label: 'Colunas',
                      value: page.layoutCols ??
                          (state.board?.defaultLayoutCols ?? 4),
                      onChanged: (v) =>
                          notifier.updateCurrentPage(layoutCols: v),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              if (page.layoutRows != null || page.layoutCols != null)
                TextButton(
                  onPressed: () =>
                      notifier.updateCurrentPage(clearLayoutOverride: true),
                  child: const Text('Usar layout da prancha'),
                )
              else
                TextButton(
                  onPressed: () {
                    final board = state.board;
                    notifier.updateCurrentPage(
                      layoutRows: board?.defaultLayoutRows ?? 4,
                      layoutCols: board?.defaultLayoutCols ?? 4,
                    );
                  },
                  child: const Text('Definir layout específico para esta página'),
                ),
            ],
          ),
        ),
        ],
        // ─── Exportar página (no portal, o .pipa sai pela lista de pranchas)
        if (!kInPortal) ...[
          sectionHeader('Compartilhar'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: FilledButton.icon(
              icon: const Icon(Icons.upload, size: 18),
              label: const Text('Exportar esta página'),
              onPressed: _exporting ? null : _exportPage,
            ),
          ),
          if (_exporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: LinearProgressIndicator(),
            ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
