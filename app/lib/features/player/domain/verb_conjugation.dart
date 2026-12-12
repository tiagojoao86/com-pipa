/// Conjugação de verbos para o popup do botão, sem internet.
///
/// Regras dos verbos regulares (com as mudanças de grafia, como "fiquei" e
/// "conheço") e tabela dos irregulares mais usados. O futuro é o falado no
/// Brasil: "vou comer". Verbos com complemento conjugam só o verbo:
/// "tomar banho" → "tomei banho".
library;

import 'known_verbs.dart';

enum VerbTense {
  past('passado'),
  present('presente'),
  future('futuro');

  const VerbTense(this.label);
  final String label;
}

/// Pessoas do popup. "Você" usa as formas da terceira pessoa ("você come").
enum VerbPerson {
  eu('eu', 0),
  tu('tu', 1),
  voce('você', 2),
  ele('ele', 2),
  nos('nós', 3),
  eles('eles', 4);

  const VerbPerson(this.label, this._slot);
  final String label;
  final int _slot;

  /// As 5 pessoas do popup: a segunda é "tu" ou "você", conforme a prancha.
  static List<VerbPerson> forBoard({required bool useTu}) => [
    eu,
    useTu ? tu : voce,
    ele,
    nos,
    eles,
  ];
}

/// Pronome da palavra anterior na barra de frase, para mostrar só as formas
/// compatíveis. Nulo se a palavra não for pronome.
VerbPerson? pronounOf(String word) {
  final w = word.trim().toLowerCase().replaceAll(RegExp(r'[.,!?;:]'), '');
  return switch (w) {
    'eu' => VerbPerson.eu,
    'tu' => VerbPerson.tu,
    'você' || 'voce' => VerbPerson.voce,
    'ele' || 'ela' || 'a gente' => VerbPerson.ele,
    'nós' || 'nos' => VerbPerson.nos,
    'vocês' || 'voces' || 'eles' || 'elas' => VerbPerson.eles,
    _ => null,
  };
}

class Conjugation {
  final String infinitive;
  final String _complement;
  final _Forms _forms;
  final String Function(String) _case;

  Conjugation._(this.infinitive, this._complement, this._forms, this._case);

  String form(VerbTense tense, VerbPerson person) {
    final verb = switch (tense) {
      VerbTense.past => _forms.past[person._slot],
      VerbTense.present => _forms.present[person._slot],
      VerbTense.future => '${_irForms.present[person._slot]} $infinitive',
    };
    return _with(verb);
  }

  /// O próprio verbo, como está no botão ("Tomar banho").
  String get infinitiveForm => _with(infinitive);
  String get gerund => _with(_forms.gerund);
  String get participle => _with(_forms.participle);

  String _with(String verb) =>
      _case(_complement.isEmpty ? verb : '$verb $_complement');
}

/// Conjuga o texto do botão (o verbo é a primeira palavra). Nulo se a
/// primeira palavra não parecer um verbo no infinitivo.
Conjugation? conjugate(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  final space = trimmed.indexOf(RegExp(r'\s'));
  final word = space < 0 ? trimmed : trimmed.substring(0, space);
  final complement = space < 0 ? '' : trimmed.substring(space).trim();
  final infinitive = word.toLowerCase();
  if (!RegExp(r'^[a-zà-úç]+$').hasMatch(infinitive)) return null;
  final forms = _formsOf(infinitive);
  if (forms == null) return null;
  return Conjugation._(infinitive, complement, forms, _caseOf(word));
}

bool canConjugate(String text) => conjugate(text) != null;

/// O verbo do texto (a primeira palavra) está na lista de verbos conhecidos?
/// Serve só para avisar: o conjugador conjuga qualquer palavra com cara de
/// verbo, inclusive as que não são ("mar" → "mo").
bool isKnownVerb(String text) {
  final c = conjugate(text);
  if (c == null) return false;
  final v = c.infinitive;
  return knownVerbs.contains(v) ||
      _irregular.containsKey(v) ||
      _compound(v) != null ||
      _special.any((group) => group.contains(v));
}

const _special = [_eToI, _oToU, _uToO, _stressedEToI, _stressedOToU, _eiaVerbs];

/// Mantém "Comer" → "Comi" e "COMER" → "COMI".
String Function(String) _caseOf(String word) {
  if (word.length > 1 && word == word.toUpperCase()) {
    return (s) => s.toUpperCase();
  }
  if (word[0] != word[0].toLowerCase()) {
    return (s) => s[0].toUpperCase() + s.substring(1);
  }
  return (s) => s;
}

/// Presente e passado nas 5 posições: eu, tu, ele/você, nós, eles/vocês.
class _Forms {
  final List<String> present;
  final List<String> past;
  final String gerund;
  final String participle;

  const _Forms(this.present, this.past, this.gerund, this.participle);

  _Forms prefixed(String prefix) => _Forms(
    [for (final f in present) '$prefix$f'],
    [for (final f in past) '$prefix$f'],
    '$prefix$gerund',
    '$prefix$participle',
  );
}

_Forms? _formsOf(String inf) {
  final irregular = _irregular[inf] ?? _compound(inf);
  if (irregular != null) return irregular;
  if (inf.length < 3) return null;
  final stem = inf.substring(0, inf.length - 2);
  final forms = switch (inf.substring(inf.length - 2)) {
    'ar' => _ar(inf, stem),
    'er' => _er(stem),
    'ir' => _ir(inf, stem),
    _ => null,
  };
  if (forms == null) return null;
  final participle = _participles[inf];
  final eu = _presentEu[inf];
  if (participle == null && eu == null) return forms;
  return _Forms(
    [eu ?? forms.present[0], ...forms.present.skip(1)],
    forms.past,
    forms.gerund,
    participle ?? forms.participle,
  );
}

// ── Regulares ─────────────────────────────────────────────────────────────

_Forms _ar(String inf, String stem) {
  final List<String> present;
  if (_eiaVerbs.contains(inf)) {
    // odiar → odeio, odeias, odeia, odiamos, odeiam
    final base = stem.substring(0, stem.length - 1);
    present = [
      '${base}eio',
      '${base}eias',
      '${base}eia',
      '${stem}amos',
      '${base}eiam',
    ];
  } else if (stem.endsWith('e')) {
    // passear → passeio, passeias, passeia, passeamos, passeiam
    present = [
      '${stem}io',
      '${stem}ias',
      '${stem}ia',
      '${stem}amos',
      '${stem}iam',
    ];
  } else {
    present = ['${stem}o', '${stem}as', '${stem}a', '${stem}amos', '${stem}am'];
  }
  // ficar → fiquei, chegar → cheguei, abraçar → abracei
  final euPast = stem.endsWith('c')
      ? '${stem.substring(0, stem.length - 1)}quei'
      : stem.endsWith('g')
      ? '${stem}uei'
      : stem.endsWith('ç')
      ? '${stem.substring(0, stem.length - 1)}cei'
      : '${stem}ei';
  return _Forms(
    present,
    [euPast, '${stem}aste', '${stem}ou', '${stem}amos', '${stem}aram'],
    '${stem}ando',
    '${stem}ado',
  );
}

_Forms _er(String stem) {
  if (stem.endsWith('o')) {
    // roer → roo, róis, rói, roemos, roem
    final base = stem.substring(0, stem.length - 1);
    return _Forms(
      ['${stem}o', '$baseóis', '$baseói', '${stem}emos', '${stem}em'],
      ['${base}oí', '${stem}este', '${stem}eu', '${stem}emos', '${stem}eram'],
      '${stem}endo',
      '${base}oído',
    );
  }
  return _Forms(
    [_euEr(stem), '${stem}es', '${stem}e', '${stem}emos', '${stem}em'],
    ['${stem}i', '${stem}este', '${stem}eu', '${stem}emos', '${stem}eram'],
    '${stem}endo',
    '${stem}ido',
  );
}

/// conhecer → conheço, proteger → protejo, erguer → ergo
String _euEr(String stem) {
  final base = stem.substring(0, stem.length - 1);
  if (stem.endsWith('c')) return '$baseço';
  if (stem.endsWith('g')) return '${base}jo';
  if (stem.endsWith('gu')) return '${base}o';
  return '${stem}o';
}

_Forms _ir(String inf, String stem) {
  final hiatus =
      stem.endsWith('a') ||
      (stem.endsWith('u') && !stem.endsWith('gu') && !stem.endsWith('qu'));
  if (hiatus) {
    // sair → saio, sais, sai, saímos, saem; incluir → incluo, incluis…
    return _Forms(
      [
        stem.endsWith('a') ? '${stem}io' : '${stem}o',
        '${stem}is',
        '${stem}i',
        '$stemímos',
        '${stem}em',
      ],
      ['$stemí', '$stemíste', '${stem}iu', '$stemímos', '$stemíram'],
      '${stem}indo',
      '$stemído',
    );
  }
  // subir → sobes, sobe, sobem; agredir → agrides; polir → pules
  final open = _uToO.contains(inf)
      ? _replaceLast(stem, 'u', 'o')
      : _stressedEToI.contains(inf)
      ? _replaceLast(stem, 'e', 'i')
      : _stressedOToU.contains(inf)
      ? _replaceLast(stem, 'o', 'u')
      : stem;
  return _Forms(
    [
      _euIr(inf, stem),
      '${open}es',
      // produzir → produz
      stem.endsWith('uz') ? open : '${open}e',
      '${stem}imos',
      '${open}em',
    ],
    ['${stem}i', '${stem}iste', '${stem}iu', '${stem}imos', '${stem}iram'],
    '${stem}indo',
    '${stem}ido',
  );
}

/// sentir → sinto, dormir → durmo, seguir → sigo, dirigir → dirijo
String _euIr(String inf, String stem) {
  var s = stem;
  if (_eToI.contains(inf) || _stressedEToI.contains(inf)) {
    s = _replaceLast(s, 'e', 'i');
  }
  if (_oToU.contains(inf) || _stressedOToU.contains(inf)) {
    s = _replaceLast(s, 'o', 'u');
  }
  final base = s.substring(0, s.length - 1);
  if (s.endsWith('gu')) return '${base}o';
  if (s.endsWith('g')) return '${base}jo';
  return '${s}o';
}

String _replaceLast(String s, String from, String to) {
  final i = s.lastIndexOf(from);
  return i < 0 ? s : s.replaceRange(i, i + 1, to);
}

const _eiaVerbs = {
  'odiar',
  'ansiar',
  'remediar',
  'incendiar',
  'mediar',
  'intermediar',
};

const _eToI = {
  'sentir',
  'consentir',
  'pressentir',
  'ressentir',
  'mentir',
  'desmentir',
  'vestir',
  'revestir',
  'investir',
  'despir',
  'servir',
  'seguir',
  'conseguir',
  'perseguir',
  'prosseguir',
  'preferir',
  'referir',
  'conferir',
  'transferir',
  'inferir',
  'interferir',
  'ferir',
  'repetir',
  'competir',
  'refletir',
  'sugerir',
  'digerir',
  'divertir',
  'advertir',
  'convergir',
  'aderir',
  'gerir',
  'inserir',
  'ingerir',
};

/// e → i em todas as formas com o radical tônico: agrido, agrides, agride,
/// agredimos, agridem.
const _stressedEToI = {
  'agredir',
  'progredir',
  'transgredir',
  'prevenir',
  'denegrir',
};

/// o → u em todas as formas com o radical tônico: pulo, pules, pule, polimos,
/// pulem.
const _stressedOToU = {'polir'};

const _oToU = {
  'dormir',
  'cobrir',
  'descobrir',
  'encobrir',
  'tossir',
  'engolir',
};

const _uToO = {
  'subir',
  'fugir',
  'sacudir',
  'cuspir',
  'consumir',
  'sumir',
  'acudir',
  'entupir',
  'desentupir',
  'bulir',
  'escapulir',
};

/// Só a forma "eu" do presente é irregular.
const _presentEu = {
  'pedir': 'peço',
  'despedir': 'despeço',
  'impedir': 'impeço',
  'medir': 'meço',
  'ouvir': 'ouço',
  'perder': 'perco',
  'valer': 'valho',
};

/// Particípios só irregulares. Os verbos com dois particípios ("aceito" e
/// "aceitado") usam o regular: o irregular costuma coincidir com o presente
/// ("eu aceito"), que já está no popup (decisão de 2026-12-12).
const _participles = {
  'abrir': 'aberto',
  'cobrir': 'coberto',
  'descobrir': 'descoberto',
  'encobrir': 'encoberto',
  'escrever': 'escrito',
  'ganhar': 'ganho',
  'gastar': 'gasto',
  'pagar': 'pago',
};

// ── Irregulares ───────────────────────────────────────────────────────────

const _irForms = _Forms(
  ['vou', 'vais', 'vai', 'vamos', 'vão'],
  ['fui', 'foste', 'foi', 'fomos', 'foram'],
  'indo',
  'ido',
);

const _por = _Forms(
  ['ponho', 'pões', 'põe', 'pomos', 'põem'],
  ['pus', 'puseste', 'pôs', 'pusemos', 'puseram'],
  'pondo',
  'posto',
);

const _irregular = <String, _Forms>{
  'ir': _irForms,
  'pôr': _por,
  'por': _por,
  'ser': _Forms(
    ['sou', 'és', 'é', 'somos', 'são'],
    ['fui', 'foste', 'foi', 'fomos', 'foram'],
    'sendo',
    'sido',
  ),
  'estar': _Forms(
    ['estou', 'estás', 'está', 'estamos', 'estão'],
    ['estive', 'estiveste', 'esteve', 'estivemos', 'estiveram'],
    'estando',
    'estado',
  ),
  'ter': _Forms(
    ['tenho', 'tens', 'tem', 'temos', 'têm'],
    ['tive', 'tiveste', 'teve', 'tivemos', 'tiveram'],
    'tendo',
    'tido',
  ),
  'fazer': _Forms(
    ['faço', 'fazes', 'faz', 'fazemos', 'fazem'],
    ['fiz', 'fizeste', 'fez', 'fizemos', 'fizeram'],
    'fazendo',
    'feito',
  ),
  'dizer': _Forms(
    ['digo', 'dizes', 'diz', 'dizemos', 'dizem'],
    ['disse', 'disseste', 'disse', 'dissemos', 'disseram'],
    'dizendo',
    'dito',
  ),
  'vir': _Forms(
    ['venho', 'vens', 'vem', 'vimos', 'vêm'],
    ['vim', 'vieste', 'veio', 'viemos', 'vieram'],
    'vindo',
    'vindo',
  ),
  'ver': _Forms(
    ['vejo', 'vês', 'vê', 'vemos', 'veem'],
    ['vi', 'viste', 'viu', 'vimos', 'viram'],
    'vendo',
    'visto',
  ),
  'dar': _Forms(
    ['dou', 'dás', 'dá', 'damos', 'dão'],
    ['dei', 'deste', 'deu', 'demos', 'deram'],
    'dando',
    'dado',
  ),
  'poder': _Forms(
    ['posso', 'podes', 'pode', 'podemos', 'podem'],
    ['pude', 'pudeste', 'pôde', 'pudemos', 'puderam'],
    'podendo',
    'podido',
  ),
  'querer': _Forms(
    ['quero', 'queres', 'quer', 'queremos', 'querem'],
    ['quis', 'quiseste', 'quis', 'quisemos', 'quiseram'],
    'querendo',
    'querido',
  ),
  'saber': _Forms(
    ['sei', 'sabes', 'sabe', 'sabemos', 'sabem'],
    ['soube', 'soubeste', 'soube', 'soubemos', 'souberam'],
    'sabendo',
    'sabido',
  ),
  'trazer': _Forms(
    ['trago', 'trazes', 'traz', 'trazemos', 'trazem'],
    ['trouxe', 'trouxeste', 'trouxe', 'trouxemos', 'trouxeram'],
    'trazendo',
    'trazido',
  ),
  'caber': _Forms(
    ['caibo', 'cabes', 'cabe', 'cabemos', 'cabem'],
    ['coube', 'coubeste', 'coube', 'coubemos', 'couberam'],
    'cabendo',
    'cabido',
  ),
  'ler': _Forms(
    ['leio', 'lês', 'lê', 'lemos', 'leem'],
    ['li', 'leste', 'leu', 'lemos', 'leram'],
    'lendo',
    'lido',
  ),
  'crer': _Forms(
    ['creio', 'crês', 'crê', 'cremos', 'creem'],
    ['cri', 'creste', 'creu', 'cremos', 'creram'],
    'crendo',
    'crido',
  ),
  'rir': _Forms(
    ['rio', 'ris', 'ri', 'rimos', 'riem'],
    ['ri', 'riste', 'riu', 'rimos', 'riram'],
    'rindo',
    'rido',
  ),
  'sorrir': _Forms(
    ['sorrio', 'sorris', 'sorri', 'sorrimos', 'sorriem'],
    ['sorri', 'sorriste', 'sorriu', 'sorrimos', 'sorriram'],
    'sorrindo',
    'sorrido',
  ),
  'construir': _Forms(
    ['construo', 'constróis', 'constrói', 'construímos', 'constroem'],
    ['construí', 'construíste', 'construiu', 'construímos', 'construíram'],
    'construindo',
    'construído',
  ),
  'destruir': _Forms(
    ['destruo', 'destróis', 'destrói', 'destruímos', 'destroem'],
    ['destruí', 'destruíste', 'destruiu', 'destruímos', 'destruíram'],
    'destruindo',
    'destruído',
  ),
};

/// Derivados conjugam como o verbo base: desfazer, compor, manter, convir…
/// Só prefixos conhecidos ("dever" e "meter" não são derivados de "ver" e "ter").
_Forms? _compound(String inf) {
  for (final MapEntry(key: base, value: (prefixes, forms))
      in _compounds.entries) {
    if (inf.length > base.length &&
        inf.endsWith(base) &&
        prefixes.contains(inf.substring(0, inf.length - base.length))) {
      return forms.prefixed(inf.substring(0, inf.length - base.length));
    }
  }
  return null;
}

final _compounds = <String, (Set<String>, _Forms)>{
  'fazer': ({'des', 're', 'satis', 'contra'}, _irregular['fazer']!),
  'por': (
    {
      'com',
      'de',
      'dis',
      'ex',
      'im',
      'pro',
      're',
      'su',
      'sobre',
      'trans',
      'contra',
      'pre',
      'decom',
      'ante',
      'indis',
      'justa',
      'o',
      'recom',
    },
    _por,
  ),
  'ter': (
    {'man', 'ob', 'con', 'de', 're', 'entre', 'sus', 'a'},
    const _Forms(
      ['tenho', 'téns', 'tém', 'temos', 'têm'],
      ['tive', 'tiveste', 'teve', 'tivemos', 'tiveram'],
      'tendo',
      'tido',
    ),
  ),
  'vir': (
    {'con', 'inter', 'pro', 'sobre', 'ad'},
    const _Forms(
      ['venho', 'véns', 'vém', 'vimos', 'vêm'],
      ['vim', 'vieste', 'veio', 'viemos', 'vieram'],
      'vindo',
      'vindo',
    ),
  ),
  'ver': ({'pre', 're', 'ante'}, _irregular['ver']!),
  'dizer': ({'des', 'pre', 'contra', 'ben', 'mal'}, _irregular['dizer']!),
  'trazer': ({'re'}, _irregular['trazer']!),
  'construir': ({'re'}, _irregular['construir']!),
  'ler': ({'re'}, _irregular['ler']!),
};

/// Os verbos que o conjugador trata de forma especial, por grupo, para a
/// revisão do especialista (`tool/verbos_revisao.dart`).
Map<String, List<String>> specialVerbsForReview() => {
  'Irregulares': _irregular.keys.where((v) => v != 'por').toList(),
  'Derivados dos irregulares': [
    for (final MapEntry(key: base, value: (prefixes, _)) in _compounds.entries)
      for (final p in prefixes) '$p$base',
  ],
  'Presente com e → i ("sinto", "visto")': _eToI.toList(),
  'Presente com o → u ("durmo", "cubro")': _oToU.toList(),
  'Presente com u → o ("sobes", "foge")': _uToO.toList(),
  'Presente com e → i no radical tônico ("agrido", "agride")': _stressedEToI
      .toList(),
  'Presente com o → u no radical tônico ("pulo", "pule")': _stressedOToU
      .toList(),
  'Presente com "-eio" ("odeio")': _eiaVerbs.toList(),
  'Só o "eu" do presente é irregular': _presentEu.keys.toList(),
  'Particípio irregular': _participles.keys.toList(),
  'Particípio regular (verbos com dois particípios)': [
    'aceitar',
    'acender',
    'eleger',
    'entregar',
    'imprimir',
    'limpar',
    'morrer',
    'prender',
    'soltar',
  ],
};
