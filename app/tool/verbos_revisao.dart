// Gera docs/VERBOS_REVISAO.md: como o app conjuga os verbos especiais e
// alguns regulares, para o especialista revisar.
//   cd app && dart run tool/verbos_revisao.dart
import 'dart:io';

import 'package:pipa/features/player/domain/known_verbs.dart';
import 'package:pipa/features/player/domain/verb_conjugation.dart';

const _regulars = [
  'falar',
  'comer',
  'partir',
  'brincar',
  'chegar',
  'almoçar',
  'passear',
  'conhecer',
  'proteger',
  'dirigir',
  'distinguir',
  'sair',
  'cair',
  'produzir',
  'tomar banho',
];

const _persons = [
  ('eu', VerbPerson.eu),
  ('tu', VerbPerson.tu),
  ('você / ele', VerbPerson.ele),
  ('nós', VerbPerson.nos),
  ('eles', VerbPerson.eles),
];

void main() {
  final groups = {
    'Regulares (amostra das regras e mudanças de grafia)': _regulars,
    ...specialVerbsForReview(),
  };
  final out = StringBuffer()
    ..writeln('# Conjugação de verbos — revisão do especialista')
    ..writeln()
    ..writeln(
      'Gerado por `app/tool/verbos_revisao.dart` a partir do código do '
      'app: é exatamente o que aparece no popup. Para corrigir, anote ao '
      'lado da forma errada a forma certa.',
    )
    ..writeln()
    ..writeln('- O futuro é sempre "vou + verbo" ("vou comer").')
    ..writeln(
      '- "Você" usa as mesmas formas de "ele"; a prancha escolhe se '
      'mostra "tu" ou "você".',
    )
    ..writeln(
      '- Verbos fora destas listas seguem as regras dos regulares '
      '(-ar, -er, -ir).',
    )
    ..writeln();
  // Cada verbo sai uma vez só, no primeiro grupo em que aparece (ex.: "cobrir"
  // está nas listas do presente e do particípio do conjugador)
  final printed = <String>{};
  for (final MapEntry(key: group, value: verbs) in groups.entries) {
    final pending = [
      for (final v in verbs)
        if (!printed.contains(v)) v,
    ];
    if (pending.isEmpty) continue;
    out
      ..writeln('## $group')
      ..writeln();
    for (final verb in pending) {
      printed.add(verb);
      final c = conjugate(verb);
      if (c == null) continue;
      out
        ..writeln('### $verb')
        ..writeln()
        ..writeln('| | passado | presente | futuro |')
        ..writeln('|---|---|---|---|');
      for (final (label, p) in _persons) {
        out.writeln(
          '| $label | ${c.form(VerbTense.past, p)} | '
          '${c.form(VerbTense.present, p)} | ${c.form(VerbTense.future, p)} |',
        );
      }
      out
        ..writeln()
        ..writeln('Gerúndio: **${c.gerund}** · particípio: **${c.participle}**')
        ..writeln();
    }
  }
  // Lista usada para o aviso "não é reconhecida como verbo" no editor
  final known = knownVerbs.toList()..sort();
  out
    ..writeln('## Verbos conhecidos (${known.length})')
    ..writeln()
    ..writeln(
      'Com um verbo fora desta lista (e das tabelas acima), o editor '
      'avisa que a palavra não é reconhecida como verbo. Os que não estão '
      'acima seguem as regras dos regulares. Para incluir um verbo, '
      'anote-o aqui; fica em `app/lib/features/player/domain/known_verbs.dart`.',
    )
    ..writeln();
  for (final letter in {for (final v in known) v[0]}) {
    out
      ..writeln(
        '**${letter.toUpperCase()}:** '
        '${known.where((v) => v[0] == letter).join(', ')}',
      )
      ..writeln();
  }
  File('../docs/VERBOS_REVISAO.md').writeAsStringSync(out.toString());
  stdout.writeln('docs/VERBOS_REVISAO.md gerado');
}
