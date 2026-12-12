import 'package:flutter_test/flutter_test.dart';
import 'package:pipa/features/player/domain/known_verbs.dart';
import 'package:pipa/features/player/domain/verb_conjugation.dart';

/// Presente, passado e futuro nas 5 pessoas (eu, tu, ele, nós, eles).
Map<VerbTense, List<String>> _table(String text) {
  final c = conjugate(text)!;
  const persons = [
    VerbPerson.eu,
    VerbPerson.tu,
    VerbPerson.ele,
    VerbPerson.nos,
    VerbPerson.eles,
  ];
  return {
    for (final t in VerbTense.values)
      t: [for (final p in persons) c.form(t, p)],
  };
}

void main() {
  test('regulares nas três conjugações', () {
    expect(_table('comer'), {
      VerbTense.past: ['comi', 'comeste', 'comeu', 'comemos', 'comeram'],
      VerbTense.present: ['como', 'comes', 'come', 'comemos', 'comem'],
      VerbTense.future: [
        'vou comer',
        'vais comer',
        'vai comer',
        'vamos comer',
        'vão comer',
      ],
    });
    expect(_table('brincar')[VerbTense.past], [
      'brinquei',
      'brincaste',
      'brincou',
      'brincamos',
      'brincaram',
    ]);
    expect(_table('abrir')[VerbTense.present], [
      'abro',
      'abres',
      'abre',
      'abrimos',
      'abrem',
    ]);
    expect(conjugate('abrir')!.participle, 'aberto');
    expect(conjugate('encobrir')!.participle, 'encoberto');
    // Dois particípios: usa o regular ("aceito" já é o presente)
    expect(conjugate('aceitar')!.participle, 'aceitado');
    expect(conjugate('acender')!.participle, 'acendido');
    expect(conjugate('pagar')!.participle, 'pago');
    expect(conjugate('Tomar banho')!.infinitiveForm, 'Tomar banho');
    expect(conjugate('pular')!.gerund, 'pulando');
  });

  test('mudanças de grafia', () {
    expect(conjugate('chegar')!.form(VerbTense.past, VerbPerson.eu), 'cheguei');
    expect(
      conjugate('almoçar')!.form(VerbTense.past, VerbPerson.eu),
      'almocei',
    );
    expect(
      conjugate('conhecer')!.form(VerbTense.present, VerbPerson.eu),
      'conheço',
    );
    expect(
      conjugate('proteger')!.form(VerbTense.present, VerbPerson.eu),
      'protejo',
    );
    expect(
      conjugate('dirigir')!.form(VerbTense.present, VerbPerson.eu),
      'dirijo',
    );
    expect(_table('passear')[VerbTense.present], [
      'passeio',
      'passeias',
      'passeia',
      'passeamos',
      'passeiam',
    ]);
    expect(_table('sair')[VerbTense.present], [
      'saio',
      'sais',
      'sai',
      'saímos',
      'saem',
    ]);
    expect(_table('sair')[VerbTense.past], [
      'saí',
      'saíste',
      'saiu',
      'saímos',
      'saíram',
    ]);
    expect(
      conjugate('produzir')!.form(VerbTense.present, VerbPerson.ele),
      'produz',
    );
  });

  test('irregulares e mudanças no radical', () {
    expect(_table('ir')[VerbTense.past], [
      'fui',
      'foste',
      'foi',
      'fomos',
      'foram',
    ]);
    expect(_table('ter')[VerbTense.present], [
      'tenho',
      'tens',
      'tem',
      'temos',
      'têm',
    ]);
    expect(_table('fazer')[VerbTense.past], [
      'fiz',
      'fizeste',
      'fez',
      'fizemos',
      'fizeram',
    ]);
    expect(
      conjugate('dormir')!.form(VerbTense.present, VerbPerson.eu),
      'durmo',
    );
    expect(
      conjugate('vestir')!.form(VerbTense.present, VerbPerson.eu),
      'visto',
    );
    expect(conjugate('seguir')!.form(VerbTense.present, VerbPerson.eu), 'sigo');
    expect(_table('subir')[VerbTense.present], [
      'subo',
      'sobes',
      'sobe',
      'subimos',
      'sobem',
    ]);
    expect(_table('fugir')[VerbTense.present], [
      'fujo',
      'foges',
      'foge',
      'fugimos',
      'fogem',
    ]);
    expect(conjugate('pedir')!.form(VerbTense.present, VerbPerson.eu), 'peço');
    expect(_table('pôr')[VerbTense.past]![2], 'pôs');
  });

  test('derivados só com prefixos conhecidos', () {
    expect(_table('manter')[VerbTense.present], [
      'mantenho',
      'manténs',
      'mantém',
      'mantemos',
      'mantêm',
    ]);
    expect(
      conjugate('desfazer')!.form(VerbTense.past, VerbPerson.eu),
      'desfiz',
    );
    expect(
      conjugate('compor')!.form(VerbTense.present, VerbPerson.ele),
      'compõe',
    );
    // "dever", "escrever" e "meter" são regulares
    expect(conjugate('dever')!.form(VerbTense.past, VerbPerson.eu), 'devi');
    expect(
      conjugate('escrever')!.form(VerbTense.present, VerbPerson.eu),
      'escrevo',
    );
    expect(
      conjugate('meter')!.form(VerbTense.present, VerbPerson.eles),
      'metem',
    );
  });

  test('complemento, maiúsculas e o que não é verbo', () {
    final banho = conjugate('tomar banho')!;
    expect(banho.form(VerbTense.past, VerbPerson.eu), 'tomei banho');
    expect(banho.form(VerbTense.future, VerbPerson.nos), 'vamos tomar banho');
    expect(conjugate('Comer')!.form(VerbTense.past, VerbPerson.eu), 'Comi');
    expect(conjugate('COMER')!.form(VerbTense.past, VerbPerson.eu), 'COMI');
    expect(canConjugate('água'), isFalse);
    expect(canConjugate('sim'), isFalse);
    expect(canConjugate(''), isFalse);
  });

  test('"você" usa as formas da terceira pessoa', () {
    final c = conjugate('comer')!;
    expect(c.form(VerbTense.present, VerbPerson.voce), 'come');
    expect(c.form(VerbTense.present, VerbPerson.tu), 'comes');
    expect(VerbPerson.forBoard(useTu: false)[1], VerbPerson.voce);
    expect(VerbPerson.forBoard(useTu: true)[1], VerbPerson.tu);
  });

  test('pronomes da barra de frase', () {
    expect(pronounOf('Eu'), VerbPerson.eu);
    expect(pronounOf('tu'), VerbPerson.tu);
    expect(pronounOf('você'), VerbPerson.voce);
    expect(pronounOf('ela'), VerbPerson.ele);
    expect(pronounOf('a gente'), VerbPerson.ele);
    expect(pronounOf('nós'), VerbPerson.nos);
    expect(pronounOf('vocês'), VerbPerson.eles);
    expect(pronounOf('elas'), VerbPerson.eles);
    expect(pronounOf('quero'), isNull);
  });

  test('radical tônico e derivados novos', () {
    expect(_table('agredir')[VerbTense.present], [
      'agrido',
      'agrides',
      'agride',
      'agredimos',
      'agridem',
    ]);
    expect(_table('polir')[VerbTense.present], [
      'pulo',
      'pules',
      'pule',
      'polimos',
      'pulem',
    ]);
    expect(
      conjugate('inserir')!.form(VerbTense.present, VerbPerson.eu),
      'insiro',
    );
    expect(
      conjugate('reler')!.form(VerbTense.present, VerbPerson.eu),
      'releio',
    );
    expect(
      conjugate('reconstruir')!.form(VerbTense.present, VerbPerson.ele),
      'reconstrói',
    );
    expect(conjugate('opor')!.form(VerbTense.past, VerbPerson.ele), 'opôs');
  });

  test('verbos conhecidos: aviso para o que não está na lista', () {
    expect(isKnownVerb('comer'), isTrue);
    expect(isKnownVerb('Tomar banho'), isTrue);
    expect(isKnownVerb('desfazer'), isTrue, reason: 'derivado');
    expect(isKnownVerb('pôr'), isTrue, reason: 'irregular');
    expect(isKnownVerb('comar'), isFalse);
    expect(isKnownVerb('mar'), isFalse);
    expect(isKnownVerb('água'), isFalse);
  });

  test('todo verbo da lista é conjugável', () {
    expect(knownVerbs.length, greaterThanOrEqualTo(1000));
    expect([
      for (final v in knownVerbs)
        if (!canConjugate(v)) v,
    ], isEmpty);
  });
}
