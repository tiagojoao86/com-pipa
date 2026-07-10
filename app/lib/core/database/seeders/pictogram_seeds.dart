/// Seeds iniciais do banco de pictogramas.
/// ~50 imagens do conjunto de testes comparativo.
/// Formato: (slug, label, category, assetPath, synonyms|pipe-separated|nullable)
const List<(String, String, String, String, String?)> kPictogramSeeds = [
  // ── Ações ──────────────────────────────────────────────────────────────────
  ('correndo',   'Correr',    'acoes',       'assets/image-bank/correndo.png',   'corrida|correr'),
  ('comendo',    'Comer',     'acoes',       'assets/image-bank/comendo.png',    'alimentar|refeição|lanchar'),
  ('dormindo',   'Dormir',    'acoes',       'assets/image-bank/dormindo.png',   'descansar|sono'),
  ('pulando',    'Pular',     'acoes',       'assets/image-bank/pulando.png',    'saltar|saltitar'),
  ('bebendo',    'Beber',     'acoes',       'assets/image-bank/bebendo.png',    'tomar|água|suco'),
  ('sentado',    'Sentar',    'acoes',       'assets/image-bank/sentado.png',    'assentar|cadeira'),
  ('andando',    'Andar',     'acoes',       'assets/image-bank/andando.png',    'caminhar|passeio'),
  ('brincando',  'Brincar',   'acoes',       'assets/image-bank/brincando.png',  'jogar|brincadeira|diversão'),
  ('estudando',  'Estudar',   'acoes',       'assets/image-bank/estudando.png',  'aprender|escola|lição'),
  ('ajudando',   'Ajudar',    'acoes',       'assets/image-bank/ajudando.png',   'auxiliar|socorro'),
  ('abracando',  'Abraçar',   'acoes',       'assets/image-bank/abracando.png',  'abraço|carinho'),
  ('apontando',  'Apontar',   'acoes',       'assets/image-bank/apontando.png',  'indicar|mostrar'),
  ('acenando',   'Acenar',    'acoes',       'assets/image-bank/acenando.png',   'aceno|olá|tchau'),
  ('pedindo',    'Pedir',     'acoes',       'assets/image-bank/pedindo.png',    'solicitar|querer'),
  ('chorando',   'Chorar',    'acoes',       'assets/image-bank/chorando.png',   'choro|lágrima|tristeza'),

  // ── Partes do corpo ────────────────────────────────────────────────────────
  ('nariz',      'Nariz',     'corpo',       'assets/image-bank/nariz.png',      'olfato|respirar'),
  ('mao',        'Mão',       'corpo',       'assets/image-bank/mao.png',        'mãos|dedos|membro'),
  ('joelho',     'Joelho',    'corpo',       'assets/image-bank/joelho.png',     'perna|articulação'),
  ('costas',     'Costas',    'corpo',       'assets/image-bank/costas.png',     'coluna|dorso'),
  ('boca',       'Boca',      'corpo',       'assets/image-bank/boca.png',       'dente|lábio|fala'),
  ('olho',       'Olho',      'corpo',       'assets/image-bank/olho.png',       'olhos|ver|vista'),
  ('orelha',     'Orelha',    'corpo',       'assets/image-bank/orelha.png',     'ouvido|escutar|ouvir'),
  ('barriga',    'Barriga',   'corpo',       'assets/image-bank/barriga.png',    'estômago|abdômen|umbigo'),

  // ── Substantivos ───────────────────────────────────────────────────────────
  ('agua',       'Água',      'substantivos','assets/image-bank/agua.png',       'beber|líquido|sede'),
  ('pao',        'Pão',       'substantivos','assets/image-bank/pao.png',        'padaria|lanche|comida'),
  ('pipoca',     'Pipoca',    'substantivos','assets/image-bank/pipoca.png',     'cinema|lanche'),
  ('casa',       'Casa',      'substantivos','assets/image-bank/casa.png',       'lar|moradia|home'),
  ('escola',     'Escola',    'substantivos','assets/image-bank/escola.png',     'colégio|aprender|estudar'),
  ('carro',      'Carro',     'substantivos','assets/image-bank/carro.png',      'automóvel|veículo|transporte'),
  ('bola',       'Bola',      'substantivos','assets/image-bank/bola.png',       'futebol|brinquedo|jogar'),
  ('livro',      'Livro',     'substantivos','assets/image-bank/livro.png',      'leitura|ler|história'),
  ('cama',       'Cama',      'substantivos','assets/image-bank/cama.png',       'dormir|descanso|quarto'),
  ('sapato',     'Sapato',    'substantivos','assets/image-bank/sapato.png',     'tênis|calçado|pé'),
  ('telefone',   'Telefone',  'substantivos','assets/image-bank/telefone.png',   'celular|smartphone|ligar'),
  ('comida',     'Comida',    'substantivos','assets/image-bank/comida.png',     'refeição|prato|alimento|jantar|almoço'),

  // ── Advérbios / palavras funcionais ────────────────────────────────────────
  ('sim',        'Sim',       'adverbios',   'assets/image-bank/sim.png',        'afirmar|concordar|ok'),
  ('nao',        'Não',       'adverbios',   'assets/image-bank/nao.png',        'negar|recusar'),
  ('talvez',     'Talvez',    'adverbios',   'assets/image-bank/talvez.png',     'dúvida|incerto|pode ser'),
  ('depois',     'Depois',    'adverbios',   'assets/image-bank/depois.png',     'mais tarde|esperar|aguardar'),
  ('agora',      'Agora',     'adverbios',   'assets/image-bank/agora.png',      'já|imediato|logo'),
  ('mais',       'Mais',      'adverbios',   'assets/image-bank/mais.png',       'adicionar|quantidade|extra'),
  ('menos',      'Menos',     'adverbios',   'assets/image-bank/menos.png',      'reduzir|tirar|diminuir'),
  ('muito',      'Muito',     'adverbios',   'assets/image-bank/muito.png',      'bastante|demais|cheio'),

  // ── Adjetivos ──────────────────────────────────────────────────────────────
  ('bom',        'Bom',       'adjetivos',   'assets/image-bank/bom.png',        'ótimo|legal|gostar'),
  ('ruim',       'Ruim',      'adjetivos',   'assets/image-bank/ruim.png',       'mau|mal|não gostei'),
  ('gostoso',    'Gostoso',   'adjetivos',   'assets/image-bank/gostoso.png',    'delicioso|saboroso|bom'),
  ('quente',     'Quente',    'adjetivos',   'assets/image-bank/quente.png',     'calor|temperatura|fogo'),
  ('frio',       'Frio',      'adjetivos',   'assets/image-bank/frio.png',       'gelado|temperatura|neve'),
  ('grande',     'Grande',    'adjetivos',   'assets/image-bank/grande.png',     'enorme|tamanho|maior'),
  ('pequeno',    'Pequeno',   'adjetivos',   'assets/image-bank/pequeno.png',    'minúsculo|menor|mini'),
];
