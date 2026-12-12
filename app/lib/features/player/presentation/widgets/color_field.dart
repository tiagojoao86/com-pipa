import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../auth/providers/auth_providers.dart';

// ─── Últimas cores usadas ────────────────────────────────────────────────────

const _white = 0xFFFFFFFF;

/// Tons claros para quem ainda não usou nenhuma cor (a paleta antiga).
const _starterColors = [
  0xFFFFEBEE, // vermelho claro
  0xFFFFF3E0, // laranja claro
  0xFFFFFDE7, // amarelo claro
  0xFFE8F5E9, // verde claro
  0xFFE3F2FD, // azul claro
];

const _maxRecent = 5;

/// As últimas cores usadas nos botões, guardadas no aparelho (no portal, no
/// navegador). Branco e "sem cor" ficam sempre à mão e não entram.
final recentColorsProvider =
    StateNotifierProvider<RecentColorsNotifier, List<int>>(
      (ref) => RecentColorsNotifier(ref.watch(sharedPreferencesProvider)),
    );

class RecentColorsNotifier extends StateNotifier<List<int>> {
  final SharedPreferences _prefs;
  static const _key = 'recent_colors';

  RecentColorsNotifier(this._prefs)
    : super([
        for (final s in _prefs.getStringList(_key) ?? const <String>[])
          ?int.tryParse(s),
      ]);

  /// Coloca as cores na frente da lista (a primeira fica primeiro).
  Future<void> use(Iterable<int?> colors) async {
    final used = [
      for (final c in colors)
        if (c != null && c != _white) c,
    ];
    if (used.isEmpty) return;
    final next = {...used, ...state}.take(_maxRecent).toList();
    state = next;
    await _prefs.setStringList(_key, [for (final c in next) '$c']);
  }
}

// ─── Copiar e colar cores ────────────────────────────────────────────────────

/// Fundo e borda copiados de um botão, para colar em outro.
typedef CopiedColors = ({int? bg, int? border});

final copiedColorsProvider = StateProvider<CopiedColors?>((ref) => null);

/// "Copiar cores" e "Colar cores" do editor. Sem [current] (edição em lote),
/// mostra só o colar.
class ColorClipboardRow extends ConsumerWidget {
  final CopiedColors? current;
  final void Function(CopiedColors colors) onPaste;

  const ColorClipboardRow({super.key, this.current, required this.onPaste});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copied = ref.watch(copiedColorsProvider);
    return Wrap(
      spacing: 8,
      children: [
        if (current != null)
          TextButton.icon(
            icon: const Icon(Icons.copy_outlined, size: 18),
            label: const Text('Copiar cores'),
            onPressed: () {
              ref.read(copiedColorsProvider.notifier).state = current;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Cores copiadas. Abra outro botão e toque em "Colar cores".',
                  ),
                ),
              );
            },
          ),
        TextButton.icon(
          icon: copied == null
              ? const Icon(Icons.content_paste, size: 18)
              : _CopiedPreview(copied),
          label: const Text('Colar cores'),
          onPressed: copied == null ? null : () => onPaste(copied),
        ),
      ],
    );
  }
}

class _CopiedPreview extends StatelessWidget {
  final CopiedColors colors;
  const _CopiedPreview(this.colors);

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    decoration: BoxDecoration(
      color: Color(colors.bg ?? _white),
      shape: BoxShape.circle,
      border: Border.all(
        color: colors.border != null
            ? Color(colors.border!)
            : Colors.grey.shade400,
        width: 2.5,
      ),
    ),
  );
}

// ─── Seletor de cor ──────────────────────────────────────────────────────────

/// Cor do botão: sem cor (opcional), branco, as últimas usadas e "Outra cor",
/// que abre o seletor livre.
class ColorField extends ConsumerWidget {
  final int? selected;
  final bool enabled;
  final bool includeNull;
  final void Function(int?) onSelected;

  const ColorField({
    super.key,
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    this.includeNull = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentColorsProvider);
    final shown = <int>[
      ...recent,
      ..._starterColors.where((c) => !recent.contains(c)),
    ].take(_maxRecent).toList();
    final current = selected;
    // Cor atual que não está entre as mostradas (ex.: escolhida agora)
    final extra =
        current != null && current != _white && !shown.contains(current);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (includeNull)
          _Swatch(
            color: null,
            selected: current == null,
            onTap: enabled ? () => onSelected(null) : null,
          ),
        _Swatch(
          color: _white,
          selected: current == _white,
          onTap: enabled ? () => onSelected(_white) : null,
        ),
        if (extra) _Swatch(color: current, selected: true, onTap: null),
        for (final c in shown)
          _Swatch(
            color: c,
            selected: current == c,
            onTap: enabled ? () => onSelected(c) : null,
          ),
        Tooltip(
          message: 'Outra cor',
          child: InkResponse(
            onTap: enabled
                ? () async {
                    final picked = await showColorPickerDialog(
                      context,
                      initial: current ?? _white,
                    );
                    if (picked != null) onSelected(picked);
                  }
                : null,
            radius: 22,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const SweepGradient(
                  colors: [
                    Colors.red,
                    Colors.yellow,
                    Colors.green,
                    Colors.cyan,
                    Colors.blue,
                    Colors.purple,
                    Colors.red,
                  ],
                ),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: const Icon(Icons.add, size: 18, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  final int? color;
  final bool selected;
  final VoidCallback? onTap;

  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color == null ? Colors.white : Color(color!);
    return Semantics(
      button: true,
      selected: selected,
      label: color == null ? 'Sem cor' : 'Cor ${_hex(color!)}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade400,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: color == null
              ? const Icon(Icons.block, size: 18, color: Colors.grey)
              : selected
              ? Icon(Icons.check, size: 16, color: _onColor(c))
              : null,
        ),
      ),
    );
  }
}

Color _onColor(Color c) =>
    c.computeLuminance() > 0.45 ? Colors.grey.shade800 : Colors.white;

String _hex(int argb) =>
    '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

int? _parseHex(String text) {
  final h = text.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(h)) return null;
  return 0xFF000000 | int.parse(h, radix: 16);
}

// ─── Seletor livre ───────────────────────────────────────────────────────────

/// Seletor livre: quadrado de saturação × claridade, faixa de matiz e o
/// código da cor (#RRGGBB) para acertar um tom exato. Nulo se cancelou.
Future<int?> showColorPickerDialog(
  BuildContext context, {
  required int initial,
}) => showDialog<int>(
  context: context,
  builder: (_) => _ColorPickerDialog(initial: initial),
);

class _ColorPickerDialog extends StatefulWidget {
  final int initial;
  const _ColorPickerDialog({required this.initial});

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late HSVColor _hsv = HSVColor.fromColor(Color(widget.initial));
  late final _hexCtrl = TextEditingController(text: _hex(widget.initial));

  int get _argb => _hsv.toColor().toARGB32();

  @override
  void dispose() {
    _hexCtrl.dispose();
    super.dispose();
  }

  void _set(HSVColor hsv) {
    setState(() => _hsv = hsv);
    _hexCtrl.text = _hex(_argb);
  }

  @override
  Widget build(BuildContext context) {
    final color = _hsv.toColor();
    return AlertDialog(
      title: const Text('Escolher cor'),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SaturationValueBox(hsv: _hsv, onChanged: _set),
              const SizedBox(height: 16),
              _HueBar(hsv: _hsv, onChanged: _set),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _hexCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Código da cor',
                        hintText: '#RRGGBB',
                      ),
                      onChanged: (text) {
                        final c = _parseHex(text);
                        if (c != null) {
                          setState(() => _hsv = HSVColor.fromColor(Color(c)));
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _argb),
          child: const Text('Usar esta cor'),
        ),
      ],
    );
  }
}

class _SaturationValueBox extends StatelessWidget {
  final HSVColor hsv;
  final ValueChanged<HSVColor> onChanged;

  const _SaturationValueBox({required this.hsv, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        const h = 180.0;
        void update(Offset p) => onChanged(
          hsv
              .withSaturation((p.dx / w).clamp(0.0, 1.0))
              .withValue(1 - (p.dy / h).clamp(0.0, 1.0)),
        );
        return GestureDetector(
          onPanDown: (d) => update(d.localPosition),
          onPanUpdate: (d) => update(d.localPosition),
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: LinearGradient(
                        colors: [
                          Colors.white,
                          HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor(),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: hsv.saturation * w - 10,
                  top: (1 - hsv.value) * h - 10,
                  child: _Thumb(color: hsv.toColor()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HueBar extends StatelessWidget {
  final HSVColor hsv;
  final ValueChanged<HSVColor> onChanged;

  const _HueBar({required this.hsv, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        void update(Offset p) =>
            onChanged(hsv.withHue((p.dx / w).clamp(0.0, 1.0) * 359.9));
        return GestureDetector(
          onPanDown: (d) => update(d.localPosition),
          onPanUpdate: (d) => update(d.localPosition),
          child: SizedBox(
            width: w,
            height: 28,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          for (var h = 0; h <= 360; h += 60)
                            HSVColor.fromAHSV(1, h % 360, 1, 1).toColor(),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: hsv.hue / 360 * w - 10,
                  top: 4,
                  child: _Thumb(
                    color: HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Thumb extends StatelessWidget {
  final Color color;
  const _Thumb({required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black38)],
    ),
  );
}
