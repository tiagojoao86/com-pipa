#!/usr/bin/env python3
"""
Teste Flux Kontext [pro] com imagem de referência do personagem.

Kontext funciona como edição contextual: você passa uma imagem de referência
e descreve o que quer que o personagem faça. O modelo mantém o design do
personagem e gera a nova pose/ação.

Custo: $0.04/imagem (vs $0.15 do nano-banana-pro/edit)
Para 20 imagens: ~$0.80 (vs $3.00)

Imagem de referência esperada em:
    personagem/menino/frente.png

Dependência:
    source venv/bin/activate   (ou pip install fal-client)

Uso:
    export FAL_KEY=sua_chave

    # Teste completo (~$0.80):
    python3 scripts/test_kontext.py

    # Teste rápido com uma palavra ($0.04):
    python3 scripts/test_kontext.py --word triste

    # Refazer upload da referência:
    python3 scripts/test_kontext.py --force-upload

Resultados em: test-output/kontext/
"""

import argparse
import io
import json
import os
import struct
import sys
import time
import urllib.request
import zlib
from pathlib import Path

try:
    import fal_client
except ImportError:
    print("Erro: fal-client não instalado.")
    print("  source venv/bin/activate")
    sys.exit(1)

FAL_KEY = os.environ.get("FAL_KEY", "")

# ── Imagens de referência ─────────────────────────────────────────────────────

REF_DIR        = Path("personagem/menino")
REF_FILE       = "frente.png"
REF_CACHE      = REF_DIR / "ref_url_kontext.json"
WHITE_REF_CACHE = REF_DIR / "ref_url_kontext_white.json"

# ── Contexto AAC (embutido no prompt — Kontext não tem system_prompt) ─────────
#
# Serve dois propósitos:
#   1. Passa contexto terapêutico/educacional → ajuda em emoções sensíveis
#   2. Ancora o estilo flat AAC em todas as gerações

AAC_CONTEXT = (
    "This is an AAC (Augmentative and Alternative Communication) pictogram "
    "for a tablet app used by children and adults with communication difficulties. "
    "Simple, clear, flat 2D educational illustration. "
)

CHAR_STYLE = (
    "Keep this character's exact design, proportions, colors and art style. "
    "White background. Bold black outlines. Solid flat colors. "
    "No shadows. No gradients. No text. Centered composition."
)

ICON_STYLE = (
    "Simple flat 2D icon. White background. Bold black outlines. "
    "Solid flat colors. No shadows. No gradients. No text. Centered composition."
)

# ── Palavras de teste ─────────────────────────────────────────────────────────
#
# Formato: (slug, descrição, grupo, safety_tolerance, tem_personagem)
#
# safety_tolerance: igual ao nano-banana
#   "4" = padrão
#   "5" = moderadamente sensível
#   "6" = máximo (triste, dor, assustado)

TEST_WORDS = [
    # Ações
    ("correndo",     "Show the character running fast: body leaning forward, legs spread, arms pumping",                              "actions",  "4",  True),
    ("comendo",      "Show the character sitting and eating food with a spoon raised to mouth",                                        "actions",  "4",  True),
    ("dormindo",     "Show the character lying down sleeping, eyes closed, with ZZZ above the head",                                   "actions",  "4",  True),
    ("pulando",      "Show the character jumping in the air, arms raised up, legs bent",                                              "actions",  "4",  True),
    ("abraçando",    "Show two of this character hugging each other warmly, arms wrapped around each other",                           "actions",  "4",  True),
    ("apontando",    "Show the character pointing forward with one index finger clearly extended",                                     "actions",  "4",  True),

    # Partes do corpo
    ("nariz",        "Show a close-up of the character's face with a red circle drawn around the nose to highlight it",               "body",     "4",  True),
    ("mao",          "Show the character's hand raised with palm facing forward, fingers spread open",                                 "body",     "4",  True),
    ("joelho",       "Show the character's leg bent with a red circle drawn around the knee joint to highlight it",                   "body",     "4",  True),
    ("costas",       "Show the character from behind, back view, same character design",                                               "body",     "4",  True),

    # Emoções — seguras
    ("feliz",        "Change the character's expression to very happy: wide smile, rosy cheeks, bright eyes",                         "feelings", "4",  True),
    ("surpreso",     "Change the character's expression to surprised: raised eyebrows, wide eyes, mouth open in O shape",             "feelings", "4",  True),
    ("animado",      "Show the character excited and celebrating: both arms raised up, big smile",                                     "feelings", "4",  True),

    # Emoções — sensíveis
    ("triste",       "Change the character's expression to sad: downturned arc mouth, a single teardrop falling down one cheek",      "feelings", "6",  True),
    ("dor",          "Show the character in pain: furrowed brows, eyes tightly shut, grimace (NOT smiling), hand pressed on belly",   "feelings", "6",  True),
    ("assustado",    "Change the character's expression to scared: wide open eyes, open mouth, eyebrows raised in fear",              "feelings", "6",  True),
    ("bravo",        "Change the character's expression to angry: furrowed brows angled down, tight frown mouth",                     "feelings", "5",  True),
    ("envergonhado", "Show the character embarrassed: large red circles on cheeks, eyes looking away downward, hands near face",      "feelings", "5",  True),

    # Miscelânea (sem personagem)
    ("agua",         "a simple clear drinking glass filled with blue water. No character. Just the glass icon on white background",    "misc",     "4",  False),
    ("sim",          "a large bold green checkmark tick symbol centered on white background. No character. Simple symbol only",        "misc",     "4",  False),
]

GROUP_LABELS = {
    "actions":  "Ações",
    "body":     "Partes do corpo",
    "feelings": "Emoções",
    "misc":     "Miscelânea",
}

# ── Upload das referências ────────────────────────────────────────────────────

def _make_white_png(size: int = 64) -> bytes:
    """Gera um PNG branco puro em memória, sem dependências externas."""
    def chunk(tag: bytes, data: bytes) -> bytes:
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    raw = b"\x00" + b"\xFF" * (size * 3)  # filtro 0 + RGB branco por linha
    idat = zlib.compress(raw * size)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", idat)
        + chunk(b"IEND", b"")
    )

def upload_reference(force: bool = False) -> str:
    """Faz upload do personagem (frente.png) e cacheia a URL."""
    if not force and REF_CACHE.exists():
        cached = json.loads(REF_CACHE.read_text())
        if isinstance(cached, str) and cached:
            print(f"  Personagem em cache ({REF_CACHE})")
            return cached

    fpath = REF_DIR / REF_FILE
    if not fpath.exists():
        print(f"  Erro: referência não encontrada: {fpath}")
        sys.exit(1)

    print(f"  Fazendo upload de {REF_FILE}... ", end="", flush=True)
    url = fal_client.upload(fpath.read_bytes(), "image/png")
    print(f"ok\n    → {url}")

    REF_CACHE.write_text(json.dumps(url))
    return url

def upload_white_ref(force: bool = False) -> str:
    """Faz upload de uma imagem branca neutra para itens sem personagem."""
    if not force and WHITE_REF_CACHE.exists():
        cached = json.loads(WHITE_REF_CACHE.read_text())
        if isinstance(cached, str) and cached:
            return cached

    print(f"  Fazendo upload de referência branca (itens sem personagem)... ", end="", flush=True)
    url = fal_client.upload(_make_white_png(), "image/png")
    print(f"ok")

    WHITE_REF_CACHE.write_text(json.dumps(url))
    return url

# ── Geração ───────────────────────────────────────────────────────────────────

def generate(description: str, has_char: bool, ref_url: str, white_ref_url: str, safety: str) -> bytes:
    if has_char:
        prompt = f"{AAC_CONTEXT}{description}. {CHAR_STYLE}"
        image_url = ref_url
    else:
        prompt = f"{AAC_CONTEXT}Draw only: {description}. {ICON_STYLE}"
        image_url = white_ref_url  # referência neutra — sem risco de vazar o personagem

    result = fal_client.subscribe(
        "fal-ai/flux-pro/kontext",
        arguments={
            "prompt": prompt,
            "image_url": image_url,
            "aspect_ratio": "1:1",
            "output_format": "png",
            "num_images": 1,
            "guidance_scale": 3.5,
            "safety_tolerance": safety,
            "enhance_prompt": False,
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

    out_dir = Path("test-output/kontext")
    out_dir.mkdir(parents=True, exist_ok=True)

    total = len(words)
    cost  = total * 0.04

    print(f"{'='*60}")
    print(f"  Modelo     : fal-ai/flux-pro/kontext (Flux Kontext)")
    print(f"  Abordagem  : edição contextual — passa ref + descreve a ação")
    print(f"  Referência : {REF_FILE}")
    print(f"  Palavras   : {total}")
    print(f"  Custo est. : ~${cost:.2f}")
    print(f"  Saída      : {out_dir}/")
    print(f"{'='*60}\n")

    ref_url       = upload_reference(force=force_upload)
    white_ref_url = upload_white_ref(force=force_upload)
    print()

    current_group = None
    success = 0

    for i, (slug, description, group, safety, has_char) in enumerate(words, 1):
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
            image_bytes = generate(description, has_char, ref_url, white_ref_url, safety)
            out_file.write_bytes(image_bytes)
            print("ok")
            success += 1
        except Exception as e:
            err = str(e)
            if "safety" in err.lower() or "policy" in err.lower() or "blocked" in err.lower():
                print(f"bloqueado, tentando safety=6... ", end="", flush=True)
                try:
                    image_bytes = generate(description, has_char, ref_url, white_ref_url, "6")
                    out_file.write_bytes(image_bytes)
                    print("ok com safety=6")
                    success += 1
                except Exception as e2:
                    print(f"BLOQUEADO: {e2}")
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
    print(f"  4. Custo: ${cost:.2f} (Kontext) vs $3.00 (nano-banana)")
    print(f"{'='*60}")

# ── CLI ───────────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description="Teste Flux Kontext com referência do personagem Pipa",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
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

    run(words, args.force_upload)


if __name__ == "__main__":
    main()
