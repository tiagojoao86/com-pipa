#!/usr/bin/env python3
"""
Prompts do banco de pictogramas — mesmo formato do test_nanobana.py, para as
634 palavras de docs/lista_palavras_v1.csv.

Cada palavra tem uma descrição em inglês; o prompt final é
    "<descrição>. [<variante>.] <STYLE[tipo_imagem]>"
e todas usam o mesmo SYSTEM_PROMPT. O tipo_imagem (personagem / objeto /
simbolo / lugar) e o nível vêm do CSV.

Palavras com pessoa (tipo_imagem = personagem) usam o personagem desenvolvido
como base e geram uma imagem por variante:
    menino branco, menino negro, menino asiático,
    menina branca, menina negra, menina asiática
Exceções (pessoas com gênero fixo, adultos etc.) ficam em PESSOAS.
Objetos, lugares e símbolos geram uma imagem só.

Uso:
    python3 scripts/prompts_banco.py               # valida e exporta JSON + CSV
    python3 scripts/prompts_banco.py --nivel 1     # só o nível 1
    python3 scripts/prompts_banco.py --show cachorro

Saída: docs/prompts_banco_v1.json, docs/prompts_banco_v1.csv e
       docs/chatgpt/lote_XX.md (100 palavras por arquivo, para colar no ChatGPT)
"""

import argparse
import csv
import json
import re
import sys
import unicodedata
from pathlib import Path

LISTA = Path("docs/lista_palavras_v1.csv")
OUT_JSON = Path("docs/prompts_banco_v1.json")
OUT_CSV = Path("docs/prompts_banco_v1.csv")
OUT_CHATGPT = Path("docs/chatgpt")
PALAVRAS_POR_LOTE = 100

# Mesmas 3 referências do test_nanobana.py — anexadas manualmente no ChatGPT
REF_DIR = Path("personagem/menino")
REF_FILES = ["frente.png", "perfil_dir.png", "mostra_boca.png"]

# ── System prompt (contexto AAC para o modelo) ────────────────────────────────

SYSTEM_PROMPT = (
    "You are generating AAC (Augmentative and Alternative Communication) pictograms "
    "for a tablet app used by children and adults with communication difficulties. "
    "Generate simple, clear, flat 2D educational pictograms. "
    "Strictly maintain the character design, proportions and art style shown in the "
    "reference images; skin tone, hair and clothes may change only when the prompt "
    "describes them. White background only."
)

# ── Sufixos de estilo por tipo de imagem ──────────────────────────────────────

_BASE = (
    "White background. Bold black outlines. Solid flat colors. "
    "No shadows. No gradients. Centered composition. AAC pictogram."
)

STYLE = {
    "personagem": (
        "Keep the exact same character design, proportions and flat 2D art style as the "
        "reference images; change only skin tone, hair and clothes as described. "
        "Family members shown share the character's skin tone. "
        f"Any other people are drawn in the same art style. No text. {_BASE}"
    ),
    "objeto": (
        "Single isolated subject, no character, no people. Same flat 2D art style as the "
        f"reference images. No text. {_BASE}"
    ),
    "lugar": (
        "Simple, uncluttered scene with few elements, no people. Same flat 2D art style as "
        f"the reference images. No text. {_BASE}"
    ),
    "simbolo": (
        "Simple, minimal symbol, no character, no people. Same flat 2D art style as the "
        f"reference images. No text or letters unless explicitly requested. {_BASE}"
    ),
}

# ── safety_tolerance ──────────────────────────────────────────────────────────
#   "4" = padrão (tudo que não está listado abaixo)
#   "5" = moderadamente sensível
#   "6" = máximo (dor, medo, tristeza, banheiro)

SAFETY = {
    **dict.fromkeys([
        "bravo", "nervoso", "envergonhado", "preocupado", "frustrado", "com ciúmes",
        "sangue", "febre", "tosse", "nariz escorrendo", "enjoado", "doente", "coceira",
        "tontura", "alergia", "injeção", "tomar banho", "bumbum", "absorvente",
        "cueca", "calcinha", "me deixa sozinho", "gritar", "bater", "quebrar", "cair",
    ], "5"),
    **dict.fromkeys([
        "triste", "com medo", "chorar", "sozinho", "dor", "dor de cabeça",
        "dor de barriga", "dor de dente", "dor de garganta", "machucado", "vomitar",
        "fazer xixi", "fazer cocô",
    ], "6"),
}

# ── Variantes de pessoa ───────────────────────────────────────────────────────

ETNIAS = {
    # etnia: (adjetivo em inglês, pele, slug masculino, slug feminino)
    "branco":   ("white",      "light skin",                                  "branco",   "branca"),
    "negro":    ("Black",      "dark brown skin",                             "negro",    "negra"),
    "asiatico": ("East Asian", "light tan skin and East Asian facial features", "asiatico", "asiatica"),
}

# Cabelo e roupa do personagem principal (cores do docs/PERSONAGEM_SPEC.md)
CABELO = {
    ("m", "branco"):   "short brown hair",
    ("m", "negro"):    "short curly black hair",
    ("m", "asiatico"): "short straight black hair",
    ("f", "branco"):   "long brown hair in a ponytail",
    ("f", "negro"):    "curly black hair in two puffs",
    ("f", "asiatico"): "long straight black hair in a ponytail",
}
ROUPA = {
    "m": "blue t-shirt and dark blue pants",
    "f": "coral red dress",
}

# Regras para palavras de pessoa que fogem do padrão (personagem × 6 variantes).
#   modo "personagem": o próprio personagem (menino/menina × etnias)
#   modo "pessoa":     outra pessoa, desenhada no estilo do personagem
#   modo "grupo":      várias pessoas — varia só a etnia
#   modo "unica":      sem variantes
# generos: ("m", "f") varia gênero; ("m",) ou ("f",) fixa; () não se aplica.
PESSOAS = {
    "menino":     ("personagem", ("m",)),
    "menina":     ("personagem", ("f",)),
    "mamãe":      ("pessoa", ("f",)),
    "vovó":       ("pessoa", ("f",)),
    "tia":        ("pessoa", ("f",)),
    "mulher":     ("pessoa", ("f",)),
    "professora": ("pessoa", ("f",)),
    "irmã":       ("pessoa", ("f",)),
    "papai":      ("pessoa", ("m",)),
    "vovô":       ("pessoa", ("m",)),
    "tio":        ("pessoa", ("m",)),
    "homem":      ("pessoa", ("m",)),
    "irmão":      ("pessoa", ("m",)),
    "bebê":       ("pessoa", ("m", "f")),
    "primo":      ("pessoa", ("m", "f")),
    "médico":     ("pessoa", ("m", "f")),
    "terapeuta":  ("pessoa", ("m", "f")),
    "dentista":   ("pessoa", ("m", "f")),
    "motorista":  ("pessoa", ("m", "f")),
    "policial":   ("pessoa", ("m", "f")),
    "bombeiro":   ("pessoa", ("m", "f")),
    "cuidador":   ("pessoa", ("m", "f")),
    "criança":    ("grupo", ()),
    "todo mundo": ("unica", ()),
}

ADULTOS = {"mamãe", "vovó", "tia", "mulher", "professora", "papai", "vovô", "tio",
           "homem", "médico", "terapeuta", "dentista", "motorista", "policial",
           "bombeiro", "cuidador"}


def _artigo(palavra: str) -> str:
    return "an" if palavra[0].lower() in "aeiou" else "a"


def variantes(palavra: str, tipo: str) -> list[tuple[str | None, str | None]]:
    """Retorna [(chave_variante, texto_variante)]; [(None, None)] = imagem única."""
    if tipo != "personagem":
        return [(None, None)]
    modo, generos = PESSOAS.get(palavra, ("personagem", ("m", "f")))
    if modo == "unica":
        return [(None, None)]

    out = []
    for g in generos or (None,):
        for e, (adj, pele, slug_m, slug_f) in ETNIAS.items():
            etnia = slug_f if g == "f" else slug_m
            if modo == "personagem":
                nome = "boy" if g == "m" else "girl"
                chave = f"{'menino' if g == 'm' else 'menina'}_{etnia}"
                texto = (f"The character is {_artigo(adj)} {adj} {nome} with {pele}, "
                         f"{CABELO[(g, e)]}, wearing a {ROUPA[g]}")
            elif modo == "pessoa":
                adulto = palavra in ADULTOS
                nome = ("man" if g == "m" else "woman") if adulto else ("boy" if g == "m" else "girl")
                prefixo = ("homem" if g == "m" else "mulher") if adulto else ("menino" if g == "m" else "menina")
                chave = f"{prefixo}_{etnia}"
                texto = f"The person shown is {_artigo(adj)} {adj} {nome} with {pele}"
            else:  # grupo
                chave = slug_m
                texto = f"Everyone shown is {adj}, with {pele}"
            out.append((chave, texto))
    return out


# ── Descrições (inglês — os modelos performam melhor em inglês) ───────────────

PROMPTS = {
    # ── Essenciais (vocabulário núcleo) ──────────────────────────────────────
    "eu": "The character pointing to their own chest with one index finger",
    "você": "The character pointing forward directly at the viewer with one index finger",
    "ele": "A boy standing, the character points at him with one index finger",
    "ela": "A girl standing, the character points at her with one index finger",
    "nós": "The character with an arm around a friend's shoulders, both pointing at themselves",
    "eles": "The character pointing at a group of two other children standing together",
    "meu": "The character hugging a red ball tightly against their own chest, possessive gesture",
    "seu": "The character holding out a red ball with both hands, offering it toward the viewer",
    "sim": "A large bold green checkmark tick symbol",
    "não": "A large bold red X symbol",
    "quero": "The character reaching both arms forward eagerly toward a red ball, wanting expression",
    "não quero": "The character pushing a plate away with one hand, head turned aside, frowning",
    "gosto": "The character smiling happily and giving a thumbs up with one hand",
    "não gosto": "The character with a displeased face giving a thumbs down with one hand",
    "mais": "A large bold green plus sign",
    "acabou": "The character showing both open empty palms, an empty plate on the table in front",
    "de novo": "A bold blue circular arrow forming a closed loop, repeat symbol",
    "ajuda": "The character raising one hand high, calling for help with a worried look",
    "pronto": "A short checklist with every box ticked with a green checkmark",
    "isso": "The character pointing down at a red ball on the floor right in front of them",
    "aquilo": "The character pointing far away at a small red ball in the distance",
    "aqui": "A bold downward arrow pointing at a red dot on the ground",
    "lá": "A bold arrow pointing toward a small red dot far away on a horizon line",
    "outro": "Two red balls side by side, a bold arrow pointing at the second one",
    "igual": "Two identical blue squares side by side with a bold equals sign between them",
    "diferente": "A blue square and a red circle side by side with a bold not-equal sign between them",
    "muito": "A big heap of many red balls",
    "pouco": "Only two small red balls on the ground",
    "tudo": "A full basket overflowing with many colorful toys",
    "nada": "An open empty box seen from above, nothing inside",
    "também": "Two children side by side both raising their right hand in exactly the same way",
    "e": "A red ball and a blue ball joined by a bold plus sign between them",
    "com": "A red ball and a blue ball together inside the same circle",
    "sem": "A red ball crossed out by a bold red diagonal line",
    "para": "A bold arrow flying toward a round red and white target",
    "de": "A bold arrow coming out of a small house, moving away from it",
    "porque": "A raindrop icon, a bold arrow, then an open umbrella icon (cause and effect)",
    "agora": "A simple analog clock with a bold downward arrow pointing right at it",
    "depois": "A bold arrow pointing to the right with a small clock at its tip",
    "antes": "A bold arrow pointing to the left with a small clock at its tip",
    "já": "A simple clock with a yellow lightning bolt beside it, meaning immediately",
    "ainda": "An hourglass with sand still falling",
    "sempre": "A bold blue infinity symbol",
    "nunca": "A blue infinity symbol crossed out by a bold red diagonal line",
    "talvez": "A balance scale held level, a green check on one plate and a red X on the other",
    "certo": "A bold green checkmark inside a green circle",
    "errado": "A bold red X inside a red circle",
    "dentro": "A red ball inside an open brown cardboard box",
    "fora": "A red ball on the ground outside and next to an open brown cardboard box",
    "em cima": "A red ball on top of a closed brown cardboard box",
    "embaixo": "A red ball under a wooden table",
    "perto": "A red ball very close to a brown box, almost touching it",
    "longe": "A red ball far away from a brown box, a long dashed line between them",
    "na frente": "A red ball in front of a brown box, partially covering it",
    "atrás": "A red ball peeking out from behind a brown box",
    "ao lado": "A red ball right beside a brown box, on its right side",

    # ── Ações ────────────────────────────────────────────────────────────────
    "ir": "The character walking away to the right, a bold arrow pointing ahead",
    "vir": "The character walking toward the viewer, a bold arrow pointing toward the viewer",
    "fazer": "The character busy building a tower of blocks with both hands",
    "ter": "The character holding a red ball in both hands, showing it",
    "pegar": "The character reaching out and grabbing a red ball from a table",
    "dar": "The character handing a red ball to another child",
    "colocar": "The character putting a red ball into a box",
    "tirar": "The character taking a red ball out of a box",
    "abrir": "The character opening a door",
    "fechar": "The character closing a door",
    "ligar": "The character pressing a light switch, the light bulb above glowing yellow",
    "desligar": "The character pressing a light switch, the light bulb above turned off and grey",
    "olhar": "The character looking with wide open eyes, one hand above the brows like a visor",
    "ouvir": "The character cupping one hand behind the ear, listening, small sound waves nearby",
    "falar": "The character speaking with mouth open, curved speech waves coming from the mouth",
    "comer": "The character sitting and eating food with a spoon raised to mouth",
    "beber": "The character drinking water from a glass",
    "dormir": "The character lying down sleeping, eyes closed, with ZZZ above the head",
    "brincar": "The character playing happily with toy blocks on the floor",
    "esperar": "The character sitting patiently on a chair, hands on lap, a small clock above",
    "parar": "The character standing with one arm extended, palm facing forward in a stop gesture",
    "sentar": "The character sitting down on a chair",
    "levantar": "The character getting up from a chair, half standing",
    "deitar": "The character lying down on a bed with eyes open",
    "acordar": "The character sitting up in bed stretching both arms, just woke up",
    "andar": "The character walking calmly, side view, one leg forward",
    "correr": "The character running fast, body leaning forward, legs spread, arms pumping",
    "pular": "The character jumping in the air, arms raised up, legs bent",
    "sair": "The character walking out through an open door",
    "entrar": "The character walking in through an open door toward the viewer",
    "voltar": "The character walking back, a bold U-turn arrow above",
    "ficar": "The character standing still, feet together, a small downward arrow under the feet",
    "chegar": "The character arriving at the front door of a house, waving",
    "subir": "The character climbing up stairs, a bold upward arrow beside",
    "descer": "The character walking down stairs, a bold downward arrow beside",
    "lavar": "The character washing a plate in a sink, water and soap bubbles",
    "limpar": "The character wiping a table with a cloth",
    "vestir": "The character putting a t-shirt on over the head",
    "ler": "The character reading an open book",
    "escrever": "The character writing with a pencil on a sheet of paper",
    "desenhar": "The character drawing a sun on paper with a crayon",
    "pintar": "The character painting on paper with a paintbrush",
    "cantar": "The character singing, mouth open, music notes floating around",
    "dançar": "The character dancing, arms raised, one leg lifted, music notes around",
    "assistir": "The character sitting on a sofa watching television",
    "jogar": "The character throwing a ball forward with one arm",
    "ajudar": "The character holding another child's hand, helping them stand up",
    "abraçar": "Two characters hugging each other warmly, arms wrapped around each other",
    "beijar": "The character giving a kiss on the cheek of their mother, a small heart above",
    "procurar": "The character searching, looking through a big magnifying glass",
    "achar": "The character happily holding up a red ball just found, small sparkles around it",
    "mostrar": "The character holding up a drawing, showing it to the viewer",
    "trocar": "Two children exchanging toys, a ball and a doll, two curved arrows between them",
    "guardar": "The character putting toys into a toy box",
    "quebrar": "The character holding a broken toy car in two pieces, surprised",
    "consertar": "The character fixing a toy car with a screwdriver",
    "cair": "The character falling down, losing balance, motion lines",
    "empurrar": "The character pushing a big box with both hands",
    "puxar": "The character pulling a toy wagon by a rope",
    "chamar": "The character calling out with both hands cupped around the mouth",
    "cortar": "The character cutting paper with scissors",
    "cozinhar": "The character stirring a pot on a stove with a wooden spoon",
    "comprar": "The character at a shop counter receiving a shopping bag",
    "pagar": "The character handing money to a cashier at a counter",
    "nadar": "The character swimming in blue water",
    "rir": "The character laughing out loud, eyes closed, big open mouth",
    "chorar": "The character crying, tears streaming down both cheeks",
    "gritar": "The character shouting, mouth wide open, bold lines coming from the mouth",
    "começar": "A bold green play button triangle",
    "terminar": "A black and white checkered finish flag",
    "saber": "The character touching their forehead, confident smile, a light bulb above the head",
    "pensar": "The character with a hand on the chin, a thought bubble above the head",
    "sentir": "The character with both hands over the heart, eyes closed",
    "precisar": "The character holding one hand forward palm up, urgent look, exclamation mark above",
    "poder": "A bold green open padlock",
    "lembrar": "The character with a finger on the temple, a thought bubble with a small heart",
    "esquecer": "The character scratching the head, an empty thought bubble with a question mark",
    "tocar": "The character touching a soft ball gently with one finger",
    "segurar": "The character holding the string of a red balloon",
    "morder": "The character biting into a red apple",
    "bater": "The character knocking on a door with a closed hand",
    "apertar": "The character pressing a big red button",
    "soprar": "The character blowing out the candles on a birthday cake",
    "cheirar": "The character smelling a flower with eyes closed",
    "estudar": "The character sitting at a desk studying with open books",
    "trabalhar": "The character working at a desk with a laptop",
    "passear": "The character walking in a park holding an adult's hand",
    "viajar": "The character pulling a suitcase, an airplane in the sky",
    "rasgar": "The character tearing a sheet of paper in two",
    "encher": "The character filling a glass with water from a jug",
    "esvaziar": "The character pouring water out of a glass into a sink",
    "misturar": "The character mixing in a bowl with a spoon",
    "colar": "The character gluing a paper shape onto a sheet with a glue stick",
    "empilhar": "The character stacking blocks into a tall tower",
    "montar": "The character assembling a toy from separate pieces",
    "balançar": "The character on a playground swing",
    "escorregar": "The character sliding down a playground slide",
    "girar": "The character spinning around with arms out, circular motion lines",
    "fazer carinho": "The character gently petting a dog",
    "dividir": "The character breaking a cookie in half to share it with a friend",
    "emprestar": "The character lending a pencil to a friend",
    "ganhar": "The character holding up a gold trophy, very happy",
    "perder": "The character disappointed with slumped shoulders while another child holds a trophy",

    # ── Sentimentos ──────────────────────────────────────────────────────────
    "feliz": "The character with a very happy expression: wide smile, rosy cheeks, bright eyes",
    "triste": "The character with a sad expression: downturned arc mouth, a single teardrop falling down one cheek",
    "bravo": "The character with an angry expression: furrowed brows angled down, tight frown mouth",
    "com medo": "The character with a scared expression: wide open eyes, open mouth, eyebrows raised in fear",
    "cansado": "The character tired: droopy half-closed eyes, yawning, shoulders slumped",
    "calmo": "The character calm and relaxed: gentle smile, eyes softly closed, hands resting",
    "nervoso": "The character anxious: biting nails, wobbly mouth, a sweat drop on the forehead",
    "surpreso": "The character with a surprised expression: raised eyebrows, wide eyes, mouth open in O shape",
    "animado": "The character excited and celebrating: both arms raised up, big smile",
    "entediado": "The character bored: head resting on one hand, flat mouth, half-closed eyes",
    "envergonhado": "The character embarrassed: large red circles on cheeks, eyes looking away downward, hands near face",
    "confuso": "The character confused: scratching the head, one eyebrow raised, question marks around",
    "preocupado": "The character worried: eyebrows raised in the middle, biting lip, hands clasped together",
    "frustrado": "The character frustrated: clenched fists, gritted teeth, a scribble cloud above the head",
    "orgulhoso": "The character proud: chest out, hands on hips, big smile, a small star beside",
    "com ciúmes": "The character jealous: arms crossed, side glance at another child hugging their mother",
    "sozinho": "The character sitting alone on a bench hugging their knees, empty space around",
    "tímido": "The character shy: half hidden behind a door, small smile, looking down",

    # ── Corpo ────────────────────────────────────────────────────────────────
    "cabeça": "The character's head and shoulders, a red circle highlights the whole head",
    "cabelo": "Close-up of the character's head, a red circle highlights the hair",
    "olho": "Close-up of the character's face, a red circle highlights one eye",
    "orelha": "Close-up of the character's face, a red circle highlights one ear",
    "nariz": "Close-up of the character's face, a red circle highlights the nose prominently",
    "boca": "Close-up of the character's face, a red circle highlights the mouth",
    "dente": "Close-up of the character smiling widely, a red circle highlights the teeth",
    "língua": "Close-up of the character sticking out the tongue, a red circle highlights the tongue",
    "rosto": "The character's face from the front, a red outline around the whole face",
    "pescoço": "The character's head and shoulders, a red circle highlights the neck",
    "ombro": "The character's upper body, a red circle highlights one shoulder",
    "braço": "The character standing with one arm extended sideways, a red circle highlights the arm",
    "mão": "The character's hand raised with palm facing forward, fingers spread open",
    "dedo": "The character's hand with the index finger raised, a red circle highlights the finger",
    "barriga": "The character standing, a red circle highlights the belly",
    "costas": "The character seen from behind, showing the back view",
    "perna": "The character standing, a red circle highlights one leg",
    "joelho": "The character's leg bent, a red circle marks the knee joint clearly",
    "pé": "The character standing barefoot, a red circle highlights one foot",
    "bumbum": "The character seen from behind wearing shorts, a red circle highlights the bottom",
    "unha": "Close-up of the character's hand, red circles highlight the fingernails",
    "bochecha": "Close-up of the character's face, a red circle highlights one cheek",
    "cotovelo": "The character with one arm bent, a red circle highlights the elbow",
    "peito": "The character standing in a t-shirt, a red circle highlights the chest",

    # ── Saúde ────────────────────────────────────────────────────────────────
    "com fome": "The character hungry: hand on belly, thought bubble with a plate of food",
    "com sede": "The character thirsty: wiping the forehead, thought bubble with a glass of water",
    "com sono": "The character sleepy: yawning and rubbing one eye",
    "com frio": "The character cold: shivering, hugging themselves, snowflakes around",
    "com calor": "The character hot: sweating, red cheeks, fanning the face with one hand, a sun above",
    "dor": "The character showing pain: furrowed brows, eyes tightly shut, grimace mouth (NOT smiling), hand on belly",
    "dor de cabeça": "The character with both hands on the head, grimacing, red zigzag lines around the head",
    "dor de barriga": "The character with both hands on the belly, grimacing, red zigzag lines on the belly",
    "dor de dente": "The character with a hand on a swollen cheek, grimacing, red zigzag lines on the cheek",
    "dor de garganta": "The character with a hand on the throat, grimacing, red zigzag lines on the neck",
    "machucado": "The character sitting, pointing sadly at a small scrape on the knee",
    "sangue": "A single red drop of blood",
    "febre": "The character in bed with a thermometer in the mouth, red cheeks, sweat drops",
    "tosse": "The character coughing into the elbow, small cough lines",
    "nariz escorrendo": "The character with a runny nose holding a tissue",
    "vomitar": "The character feeling sick, green face, leaning over a toilet bowl (nothing shown coming out)",
    "enjoado": "The character nauseous: green face, one hand over the mouth",
    "doente": "The character sick in bed under a blanket, pale face, thermometer on the nightstand",
    "coceira": "The character scratching one arm, small red dots on the skin",
    "tontura": "The character dizzy: spiral eyes, little stars circling the head",
    "alergia": "The character sneezing, red spots on the cheeks, a flower nearby",
    "remédio": "A medicine bottle with a measuring spoon",
    "curativo": "An adhesive bandage strip",
    "injeção": "A medical syringe",
    "vacina": "A small vaccine vial next to a syringe",
    "termômetro": "A digital thermometer",
    "cadeira de rodas": "A wheelchair, side view",
    "aparelho auditivo": "A behind-the-ear hearing aid",

    # ── Higiene ──────────────────────────────────────────────────────────────
    "fazer xixi": "The character sitting on a toilet, modest and covered, a small yellow droplet icon above",
    "fazer cocô": "The character sitting on a toilet, modest and covered, a small brown swirl icon above",
    "vaso sanitário": "A white toilet bowl with the lid open",
    "fralda": "A clean white baby diaper",
    "trocar fralda": "An adult changing a baby's diaper on a changing table",
    "papel higiênico": "A roll of toilet paper",
    "lavar as mãos": "The character washing hands under a faucet with soap bubbles",
    "tomar banho": "The character in the shower, water spraying, soap bubbles covering the body, modest",
    "escovar os dentes": "The character brushing teeth with a toothbrush, toothpaste foam",
    "escova de dentes": "A toothbrush with toothpaste on the bristles",
    "pasta de dente": "A tube of toothpaste",
    "sabonete": "A bar of soap with a few bubbles",
    "toalha": "A folded bath towel",
    "xampu": "A shampoo bottle",
    "pentear o cabelo": "The character combing their hair in front of a mirror",
    "pente": "A hair comb",
    "cortar as unhas": "The character cutting fingernails with a nail clipper",
    "lenço": "A tissue coming out of a tissue box",
    "assoar o nariz": "The character blowing the nose into a tissue",
    "desodorante": "A stick deodorant",
    "absorvente": "An individually wrapped sanitary pad",

    # ── Comidas ──────────────────────────────────────────────────────────────
    "comida": "A plate of food with rice, beans and a piece of meat, fork and knife beside",
    "café da manhã": "A breakfast set: a cup of milk, a bread roll and a banana, a rising sun above",
    "almoço": "A Brazilian lunch plate: rice, beans, meat and salad, a high sun above",
    "jantar": "A plate of soup and bread on a table, a crescent moon above",
    "lanche": "A sandwich and a small juice box",
    "pão": "A Brazilian French bread roll (pão francês)",
    "biscoito": "Two round cookies",
    "bolo": "A slice of chocolate cake on a small plate",
    "arroz": "A bowl of white rice",
    "feijão": "A bowl of cooked black beans",
    "macarrão": "A plate of spaghetti with tomato sauce",
    "carne": "A grilled steak on a plate",
    "frango": "A roasted chicken drumstick",
    "peixe (comida)": "A cooked fish fillet on a plate with a lemon slice",
    "ovo": "A fried egg",
    "batata": "Two whole brown potatoes",
    "batata frita": "French fries in a red paper container",
    "salada": "A bowl of green salad with tomato slices",
    "sopa": "A bowl of hot soup with a spoon and steam",
    "pizza": "A slice of pizza with cheese and tomato",
    "sanduíche": "A sandwich with cheese, ham and lettuce",
    "hambúrguer": "A hamburger with bun, patty, cheese and lettuce",
    "cachorro-quente": "A hot dog in a bun with sausage",
    "queijo": "A wedge of yellow cheese with holes",
    "presunto": "Pink slices of ham",
    "manteiga": "A block of butter on a small dish with a butter knife",
    "iogurte": "A small yogurt cup with a spoon",
    "cereal": "A bowl of cereal with milk and a spoon",
    "mingau": "A bowl of warm porridge with a spoon",
    "tapioca": "A folded white Brazilian tapioca crepe",
    "pão de queijo": "Three small round Brazilian cheese breads",
    "fruta": "A group of fruits: an apple, a banana and an orange",
    "banana": "A yellow banana",
    "maçã": "A red apple with a green leaf",
    "laranja": "An orange fruit with a green leaf",
    "uva": "A bunch of purple grapes",
    "morango": "A red strawberry",
    "melancia": "A slice of watermelon",
    "mamão": "A papaya cut in half showing the seeds",
    "manga": "A ripe mango",
    "abacaxi": "A pineapple",
    "pera": "A green pear",
    "legumes": "A carrot, a broccoli and a tomato together",
    "cenoura": "An orange carrot with green leaves",
    "tomate": "A red tomato",
    "milho": "An ear of yellow corn",
    "pipoca": "A striped bucket of popcorn",
    "sorvete": "An ice cream cone with one scoop",
    "chocolate": "A chocolate bar partially unwrapped",
    "bala": "A wrapped candy",
    "doce": "A Brazilian brigadeiro chocolate sweet in a small paper cup",
    "pirulito": "A round colorful swirl lollipop",
    "gelatina": "A red jelly dessert in a bowl",
    "chiclete": "A pink bubble gum bubble and a gum wrapper",

    # ── Bebidas ──────────────────────────────────────────────────────────────
    "água": "A simple clear drinking glass filled with blue water",
    "suco": "A glass of orange juice with a straw",
    "leite": "A glass of white milk",
    "refrigerante": "A soda can",
    "café": "A small cup of black coffee with steam",
    "chá": "A cup of tea with a tea bag tag hanging out",
    "vitamina": "A tall glass of pink fruit smoothie with a straw and a strawberry",
    "achocolatado": "A glass of chocolate milk",
    "mamadeira": "A baby bottle with milk",

    # ── Objetos ──────────────────────────────────────────────────────────────
    "copo": "An empty drinking glass",
    "prato": "An empty white plate",
    "colher": "A spoon",
    "garfo": "A fork",
    "faca": "A table knife",
    "tigela": "An empty bowl",
    "canudo": "A striped drinking straw",
    "garrafa": "A water bottle",
    "guardanapo": "A folded paper napkin",
    "panela": "A cooking pot with a lid",
    "lancheira": "A child's lunch box",
    "celular": "A smartphone",
    "tablet": "A tablet computer",
    "computador": "A desktop computer with monitor and keyboard",
    "controle remoto": "A TV remote control",
    "chave": "A house key",
    "lixo": "A trash can with a lid",
    "óculos": "A pair of eyeglasses",
    "relógio": "A wristwatch",

    # ── Roupas ───────────────────────────────────────────────────────────────
    "roupa": "A t-shirt and a pair of pants side by side",
    "camiseta": "A short-sleeved t-shirt",
    "calça": "A pair of jeans",
    "short": "A pair of shorts",
    "vestido": "A girl's dress",
    "saia": "A skirt",
    "casaco": "A warm zip-up jacket",
    "meia": "A pair of socks",
    "sapato": "A pair of shoes",
    "tênis": "A pair of sneakers",
    "chinelo": "A pair of flip-flops",
    "cueca": "A pair of boys' briefs underwear",
    "calcinha": "A pair of girls' panties underwear",
    "pijama": "A pajama set with shirt and pants",
    "boné": "A baseball cap",
    "chapéu": "A sun hat",
    "uniforme": "A school uniform t-shirt with a small school emblem",

    # ── Casa ─────────────────────────────────────────────────────────────────
    "quarto": "A bedroom with a bed, a pillow and a bedside lamp",
    "sala": "A living room with a sofa and a television",
    "cozinha": "A kitchen with a stove, a sink and cabinets",
    "banheiro": "A bathroom with a toilet, a sink and a shower",
    "quintal": "A backyard with grass, a tree and a fence",
    "cama": "A bed with a pillow and blanket",
    "travesseiro": "A pillow",
    "cobertor": "A folded blanket",
    "sofá": "A sofa",
    "mesa": "A table",
    "cadeira": "A chair",
    "televisão": "A television",
    "porta": "A closed door",
    "janela": "A window",
    "luz": "A glowing light bulb",
    "armário": "A wardrobe closet",
    "geladeira": "A refrigerator",
    "fogão": "A kitchen stove",
    "micro-ondas": "A microwave oven",
    "chuveiro": "A shower head with water spraying",
    "banheira": "A bathtub with water and bubbles",
    "escada": "A staircase",
    "ventilador": "An electric fan",

    # ── Escola ───────────────────────────────────────────────────────────────
    "mochila": "A school backpack",
    "caderno": "A spiral notebook",
    "livro": "A closed book",
    "lápis": "A pencil",
    "lápis de cor": "A group of colored pencils",
    "giz de cera": "A group of wax crayons",
    "caneta": "A pen",
    "borracha": "An eraser",
    "estojo": "A pencil case",
    "régua": "A ruler",
    "tesoura": "A pair of child safety scissors",
    "cola": "A glue bottle",
    "papel": "A blank sheet of paper",
    "tinta": "Paint pots in different colors",
    "pincel": "A paintbrush",
    "massinha": "Colorful play dough balls",
    "quadro": "A classroom whiteboard",
    "sala de aula": "A classroom with small desks and a whiteboard",
    "recreio": "A school courtyard with a ball and a slide",
    "dever de casa": "A notebook with a pencil, a small house icon on the cover",
    "fila": "The character standing in a line with other children",

    # ── Brinquedos e lazer ───────────────────────────────────────────────────
    "brinquedo": "A pile of toys: a ball, a teddy bear and a toy car",
    "bola": "A colorful ball",
    "boneca": "A doll",
    "carrinho": "A toy car",
    "blocos": "Colorful toy building blocks",
    "quebra-cabeça": "Jigsaw puzzle pieces",
    "bicicleta": "A bicycle",
    "balanço": "A playground swing",
    "escorregador": "A playground slide",
    "bolhas de sabão": "Soap bubbles with a bubble wand",
    "música": "Two music notes",
    "desenho animado": "A television showing a cartoon",
    "vídeo": "A tablet screen with a play button",
    "jogo": "A board game with dice",
    "videogame": "A video game controller",
    "pipa": "A colorful diamond-shaped kite flying with its string",
    "ursinho de pelúcia": "A teddy bear",
    "fantoche": "A hand puppet",
    "tambor": "A toy drum with drumsticks",
    "cama elástica": "A trampoline",
    "patinete": "A kick scooter",
    "dominó": "Domino tiles",

    # ── Lugares ──────────────────────────────────────────────────────────────
    "casa": "A simple house with a red roof",
    "escola": "A school building with a flag and a clock",
    "parque": "A green park with trees and a bench",
    "parquinho": "A playground with a slide and a swing",
    "praia": "A beach with sand, sea, sun and a beach umbrella",
    "piscina": "A swimming pool with a ladder",
    "mercado": "A supermarket storefront with a shopping cart",
    "shopping": "A large shopping mall building",
    "restaurante": "A restaurant front with a fork and knife sign",
    "padaria": "A bakery storefront with bread in the window",
    "farmácia": "A pharmacy storefront with a green cross sign",
    "loja": "A small shop storefront with an awning",
    "hospital": "A hospital building with a red cross",
    "terapia": "A therapy room with a small table, two chairs, toys and picture cards",
    "igreja": "A church with a bell tower",
    "casa da vovó": "A cozy small house with flowers and a rocking chair on the porch",
    "rua": "A street with sidewalk and a crosswalk",
    "cinema": "A movie theater screen with rows of seats",
    "zoológico": "A zoo entrance with a giraffe behind a fence",
    "fazenda": "A farm with a red barn and a fence",

    # ── Transportes ──────────────────────────────────────────────────────────
    "carro": "A car, side view",
    "ônibus": "A bus, side view",
    "van escolar": "A yellow school van, side view",
    "moto": "A motorcycle, side view",
    "avião": "An airplane",
    "trem": "A train",
    "metrô": "A subway train at a station platform",
    "barco": "A boat on water",
    "caminhão": "A truck, side view",
    "helicóptero": "A helicopter",
    "ambulância": "An ambulance, side view",

    # ── Pessoas ──────────────────────────────────────────────────────────────
    "mamãe": "An adult woman, the character's mother, smiling, same art style as the character",
    "papai": "An adult man, the character's father, smiling, same art style as the character",
    "irmão": "A boy a bit older than the character, the character's brother, smiling",
    "irmã": "A girl a bit older than the character, the character's sister, smiling",
    "vovó": "An elderly woman with grey hair and glasses, smiling",
    "vovô": "An elderly man with grey hair and glasses, smiling",
    "bebê": "A baby in a diaper sitting, smiling",
    "menino": "The character standing and waving",
    "menina": "The character standing and waving",
    "criança": "A boy and a girl standing side by side",
    "amigo": "The character and another child side by side, smiling, arms over shoulders",
    "família": "A family group: mother, father, the character and a baby",
    "homem": "An adult man standing",
    "mulher": "An adult woman standing",
    "tio": "An adult man with a beard, smiling, waving",
    "tia": "An adult woman with long hair, smiling, waving",
    "primo": "A child slightly younger than the character, smiling",
    "todo mundo": "A group of diverse people of different ages standing together",
    "professora": "A female teacher standing next to a whiteboard",
    "médico": "A doctor in a white coat with a stethoscope",
    "terapeuta": "A friendly therapist sitting at a small table with picture cards",
    "dentista": "A dentist in a white coat with a mask and a dental mirror",
    "motorista": "A driver behind a bus steering wheel",
    "policial": "A police officer in uniform",
    "bombeiro": "A firefighter in uniform with helmet",
    "cuidador": "An adult caregiver holding a child's hand",

    # ── Animais ──────────────────────────────────────────────────────────────
    "animal": "A group of animals: a dog, a cat and a bird",
    "cachorro": "A dog, side view",
    "gato": "A cat sitting",
    "passarinho": "A small bird",
    "peixe": "A fish",
    "cavalo": "A horse",
    "vaca": "A cow",
    "porco": "A pig",
    "galinha": "A hen",
    "pato": "A duck",
    "ovelha": "A sheep",
    "coelho": "A rabbit",
    "rato": "A mouse",
    "leão": "A lion",
    "elefante": "An elephant",
    "macaco": "A monkey",
    "girafa": "A giraffe",
    "urso": "A bear",
    "tartaruga": "A turtle",
    "sapo": "A frog",
    "cobra": "A friendly-looking snake",
    "dinossauro": "A friendly-looking dinosaur",
    "borboleta": "A butterfly",
    "formiga": "An ant",
    "abelha": "A bee",
    "aranha": "A friendly-looking spider",

    # ── Natureza ─────────────────────────────────────────────────────────────
    "sol": "A bright yellow sun",
    "chuva": "A grey cloud with falling raindrops",
    "lua": "A crescent moon",
    "estrela": "A yellow star",
    "nuvem": "A white cloud",
    "vento": "Curved wind lines blowing leaves",
    "céu": "A blue sky with a few clouds",
    "arco-íris": "A rainbow",
    "trovão": "A dark cloud with a lightning bolt",
    "árvore": "A tree with a green crown and brown trunk",
    "flor": "A flower",
    "planta": "A potted plant",
    "areia": "A pile of sand with a toy bucket and shovel",
    "mar": "Blue sea waves under the sky",

    # ── Tempo ────────────────────────────────────────────────────────────────
    "hoje": "A calendar page with one day square highlighted by a red circle",
    "amanhã": "A calendar with a bold arrow pointing forward to the next day square",
    "ontem": "A calendar with a bold arrow pointing back to the previous day square",
    "manhã": "A sun rising over the horizon",
    "tarde": "An orange sun lowering in the sky",
    "noite": "A crescent moon and stars in a dark blue sky",
    "dia": "A bright sun in a light blue sky",
    "semana": "A calendar row of seven squares, all highlighted",
    "fim de semana": "A calendar row of seven squares, only the last two highlighted",
    "segunda-feira": "A calendar row of seven squares, only the 2nd square highlighted",
    "terça-feira": "A calendar row of seven squares, only the 3rd square highlighted",
    "quarta-feira": "A calendar row of seven squares, only the 4th square highlighted",
    "quinta-feira": "A calendar row of seven squares, only the 5th square highlighted",
    "sexta-feira": "A calendar row of seven squares, only the 6th square highlighted",
    "sábado": "A calendar row of seven squares, only the 7th square highlighted",
    "domingo": "A calendar row of seven squares, only the 1st square highlighted",
    "hora": "A round analog wall clock",
    "aniversário": "A birthday cake with lit candles",
    "festa": "Colorful balloons and confetti",
    "férias": "A beach umbrella next to a suitcase",
    "Natal": "A decorated Christmas tree with a star on top",
    "Páscoa": "A decorated Easter egg next to a chocolate bunny",
    "Carnaval": "A colorful carnival mask with confetti",

    # ── Cores ────────────────────────────────────────────────────────────────
    "vermelho": "A paint splash in solid red",
    "azul": "A paint splash in solid blue",
    "amarelo": "A paint splash in solid yellow",
    "verde": "A paint splash in solid green",
    "preto": "A paint splash in solid black",
    "branco": "A paint splash in solid white with a black outline",
    "rosa": "A paint splash in solid pink",
    "roxo": "A paint splash in solid purple",
    "laranja (cor)": "A paint splash in solid orange",
    "marrom": "A paint splash in solid brown",
    "cinza": "A paint splash in solid grey",

    # ── Descrições ───────────────────────────────────────────────────────────
    "grande": "A large red ball next to a tiny red ball, the large one outlined in green",
    "pequeno": "A large red ball next to a tiny red ball, the tiny one outlined in green",
    "quente": "A cup with red wavy heat lines rising from it",
    "frio": "An ice cube with blue snowflakes around it",
    "bom": "A big green thumbs-up hand",
    "ruim": "A big red thumbs-down hand",
    "bonito": "A beautiful flower with sparkles around it",
    "feio": "A wilted, droopy dried flower",
    "gostoso": "The character licking their lips and rubbing their belly, holding a spoon, delighted",
    "limpo": "A sparkling clean plate with shine sparkles",
    "sujo": "A dirty plate with brown stains",
    "molhado": "A t-shirt dripping with water drops",
    "seco": "A dry folded t-shirt next to a sun",
    "cheio": "A glass filled to the brim with water",
    "vazio": "An empty glass",
    "rápido": "A rabbit running with speed lines",
    "devagar": "A turtle walking slowly",
    "alto": "A tall giraffe next to a short dog, the giraffe outlined in green",
    "baixo": "A tall giraffe next to a short dog, the dog outlined in green",
    "forte": "The character flexing arm muscles, confident smile",
    "fraco": "The character struggling to lift a small box, tired face",
    "novo": "A shiny new toy car with sparkles",
    "velho": "An old worn-out shoe with patches and holes",
    "duro": "A hard grey rock",
    "mole": "A soft fluffy pillow being pressed, sinking in",
    "pesado": "A heavy iron weight pressing down a scale",
    "leve": "A feather floating in the air",
    "barulho": "A loudspeaker with big bold sound waves",
    "silêncio": "The character with the index finger on the lips, shh gesture",
    "aberto": "An open door",
    "fechado": "A closed door with a padlock",
    "quebrado": "A plate cracked in two pieces",
    "salgado": "A salt shaker sprinkling salt",
    "azedo": "The character puckering their face after tasting a lemon slice",
    "fácil": "A simple puzzle of two pieces with a green checkmark",
    "difícil": "A complicated puzzle of many scattered pieces with a red question mark",

    # ── Social ───────────────────────────────────────────────────────────────
    "oi": "The character waving hello with a big smile",
    "tchau": "The character waving goodbye while walking away",
    "bom dia": "A smiling rising sun",
    "boa tarde": "A smiling orange afternoon sun",
    "boa noite": "A smiling crescent moon with stars",
    "por favor": "The character with hands pressed together in a pleading gesture, polite smile",
    "obrigado": "The character with one hand on the heart, small bow, smiling",
    "desculpa": "The character with an apologetic face, hand on chest, head slightly bowed",
    "de nada": "The character with an open palm gesture and a warm smile",
    "tudo bem?": "The character with a thumbs up and a raised questioning eyebrow, a small question mark",
    "legal": "The character giving two thumbs up with a big smile, sparkles around",
    "eu te amo": "The character making a heart shape with both hands, small hearts floating",
    "parabéns": "A party popper bursting with confetti",
    "minha vez": "The character holding a dice and pointing to their own chest",
    "sua vez": "The character handing a dice toward the viewer",
    "vamos": "The character beckoning with one hand while walking forward",
    "não sei": "The character shrugging shoulders with both palms up",
    "não entendi": "The character with a hand behind the ear, puzzled face, a question mark above",
    "olha!": "The character pointing excitedly, wide eyes, an exclamation mark above",
    "me deixa sozinho": "The character turned away, one hand raised in a stop gesture",
    "eba!": "The character jumping with joy, both fists in the air",
    "eca!": "The character disgusted: tongue out, scrunched face",

    # ── Perguntas ────────────────────────────────────────────────────────────
    "quem?": "A person silhouette head with a large question mark",
    "o quê?": "A closed box with a large question mark on it",
    "onde?": "A map location pin with a large question mark",
    "quando?": "A clock with a large question mark",
    "por quê?": "A thought bubble containing a large question mark",
    "como?": "A gear with a large question mark",
    "qual?": "Three balls of different colors with a large question mark above",
    "quanto?": "A pile of blocks with a large question mark above",
    "posso?": "The character raising one hand politely, a small question mark above",
}

# Números: gerados por regra (dígitos são texto, por isso o pedido explícito)
for _n in range(21):
    PROMPTS[str(_n)] = (
        f'The number "{_n}" written as large bold black digits'
        + (f", with {_n} small blue dots below arranged in rows of five" if _n else ", with an empty circle below")
    )


# Palavras que viram o mesmo slug sem acento
SLUG_OVERRIDE = {"vovó": "vovo_f", "vovô": "vovo_m"}


def slugify(palavra: str) -> str:
    s = unicodedata.normalize("NFKD", palavra).encode("ascii", "ignore").decode().lower()
    s = re.sub(r"[^a-z0-9]+", "_", s).strip("_")
    if s.isdigit():
        return f"numero_{s}"
    return SLUG_OVERRIDE.get(palavra, s)


def build(nivel: int | None = None) -> list[dict]:
    rows = list(csv.DictReader(LISTA.open(encoding="utf-8")))
    faltando = [r["palavra"] for r in rows if r["palavra"] not in PROMPTS]
    sobrando = sorted(set(PROMPTS) - {r["palavra"] for r in rows})
    if faltando or sobrando:
        print(f"Sem prompt: {faltando}\nSem palavra no CSV: {sobrando}")
        sys.exit(1)

    out = []
    for r in rows:
        if nivel and int(r["nivel"]) != nivel:
            continue
        p = r["palavra"]
        tipo = r["tipo_imagem"]
        desc = PROMPTS[p]
        base = slugify(p)
        for chave, texto in variantes(p, tipo):
            partes = [desc, texto, STYLE[tipo]] if texto else [desc, STYLE[tipo]]
            out.append({
                "slug": f"{base}__{chave}" if chave else base,
                "slug_palavra": base,
                "palavra": p,
                "variante": chave or "",
                "categoria": r["categoria"],
                "nivel": int(r["nivel"]),
                "tipo_imagem": tipo,
                "safety_tolerance": SAFETY.get(p, "4"),
                "descricao": desc,
                "prompt": ". ".join(partes),
            })

    slugs = [o["slug"] for o in out]
    dups = {s for s in slugs if slugs.count(s) > 1}
    if dups:
        print(f"Slugs duplicados: {dups}")
        sys.exit(1)
    return out


MENSAGEM_INICIAL = (
    f"{SYSTEM_PROMPT}\n\n"
    "The 3 attached images are the reference character (front view, side view, and "
    "mouth view). Use this character as the base for every person in every image of "
    "this conversation: same head shape, proportions, outline and flat 2D style.\n"
    "For images of objects, places and symbols, use only the art style and do not draw "
    "the character.\n"
    "Generate exactly one square (1:1) image per prompt I send. "
    "Reply only \"OK\" now and wait for my first prompt."
)


def exportar_chatgpt(items: list[dict]) -> int:
    """Gera docs/chatgpt/lote_XX.md com 100 palavras cada, prontos para colar."""
    ordem = sorted(items, key=lambda o: o["nivel"])  # sort estável: mantém ordem do CSV
    palavras = list(dict.fromkeys(o["palavra"] for o in ordem))
    lotes = [palavras[i:i + PALAVRAS_POR_LOTE] for i in range(0, len(palavras), PALAVRAS_POR_LOTE)]

    OUT_CHATGPT.mkdir(parents=True, exist_ok=True)
    for f in OUT_CHATGPT.glob("lote_*.md"):
        f.unlink()

    refs = "\n".join(f"   - `{REF_DIR / r}`" for r in REF_FILES)
    n_global = 0
    for i, lote in enumerate(lotes, 1):
        do_lote = [o for o in ordem if o["palavra"] in set(lote)]
        niveis = sorted({o["nivel"] for o in do_lote})
        linhas = [
            f"# Lote {i:02d} de {len(lotes):02d}",
            "",
            f"Palavras {n_global + 1}–{n_global + len(lote)} · nível {', '.join(map(str, niveis))} · "
            f"{len(do_lote)} imagens",
            "",
            "## Como usar",
            "",
            "1. Abra uma **conversa nova** no ChatGPT.",
            "2. Anexe as 3 imagens de referência do personagem:",
            refs,
            "3. Junto com as imagens, cole a **mensagem inicial** abaixo.",
            "4. Depois cole **um prompt por vez** e salve a imagem com o nome indicado acima dele.",
            "5. Se o personagem começar a mudar, abra uma conversa nova e repita os passos 2 e 3.",
            "",
            "## Mensagem inicial",
            "",
            "```",
            MENSAGEM_INICIAL,
            "```",
            "",
            "## Prompts",
        ]
        for palavra in lote:
            n_global += 1
            variantes_palavra = [o for o in do_lote if o["palavra"] == palavra]
            o0 = variantes_palavra[0]
            linhas += ["", f"### {n_global}. {palavra} ({o0['categoria']})"]
            for o in variantes_palavra:
                linhas += ["", f"**{o['slug']}.png**", "", "```", o["prompt"], "```"]
        (OUT_CHATGPT / f"lote_{i:02d}.md").write_text("\n".join(linhas) + "\n", encoding="utf-8")
    return len(lotes)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--nivel", type=int, choices=[1, 2])
    ap.add_argument("--show", metavar="PALAVRA", help="Mostra o prompt completo de uma palavra")
    args = ap.parse_args()

    items = build(args.nivel)

    if args.show:
        achados = [o for o in items if args.show in (o["palavra"], o["slug"], o["slug_palavra"])]
        if not achados:
            sys.exit(f"Palavra '{args.show}' não encontrada")
        print(f"SYSTEM_PROMPT: {SYSTEM_PROMPT}\n")
        for o in achados:
            print(f"[{o['slug']}] safety={o['safety_tolerance']}\n{o['prompt']}\n")
        return

    OUT_JSON.write_text(json.dumps(
        {"system_prompt": SYSTEM_PROMPT, "style": STYLE, "items": items},
        ensure_ascii=False, indent=2,
    ), encoding="utf-8")
    with OUT_CSV.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=items[0].keys())
        w.writeheader()
        w.writerows(items)
    n_lotes = exportar_chatgpt(items)
    print(f"{n_lotes} lotes de até {PALAVRAS_POR_LOTE} palavras → {OUT_CHATGPT}/")
    palavras = len({o["palavra"] for o in items})
    print(f"{palavras} palavras → {len(items)} prompts → {OUT_JSON} e {OUT_CSV}")


if __name__ == "__main__":
    main()
