import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/pictogram_image.dart';
import '../domain/entities/pictogram.dart';
import '../providers/image_bank_providers.dart';

/// Abre o seletor de pictogramas em tela cheia.
/// Retorna o [Pictogram] selecionado ou null se cancelado.
Future<Pictogram?> showPictogramPicker(BuildContext context) {
  return showDialog<Pictogram>(
    context: context,
    useSafeArea: false,
    builder: (_) => const _PictogramPickerDialog(),
  );
}

class _PictogramPickerDialog extends ConsumerStatefulWidget {
  const _PictogramPickerDialog();

  @override
  ConsumerState<_PictogramPickerDialog> createState() =>
      _PictogramPickerDialogState();
}

class _PictogramPickerDialogState
    extends ConsumerState<_PictogramPickerDialog> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Selecionar pictograma'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Cancelar',
            onPressed: () => Navigator.pop(context),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Buscar: comer, água, sim…',
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
                onChanged: _onSearch,
              ),
            ),
          ),
        ),
        body: _query.isEmpty
            ? _AllGrid(onPick: (p) => Navigator.pop(context, p))
            : _SearchGrid(
                query: _query,
                onPick: (p) => Navigator.pop(context, p),
              ),
      ),
    );
  }
}

// ── Grid com todos os pictogramas, agrupados por categoria ────────────────────

const _kCatLabels = {
  'acoes':        'Ações',
  'corpo':        'Partes do corpo',
  'substantivos': 'Substantivos',
  'adverbios':    'Advérbios',
  'adjetivos':    'Adjetivos',
};

class _AllGrid extends ConsumerWidget {
  final void Function(Pictogram) onPick;
  const _AllGrid({required this.onPick});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(allPictogramsProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erro: $e')),
      data: (all) {
        // Agrupa por categoria preservando a ordem
        final categories = <String>[];
        final byCategory = <String, List<Pictogram>>{};
        for (final p in all) {
          if (!byCategory.containsKey(p.category)) {
            categories.add(p.category);
            byCategory[p.category] = [];
          }
          byCategory[p.category]!.add(p);
        }

        return CustomScrollView(
          slivers: [
            for (final cat in categories) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    _kCatLabels[cat] ?? cat,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
              SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, i) =>
                      _PictogramTile(p: byCategory[cat]![i], onPick: onPick),
                  childCount: byCategory[cat]!.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  childAspectRatio: 0.85,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        );
      },
    );
  }
}

// ── Grid de resultados filtrados ──────────────────────────────────────────────

class _SearchGrid extends ConsumerWidget {
  final String query;
  final void Function(Pictogram) onPick;
  const _SearchGrid({required this.query, required this.onPick});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(pictogramSearchProvider(query));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erro: $e')),
      data: (results) => results.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off,
                      size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    'Nenhum pictograma encontrado\npara "$query"',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                childAspectRatio: 0.85,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: results.length,
              itemBuilder: (_, i) =>
                  _PictogramTile(p: results[i], onPick: onPick),
            ),
    );
  }
}

// ── Item do grid ──────────────────────────────────────────────────────────────

class _PictogramTile extends StatelessWidget {
  final Pictogram p;
  final void Function(Pictogram) onPick;

  const _PictogramTile({required this.p, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onPick(p),
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: PictogramImage(imageRef: p.assetPath),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: Text(
              p.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
