import 'package:flutter/material.dart';

import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/pictogram_image.dart';
import '../../../board/domain/entities/board_button.dart';
import '../../domain/verb_conjugation.dart';

/// Abre a conjugação do verbo do botão? (opção ligada e texto que é verbo)
bool hasConjugation(BoardButton button) =>
    button.conjugateVerb &&
    button.actionVocalize &&
    canConjugate(button.textDisplay);

/// Popup com o verbo conjugado, cada forma com o pictograma do botão.
///
/// Com um pronome logo antes na barra de frase ([previousWord]), mostra só os
/// 3 tempos dessa pessoa; senão, a tabela com as 5 pessoas. O infinitivo, o
/// gerúndio e o particípio aparecem nos dois casos. Tocar numa forma chama [onSelect] com o
/// texto e o que falar.
Future<void> showVerbConjugation(
  BuildContext context, {
  required BoardButton button,
  required bool useTu,
  String? previousWord,
  required void Function(String display, String spoken) onSelect,
}) {
  final display = conjugate(button.textDisplay);
  if (display == null) return Future.value();
  // O texto falado pode ser diferente do mostrado
  final spoken = conjugate(button.textTts ?? '') ?? display;
  final pronoun = previousWord == null ? null : pronounOf(previousWord);

  _Option option(String Function(Conjugation c) form, String caption) =>
      _Option(form(display), form(spoken), caption);
  final nominal = _Row(null, [
    option((c) => c.infinitiveForm, 'infinitivo'),
    option((c) => c.gerund, 'gerúndio'),
    option((c) => c.participle, 'particípio'),
  ]);

  return showDialog<void>(
    context: context,
    builder: (context) {
      void choose(_Option o) {
        Navigator.of(context).pop();
        onSelect(o.display, o.spoken);
      }

      final size = MediaQuery.sizeOf(context);
      return Dialog(
        backgroundColor: VilaAzul.superficie,
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 720,
            maxHeight: size.height * 0.9,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        button.textDisplay,
                        style: const TextStyle(
                          fontFamily: VilaAzul.fonteTitulo,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: VilaAzul.marinho,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Fechar',
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: pronoun != null
                        ? _Grid(
                            button: button,
                            header: [for (final t in VerbTense.values) t.label],
                            rows: [
                              _Row(null, [
                                for (final t in VerbTense.values)
                                  option((c) => c.form(t, pronoun), ''),
                              ]),
                              nominal,
                            ],
                            onSelect: choose,
                          )
                        : _Grid(
                            button: button,
                            header: [for (final t in VerbTense.values) t.label],
                            rows: [
                              for (final p in VerbPerson.forBoard(useTu: useTu))
                                _Row(p.label, [
                                  for (final t in VerbTense.values)
                                    option((c) => c.form(t, p), ''),
                                ]),
                              nominal,
                            ],
                            onSelect: choose,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Option {
  final String display;
  final String spoken;
  final String caption;
  const _Option(this.display, this.spoken, this.caption);
}

class _Row {
  final String? label;
  final List<_Option> options;
  const _Row(this.label, this.options);
}

/// Tabela de botões: 3 colunas (os tempos), com o pronome à esquerda. Cada
/// forma é um botão com o pictograma ao lado do texto, para caber a tabela
/// inteira sem cortar palavras como "vou comer".
class _Grid extends StatelessWidget {
  final BoardButton button;
  final List<String>? header;
  final List<_Row> rows;
  final void Function(_Option) onSelect;

  const _Grid({
    required this.button,
    this.header,
    required this.rows,
    required this.onSelect,
  });

  static const _labelWidth = 56.0;
  static const _captionHeight = 22.0;
  static const _maxTileHeight = 96.0;
  static const _maxTileWidth = 220.0;

  @override
  Widget build(BuildContext context) {
    final hasLabels = rows.any((r) => r.label != null);
    bool hasCaption(_Row r) => r.options.any((o) => o.caption.isNotEmpty);
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelWidth = hasLabels ? _labelWidth : 0.0;
        final captions =
            rows.where(hasCaption).length + (header == null ? 0 : 1);
        final width = ((constraints.maxWidth - labelWidth) / 3).clamp(
          0.0,
          _maxTileWidth,
        );
        final height = constraints.hasBoundedHeight
            ? ((constraints.maxHeight - captions * _captionHeight) /
                      rows.length)
                  .clamp(0.0, _maxTileHeight)
            : _maxTileHeight;

        Widget caption(String text) => SizedBox(
          height: _captionHeight,
          child: Center(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: VilaAzul.texto2),
            ),
          ),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (header != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: labelWidth),
                  for (final h in header!)
                    SizedBox(width: width, child: caption(h)),
                ],
              ),
            for (final row in rows)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: labelWidth,
                    child: row.label == null
                        ? null
                        : Text(
                            row.label!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: VilaAzul.marinho,
                            ),
                          ),
                  ),
                  for (final o in row.options)
                    SizedBox(
                      width: width,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Acima, como os tempos: separa a linha da tabela
                          if (hasCaption(row)) caption(o.caption),
                          SizedBox(
                            height: height,
                            child: _FormButton(
                              button: button,
                              text: o.display,
                              onTap: () => onSelect(o),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

/// Uma forma do verbo, com as cores e o pictograma do botão.
class _FormButton extends StatelessWidget {
  final BoardButton button;
  final String text;
  final VoidCallback onTap;

  const _FormButton({
    required this.button,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: button.bgColor != null ? Color(button.bgColor!) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: button.borderColor != null
                ? Color(button.borderColor!)
                : Colors.grey.shade400,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                if (button.imageRef != null) ...[
                  AspectRatio(
                    aspectRatio: 1,
                    child: PictogramImage(imageRef: button.imageRef!),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: button.imageRef == null
                        ? TextAlign.center
                        : TextAlign.start,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: VilaAzul.marinho,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
