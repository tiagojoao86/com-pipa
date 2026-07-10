#!/usr/bin/env python3
"""
Teste nano banana (Gemini Imagen /edit) com imagens de referência do personagem.

Passa 3 imagens do menino como âncora de estilo e gera 20 pictogramas de teste,
incluindo emoções que o Gemini bloqueia no browser (triste, dor, assustado)
usando safety_tolerance mais alto via API.

Imagens de referência esperadas em:
    personagem/menino/frente.png
    personagem/menino/perfil_dir.png
    personagem/menino/mostra_boca.png

Dependência:
    python3 -m pip install fal-client   (ou: source venv/bin/activate)

Uso:
    export FAL_KEY=sua_chave
    python3 scripts/test_nanobana.py

    # Gerar só uma palavra para teste rápido (~$0.15):
    python3 scripts/test_nanobana.py --word triste

    # Gerar sem reaproveitar uploads anteriores:
    python3 scripts/test_nanobana.py --force-upload

Custo: 20 imagens × $0.15 ≈ $3.00
Resultados em: test-output/nanobana/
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

# ── Imagens de referência ─────────────────────────────────────────────────────

REF_DIR   = Path("personagem/menino")
REF_FILES = ["frente.png", "perfil_dir.png", "mostra_boca.png"]
REF_CACHE = REF_DIR / "ref_urls.json"   # cache das URLs após upload

# ── System prompt (contexto AAC para o modelo) ────────────────────────────────

SYSTEM_PROMPT = (
    "You are generating AAC (Augmentative and Alternative Communication) pictograms "
    "for a tablet app used by children and adults with communication difficulties. "
    "Generate simple, clear, flat 2D educational pictograms. "
    "Strictly maintain the exact character design, proportions, colors and art style "
    "shown in the reference images. White background only."
)

# Sufixo de estilo aplicado a todos os prompts
STYLE = (
    "Keep the exact same character design and flat 2D art style as the reference images. "
    "White background. Bold black outlines. Solid flat colors. "
    "No shadows. No gradients. No text. Centered composition. AAC pictogram."
)

# ── Palavras de teste ─────────────────────────────────────────────────────────
#
# Formato: (slug, descrição em inglês, grupo, safety_tolerance)
#
# safety_tolerance:
#   "4" = padrão (funciona para tudo não-sensível)
#   "5" = moderadamente sensível (bravo, envergonhado)
#   "6" = máximo (triste, dor, assustado — bloqueados no browser)

TEST_WORDS = [
    # Ações
    ("correndo",     "The character is running fast, body leaning forward, legs spread, arms pumping",                               "actions",  "4"),
    ("comendo",      "The character is sitting and eating food with a spoon raised to mouth",                                         "actions",  "4"),
    ("dormindo",     "The character is lying down sleeping, eyes closed, with ZZZ above the head",                                    "actions",  "4"),
    ("pulando",      "The character is jumping in the air, arms raised up, legs bent",                                               "actions",  "4"),
    ("abraçando",    "Two characters are hugging each other warmly, arms wrapped around each other",                                  "actions",  "4"),
    ("apontando",    "The character is pointing forward with one index finger extended",                                              "actions",  "4"),

    # Partes do corpo
    ("nariz",        "Close-up of the character's face, a red circle highlights the nose prominently",                               "body",     "4"),
    ("mao",          "The character's hand raised with palm facing forward, fingers spread open",                                     "body",     "4"),
    ("joelho",       "The character's leg bent, a red circle marks the knee joint clearly",                                          "body",     "4"),
    ("costas",       "The character seen from behind, showing the back view",                                                         "body",     "4"),

    # Emoções — seguras
    ("feliz",        "The character with a very happy expression: wide smile, rosy cheeks, bright eyes",                             "feelings", "4"),
    ("surpreso",     "The character with a surprised expression: raised eyebrows, wide eyes, mouth open in O shape",                 "feelings", "4"),
    ("animado",      "The character excited and celebrating: both arms raised up, big smile",                                         "feelings", "4"),

    # Emoções — sensíveis (bloqueadas no browser, testando safety_tolerance 5 e 6)
    ("triste",       "The character with a sad expression: downturned arc mouth, a single teardrop falling down one cheek",          "feelings", "6"),
    ("dor",          "The character showing pain: furrowed brows, eyes tightly shut, grimace mouth (NOT smiling), hand on belly",    "feelings", "6"),
    ("assustado",    "The character with a scared expression: wide open eyes, open mouth, eyebrows raised in fear",                  "feelings", "6"),
    ("bravo",        "The character with an angry expression: furrowed brows angled down, tight frown mouth",                        "feelings", "5"),
    ("envergonhado", "The character embarrassed: large red circles on cheeks, eyes looking away downward, hands near face",          "feelings", "5"),

    # Miscelânea (sem personagem)
    ("agua",         "A simple clear drinking glass filled with blue water. No character. Just the glass icon on white background",   "misc",     "4"),
    ("sim",          "A large bold green checkmark tick symbol centered on white background. No character. Simple symbol only",       "misc",     "4"),
]

GROUP_LABELS = {
    "actions":  "Ações",
    "body":     "Partes do corpo",
    "feelings": "Emoções",
    "misc":     "Miscelânea",
}

# ── Upload das referências ────────────────────────────────────────────────────

def upload_references(force: bool = False) -> list[str]:
    """Faz upload das 3 imagens de referência e cacheia as URLs."""
    if not force and REF_CACHE.exists():
        cached = json.loads(REF_CACHE.read_text())
        if len(cached) == len(REF_FILES):
            print(f"  Referências em cache ({REF_CACHE})")
            return cached

    print("  Fazendo upload das imagens de referência...")
    urls = []
    for fname in REF_FILES:
        fpath = REF_DIR / fname
        if not fpath.exists():
            print(f"  Erro: referência não encontrada: {fpath}")
            sys.exit(1)
        image_bytes = fpath.read_bytes()
        url = fal_client.upload(image_bytes, "image/png")
        print(f"    {fname} → {url}")
        urls.append(url)

    REF_CACHE.write_text(json.dumps(urls, indent=2))
    return urls

# ── Geração ───────────────────────────────────────────────────────────────────

def generate(description: str, ref_urls: list[str], safety: str) -> bytes:
    prompt = f"{description}. {STYLE}"
    result = fal_client.subscribe(
        "fal-ai/nano-banana-pro/edit",
        arguments={
            "prompt": prompt,
            "system_prompt": SYSTEM_PROMPT,
            "image_urls": ref_urls,
            "aspect_ratio": "1:1",
            "output_format": "png",
            "resolution": "1K",
            "safety_tolerance": safety,
            "num_images": 1,
        },
    )
    img_url = result["images"][0]["url"]
    with urllib.request.urlopen(img_url, timeout=30) as resp:
        return resp.read()

# ── Runner ────────────────────────────────────────────────────────────────────

def run(words: list, force_upload: bool):
    if not FAL_KEY:
        print("Erro: FAL_KEY não definida.")
        print("  export FAL_KEY=sua_chave")
        sys.exit(1)
    os.environ["FAL_KEY"] = FAL_KEY

    out_dir = Path("test-output/nanobana")
    out_dir.mkdir(parents=True, exist_ok=True)

    total = len(words)
    cost  = total * 0.15

    print(f"{'='*60}")
    print(f"  Modelo     : fal-ai/nano-banana-pro/edit (Gemini Imagen)")
    print(f"  Referências: {', '.join(REF_FILES)}")
    print(f"  Palavras   : {total}")
    print(f"  Custo est. : ~${cost:.2f}")
    print(f"  Saída      : {out_dir}/")
    print(f"{'='*60}\n")

    # Upload das referências (uma vez)
    ref_urls = upload_references(force=force_upload)
    print()

    current_group = None
    success = 0

    for i, (slug, description, group, safety) in enumerate(words, 1):
        if group != current_group:
            current_group = group
            print(f"\n── {GROUP_LABELS.get(group, group)} ──")

        out_file = out_dir / f"{slug}.png"
        if out_file.exists():
            print(f"  [{i:02d}/{total}] {slug:<16} já existe, pulando")
            success += 1
            continue

        safety_note = f" [safety={safety}]" if safety != "4" else ""
        print(f"  [{i:02d}/{total}] {slug:<16} gerando{safety_note}... ", end="", flush=True)

        try:
            image_bytes = generate(description, ref_urls, safety)
            out_file.write_bytes(image_bytes)
            print("ok")
            success += 1
        except Exception as e:
            err = str(e)
            # Erro de conteúdo bloqueado — tenta com safety máximo
            if "safety" in err.lower() or "policy" in err.lower() or "blocked" in err.lower():
                print(f"bloqueado (safety={safety}), tentando com 6... ", end="", flush=True)
                try:
                    image_bytes = generate(description, ref_urls, "6")
                    out_file.write_bytes(image_bytes)
                    print("ok com safety=6")
                    success += 1
                except Exception as e2:
                    print(f"BLOQUEADO: {e2}")
            else:
                print(f"ERRO: {err[:80]}")

        if i < total:
            time.sleep(1)

    print(f"\n{'='*60}")
    print(f"  {success}/{total} imagens geradas em {out_dir}/")
    print()
    print("  Avalie:")
    print("  1. O personagem está consistente entre as imagens?")
    print("  2. As emoções sensíveis (triste, dor) foram geradas?")
    print("  3. O estilo flat/AAC foi mantido?")
    print(f"{'='*60}")

# ── CLI ───────────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description="Teste nano banana com referências do personagem Pipa",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument(
        "--word", metavar="SLUG",
        help="Gera apenas uma palavra (ex: --word triste)",
    )
    parser.add_argument(
        "--force-upload", action="store_true",
        help="Refaz upload das referências mesmo se já em cache",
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

    run(words, args.force_upload)


if __name__ == "__main__":
    main()
