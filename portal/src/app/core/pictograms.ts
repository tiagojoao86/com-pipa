// GERADO por scripts/pictogramas_portal.py a partir de
// app/lib/core/database/seeders/pictogram_seeds.dart. Não edite à mão.

export interface Pictogram {
  /** Valor gravado em imageRef (o mesmo do app). */
  ref: string;
  label: string;
  category: string;
  synonyms: string[];
}

export const PICTOGRAMS: Pictogram[] = [
  {"ref": "assets/image-bank/correndo.png", "label": "Correr", "category": "acoes", "synonyms": ["corrida", "correr"]},
  {"ref": "assets/image-bank/comendo.png", "label": "Comer", "category": "acoes", "synonyms": ["alimentar", "refeição", "lanchar"]},
  {"ref": "assets/image-bank/dormindo.png", "label": "Dormir", "category": "acoes", "synonyms": ["descansar", "sono"]},
  {"ref": "assets/image-bank/pulando.png", "label": "Pular", "category": "acoes", "synonyms": ["saltar", "saltitar"]},
  {"ref": "assets/image-bank/bebendo.png", "label": "Beber", "category": "acoes", "synonyms": ["tomar", "água", "suco"]},
  {"ref": "assets/image-bank/sentado.png", "label": "Sentar", "category": "acoes", "synonyms": ["assentar", "cadeira"]},
  {"ref": "assets/image-bank/andando.png", "label": "Andar", "category": "acoes", "synonyms": ["caminhar", "passeio"]},
  {"ref": "assets/image-bank/brincando.png", "label": "Brincar", "category": "acoes", "synonyms": ["jogar", "brincadeira", "diversão"]},
  {"ref": "assets/image-bank/estudando.png", "label": "Estudar", "category": "acoes", "synonyms": ["aprender", "escola", "lição"]},
  {"ref": "assets/image-bank/ajudando.png", "label": "Ajudar", "category": "acoes", "synonyms": ["auxiliar", "socorro"]},
  {"ref": "assets/image-bank/abracando.png", "label": "Abraçar", "category": "acoes", "synonyms": ["abraço", "carinho"]},
  {"ref": "assets/image-bank/apontando.png", "label": "Apontar", "category": "acoes", "synonyms": ["indicar", "mostrar"]},
  {"ref": "assets/image-bank/acenando.png", "label": "Acenar", "category": "acoes", "synonyms": ["aceno", "olá", "tchau"]},
  {"ref": "assets/image-bank/pedindo.png", "label": "Pedir", "category": "acoes", "synonyms": ["solicitar", "querer"]},
  {"ref": "assets/image-bank/chorando.png", "label": "Chorar", "category": "acoes", "synonyms": ["choro", "lágrima", "tristeza"]},
  {"ref": "assets/image-bank/nariz.png", "label": "Nariz", "category": "corpo", "synonyms": ["olfato", "respirar"]},
  {"ref": "assets/image-bank/mao.png", "label": "Mão", "category": "corpo", "synonyms": ["mãos", "dedos", "membro"]},
  {"ref": "assets/image-bank/joelho.png", "label": "Joelho", "category": "corpo", "synonyms": ["perna", "articulação"]},
  {"ref": "assets/image-bank/costas.png", "label": "Costas", "category": "corpo", "synonyms": ["coluna", "dorso"]},
  {"ref": "assets/image-bank/boca.png", "label": "Boca", "category": "corpo", "synonyms": ["dente", "lábio", "fala"]},
  {"ref": "assets/image-bank/olho.png", "label": "Olho", "category": "corpo", "synonyms": ["olhos", "ver", "vista"]},
  {"ref": "assets/image-bank/orelha.png", "label": "Orelha", "category": "corpo", "synonyms": ["ouvido", "escutar", "ouvir"]},
  {"ref": "assets/image-bank/barriga.png", "label": "Barriga", "category": "corpo", "synonyms": ["estômago", "abdômen", "umbigo"]},
  {"ref": "assets/image-bank/agua.png", "label": "Água", "category": "substantivos", "synonyms": ["beber", "líquido", "sede"]},
  {"ref": "assets/image-bank/pao.png", "label": "Pão", "category": "substantivos", "synonyms": ["padaria", "lanche", "comida"]},
  {"ref": "assets/image-bank/pipoca.png", "label": "Pipoca", "category": "substantivos", "synonyms": ["cinema", "lanche"]},
  {"ref": "assets/image-bank/casa.png", "label": "Casa", "category": "substantivos", "synonyms": ["lar", "moradia", "home"]},
  {"ref": "assets/image-bank/escola.png", "label": "Escola", "category": "substantivos", "synonyms": ["colégio", "aprender", "estudar"]},
  {"ref": "assets/image-bank/carro.png", "label": "Carro", "category": "substantivos", "synonyms": ["automóvel", "veículo", "transporte"]},
  {"ref": "assets/image-bank/bola.png", "label": "Bola", "category": "substantivos", "synonyms": ["futebol", "brinquedo", "jogar"]},
  {"ref": "assets/image-bank/livro.png", "label": "Livro", "category": "substantivos", "synonyms": ["leitura", "ler", "história"]},
  {"ref": "assets/image-bank/cama.png", "label": "Cama", "category": "substantivos", "synonyms": ["dormir", "descanso", "quarto"]},
  {"ref": "assets/image-bank/sapato.png", "label": "Sapato", "category": "substantivos", "synonyms": ["tênis", "calçado", "pé"]},
  {"ref": "assets/image-bank/telefone.png", "label": "Telefone", "category": "substantivos", "synonyms": ["celular", "smartphone", "ligar"]},
  {"ref": "assets/image-bank/comida.png", "label": "Comida", "category": "substantivos", "synonyms": ["refeição", "prato", "alimento", "jantar", "almoço"]},
  {"ref": "assets/image-bank/sim.png", "label": "Sim", "category": "adverbios", "synonyms": ["afirmar", "concordar", "ok"]},
  {"ref": "assets/image-bank/nao.png", "label": "Não", "category": "adverbios", "synonyms": ["negar", "recusar"]},
  {"ref": "assets/image-bank/talvez.png", "label": "Talvez", "category": "adverbios", "synonyms": ["dúvida", "incerto", "pode ser"]},
  {"ref": "assets/image-bank/depois.png", "label": "Depois", "category": "adverbios", "synonyms": ["mais tarde", "esperar", "aguardar"]},
  {"ref": "assets/image-bank/agora.png", "label": "Agora", "category": "adverbios", "synonyms": ["já", "imediato", "logo"]},
  {"ref": "assets/image-bank/mais.png", "label": "Mais", "category": "adverbios", "synonyms": ["adicionar", "quantidade", "extra"]},
  {"ref": "assets/image-bank/menos.png", "label": "Menos", "category": "adverbios", "synonyms": ["reduzir", "tirar", "diminuir"]},
  {"ref": "assets/image-bank/muito.png", "label": "Muito", "category": "adverbios", "synonyms": ["bastante", "demais", "cheio"]},
  {"ref": "assets/image-bank/bom.png", "label": "Bom", "category": "adjetivos", "synonyms": ["ótimo", "legal", "gostar"]},
  {"ref": "assets/image-bank/ruim.png", "label": "Ruim", "category": "adjetivos", "synonyms": ["mau", "mal", "não gostei"]},
  {"ref": "assets/image-bank/gostoso.png", "label": "Gostoso", "category": "adjetivos", "synonyms": ["delicioso", "saboroso", "bom"]},
  {"ref": "assets/image-bank/quente.png", "label": "Quente", "category": "adjetivos", "synonyms": ["calor", "temperatura", "fogo"]},
  {"ref": "assets/image-bank/frio.png", "label": "Frio", "category": "adjetivos", "synonyms": ["gelado", "temperatura", "neve"]},
  {"ref": "assets/image-bank/grande.png", "label": "Grande", "category": "adjetivos", "synonyms": ["enorme", "tamanho", "maior"]},
  {"ref": "assets/image-bank/pequeno.png", "label": "Pequeno", "category": "adjetivos", "synonyms": ["minúsculo", "menor", "mini"]},
];
