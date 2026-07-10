#!/usr/bin/env python3
"""
Teste Ideogram v3 com imagem de referência do personagem.

Comparativo com nano-banana-pro/edit ($0.15/img):
  - Ideogram v3 TURBO   : $0.03/img  (5× mais barato)
  - Ideogram v3 BALANCED: $0.06/img  (2.5× mais barato)
  - Ideogram v3 QUALITY : $0.09/img  (1.7× mais barato)

Limitação atual da API: reference_image_urls aceita apenas 1 imagem.
Usamos frente.png como âncora de estilo do personagem.

Imagem de referência esperada em:
    personagem/menino/frente.png

Dependência:
    python3 -m pip install fal-client

Uso:
    export FAL_KEY=sua_chave

    # Teste TURBO — 20 imagens (~$0.60):
    python3 scripts/test_ideogram.py

    # Escolher velocidade/qualidade:
    python3 scripts/test_ideogram.py --speed BALANCED
    python3 scripts/test_ideogram.py --speed QUALITY

    # Gerar só uma palavra para teste rápido (~$0.03):
    python3 scripts/test_ideogram.py --word triste

    # Refazer upload da referência:
    python3 scripts/test_ideogram.py --force-upload

Custo: 20 imagens × $0.03 (TURBO) ≈ $0.60
Resultados em: test-output/ideogram/
"""

import argparse
import json
import os
import sys
import time
import urllib.request
from pathlib import Path

try:
    import fal_client
except ImportError:
    print("Erro: fal-client não instalado.")
    print("  python3 -m pip install fal-client")
    sys.exit(1)

FAL_KEY = os.environ.get("FAL_KEY", "")

# ── Imagem de referência ──────────────────────────────────────────────────────
# Ideogram v3 suporta apenas 1 imagem em reference_image_urls (limitação atual da API)

REF_DIR   = Path("personagem/menino")
REF_FILE  = "frente.png"
REF_CACHE = REF_DIR / "ref_url_ideogram.json"

# ── Estilo aplicado a todos os prompts ────────────────────────────────────────

STYLE = (
    "Keep the exact same character design and flat 2D art style as the reference image. "
    "White background. Bold black outlines. Solid flat colors. "
    "No shadows. No gradients. No text. Centered composition. AAC pictogram."
)

# ── Palavras de teste (mesma lista do test_nanobana.py para comparação direta) ─
#
# Formato: (slug, descrição em inglês, grupo)
# Ideogram não tem safety_tolerance — emoções sensíveis podem ou não ser geradas.

TEST_WORDS = [
    # Ações
    ("correndo",     "The character is running fast, body leaning forward, legs spread, arms pumping",                              "actions"),
    ("comendo",      "The character is sitting and eating food with a spoon raised to mouth",                                        "actions"),
    ("dormindo",     "The character is lying down sleeping, eyes closed, with ZZZ above the head",                                   "actions"),
    ("pulando",      "The character is jumping in the air, arms raised up, legs bent",                                              "actions"),
    ("abraçando",    "Two characters are hugging each other warmly, arms wrapped around each other",                                 "actions"),
    ("apontando",    "The character is pointing forward with one index finger extended",                                             "actions"),

    # Partes do corpo
    ("nariz",        "Close-up of the character's face, a red circle highlights the nose prominently",                              "body"),
    ("mao",          "The character's hand raised with palm facing forward, fingers spread open",                                    "body"),
    ("joelho",       "The character's leg bent, a red circle marks the knee joint clearly",                                         "body"),
    ("costas",       "The character seen from behind, showing the back view",                                                        "body"),

    # Emoções — seguras
    ("feliz",        "The character with a very happy expression: wide smile, rosy cheeks, bright eyes",                            "feelings"),
    ("surpreso",     "The character with a surprised expression: raised eyebrows, wide eyes, mouth open in O shape",                "feelings"),
    ("animado",      "The character excited and celebrating: both arms raised up, big smile",                                        "feelings"),

    # Emoções — sensíveis (sem safety_tolerance no Ideogram — avaliar se gera)
    ("triste",       "The character with a sad expression: downturned arc mouth, a single teardrop falling down one cheek",         "feelings"),
    ("dor",          "The character showing pain: furrowed brows, eyes tightly shut, grimace mouth (NOT smiling), hand on belly",   "feelings"),
    ("assustado",    "The character with a scared expression: wide open eyes, open mouth, eyebrows raised in fear",                 "feelings"),
    ("bravo",        "The character with an angry expression: furrowed brows angled down, tight frown mouth",                       "feelings"),
    ("envergonhado", "The character embarrassed: large red circles on cheeks, eyes looking away downward, hands near face",         "feelings"),

    # Miscelânea (sem personagem)
    ("agua",         "A simple clear drinking glass filled with blue water. No character. Just the glass icon on white background",  "misc"),
    ("sim",          "A large bold green checkmark tick symbol centered on white background. No character. Simple symbol only",      "misc"),
]

GROUP_LABELS = {
    "actions":  "Ações",
    "body":     "Partes do corpo",
    "feelings": "Emoções",
    "misc":     "Miscelânea",
}

PRICE = {"TURBO": 0.03, "BALANCED": 0.06, "QUALITY": 0.09}

# ── Upload da referência ──────────────────────────────────────────────────────

def upload_reference(force: bool = False) -> str:
    """Faz upload da imagem de referência e cacheia a URL."""
    if not force and REF_CACHE.exists():
        cached = json.loads(REF_CACHE.read_text())
        if isinstance(cached, str) and cached:
            print(f"  Referência em cache ({REF_CACHE})")
            return cached

    fpath = REF_DIR / REF_FILE
    if not fpath.exists():
        print(f"  Erro: referência não encontrada: {fpath}")
        sys.exit(1)

    print(f"  Fazendo upload de {REF_FILE}... ", end="", flush=True)
    url = fal_client.upload(fpath.read_bytes(), "image/png")
    print(f"ok\n    → {url}")

    REF_CACHE.write_text(json.dumps(url, indent=2))
    return url

# ── Geração ───────────────────────────────────────────────────────────────────

def generate(description: str, ref_url: str, speed: str) -> bytes:
    prompt = f"{description}. {STYLE}"
    result = fal_client.subscribe(
        "fal-ai/ideogram/v3",
        arguments={
            "prompt": prompt,
            "reference_image_urls": [ref_url],
            "rendering_speed": speed,
            "style": "GENERAL",
            "aspect_ratio": "1:1",
            "expand_prompt": False,
            "num_images": 1,
        },
    )
    img_url = result["images"][0]["url"]
    with urllib.request.urlopen(img_url, timeout=30) as resp:
        return resp.read()

# ── Runner ────────────────────────────────────────────────────────────────────

def run(words: list, speed: str, force_upload: bool):
    if not FAL_KEY:
        print("Erro: FAL_KEY não definida.")
        print("  export FAL_KEY=sua_chave")
        sys.exit(1)
    os.environ["FAL_KEY"] = FAL_KEY

    out_dir = Path(f"test-output/ideogram")
    out_dir.mkdir(parents=True, exist_ok=True)

    total = len(words)
    cost  = total * PRICE[speed]

    print(f"{'='*60}")
    print(f"  Modelo     : fal-ai/ideogram/v3 ({speed})")
    print(f"  Referência : {REF_FILE} (1 imagem — limitação atual da API)")
    print(f"  Palavras   : {total}")
    print(f"  Custo est. : ~${cost:.2f}")
    print(f"  Saída      : {out_dir}/")
    print(f"{'='*60}\n")

    ref_url = upload_reference(force=force_upload)
    print()

    current_group = None
    success = 0

    for i, (slug, description, group) in enumerate(words, 1):
        if group != current_group:
            current_group = group
            print(f"\n── {GROUP_LABELS.get(group, group)} ──")

        out_file = out_dir / f"{slug}.png"
        if out_file.exists():
            print(f"  [{i:02d}/{total}] {slug:<16} já existe, pulando")
            success += 1
            continue

        print(f"  [{i:02d}/{total}] {slug:<16} gerando... ", end="", flush=True)

        try:
            image_bytes = generate(description, ref_url, speed)
            out_file.write_bytes(image_bytes)
            print("ok")
            success += 1
        except Exception as e:
            err = str(e)
            if "safety" in err.lower() or "policy" in err.lower() or "blocked" in err.lower():
                print(f"BLOQUEADO (sem safety_tolerance no Ideogram)")
            else:
                print(f"ERRO: {err[:80]}")

        if i < total:
            time.sleep(0.5)

    print(f"\n{'='*60}")
    print(f"  {success}/{total} imagens geradas em {out_dir}/")
    print()
    print("  Compare com test-output/nanobana/ e avalie:")
    print("  1. O personagem está consistente entre as imagens?")
    print("  2. As emoções sensíveis (triste, dor) foram geradas?")
    print("  3. O estilo flat/AAC foi mantido?")
    print(f"  4. Custo: ${cost:.2f} (Ideogram TURBO) vs $3.00 (nano-banana)")
    print(f"{'='*60}")

# ── CLI ───────────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description="Teste Ideogram v3 com referência do personagem Pipa",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument(
        "--speed",
        choices=["TURBO", "BALANCED", "QUALITY"],
        default="TURBO",
        help="Velocidade/qualidade de renderização (padrão: TURBO = $0.03/img)",
    )
    parser.add_argument(
        "--word", metavar="SLUG",
        help="Gera apenas uma palavra (ex: --word triste)",
    )
    parser.add_argument(
        "--force-upload", action="store_true",
        help="Refaz upload da referência mesmo se já em cache",
    )
    args = parser.parse_args()

    if args.word:
        words = [w for w in TEST_WORDS if w[0] == args.word]
        if not words:
            slugs = ", ".join(w[0] for w in TEST_WORDS)
            print(f"Palavra '{args.word}' não encontrada. Disponíveis: {slugs}")
            sys.exit(1)
    else:
        words = TEST_WORDS

    run(words, args.speed, args.force_upload)


if __name__ == "__main__":
    main()
