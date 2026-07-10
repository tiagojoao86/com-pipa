#!/usr/bin/env python3
"""
Teste v3 — Flux Dev + personagem Pipa para consistência de estilo.

Mudanças em relação ao v2:
  - Flux Dev (28 passos) em vez de Schnell (4 passos): segue instrução muito melhor
  - Personagem "Pipa" definido com precisão em todo prompt com figura humana
  - Prompts revisados para os piores casos do v2
  - Transparência removida desta fase — foco em qualidade/consistência primeiro
  - Flag --style-test: gera cada palavra 3× para avaliar variação de estilo

Personagem Pipa:
  Cabeça circular, olhos pontinhos, boca curva simples,
  corpo oval teal, membros rechonchudos, mãos de luva com 3 dedos,
  contorno preto uniforme, cores sólidas planas, sem sombras.

Uso:
    export FAL_KEY=sua_chave_aqui

    # Gera os 15 casos de teste:
    python3 scripts/test_v3.py

    # Gera cada palavra 3x para avaliar consistência de estilo (~$1.12):
    python3 scripts/test_v3.py --style-test

Custo:
    Normal   : 15 × $0.025 ≈ $0.37
    Style-test: 15 × 3 × $0.025 ≈ $1.12

Resultados em: test-output/v3/
"""

import argparse
import json
import os
import sys
import time
import urllib.request
import urllib.error
from pathlib import Path

FAL_KEY = os.environ.get("FAL_KEY", "")

# ── Definição do personagem Pipa ──────────────────────────────────────────────

# Bloco inserido em todo prompt que contém um personagem.
# Descrito com precisão para funcionar como âncora de estilo.
PIPA = (
    "Pipa character style: round circular head with light peach skin tone, "
    "two small filled black circle eyes, simple single curved line for mouth, "
    "round oval body in solid teal color, short stubby rounded arms and legs, "
    "small mitten-like hands with 2-3 short lines indicating fingers, "
    "bold uniform black outlines on all elements, "
    "solid flat colors with absolutely no shading or gradients"
)

# Sufixo de estilo aplicado a todos os prompts
STYLE = (
    "white background, centered composition, 2D flat illustration, "
    "simple educational AAC pictogram, no shadows, no gradients, "
    "no photorealism, no textures, no complex details"
)

# ── Palavras de teste ─────────────────────────────────────────────────────────
#
# Formato: (slug, description, grupo)
# Nos descrições que incluem "Pipa", o PIPA style block é anexado automaticamente.
# Para objetos/símbolos sem personagem, não mencionar Pipa.

TEST_WORDS = [
    # ── Falhas graves do v2 ─────────────────────────────────────────────────

    ("mao",
     "Pipa character's right hand with 5 distinct spread fingers, "
     "palm facing the viewer, all five fingers clearly separated and visible, "
     "fingers roughly the same size",
     "body"),

    ("triste",
     "Pipa character with sad expression: downturned arc mouth, "
     "a single large teardrop shape falling down the left cheek from the eye, "
     "drooping heavy eyelids",
     "feelings"),

    ("braco",
     "Pipa character with one arm raised and extended upward to the side, "
     "the raised arm is a simple rounded cylinder clearly visible, "
     "other arm rests at body side",
     "body"),

    ("correr",
     "Pipa character running: body leaning forward at angle, "
     "left leg stepped far forward with foot pointing right, "
     "right leg pushed far back, both arms bent and pumping, "
     "motion lines behind figure",
     "actions"),

    ("costas",
     "Pipa character seen from behind: round head showing from the back, "
     "oval teal body back view, two arms hanging at sides, "
     "legs visible below body, back view perspective",
     "body"),

    ("cotovelo",
     "Pipa character showing one arm bent sharply at a 90-degree angle, "
     "the elbow joint is prominently visible as a pointed bump on the outside of the bend, "
     "a small red circle drawn around the elbow joint to highlight it",
     "body"),

    ("dor",
     "Pipa character showing pain: eyebrows deeply furrowed and angled down, "
     "eyes tightly shut, mouth in a downturned grimace (NOT smiling), "
     "one hand pressed against belly, "
     "a red jagged starburst pain symbol near the painful area",
     "misc"),

    ("envergonhado",
     "Pipa character embarrassed: two large bright red circular blush marks on cheeks, "
     "eyes looking downward away from viewer, "
     "both hands raised covering the lower half of the face, "
     "mouth slightly wavy showing discomfort",
     "feelings"),

    ("mais",
     "a large bold green plus sign (+) centered on white background, "
     "thick uniform straight lines forming the plus, "
     "simple mathematical symbol, no character, no decorations",
     "misc"),

    ("nariz",
     "Pipa character face in close-up filling the frame, "
     "round head with a prominent simple triangle or button nose "
     "centered on the face between the eyes, "
     "nose is the most visually prominent feature",
     "body"),

    # ── Sucessos do v2 — verificar que não regrediram ───────────────────────

    ("abracar",
     "two Pipa characters standing side by side hugging, "
     "arms of each character wrapped around the other's body, "
     "both facing the viewer, both with happy arc smiles",
     "actions"),

    ("dedo",
     "Pipa character hand with index finger pointing straight up, "
     "the other four fingers curled down into the palm, "
     "clear single upward-pointing finger",
     "body"),

    ("agua",
     "a clear drinking glass filled with clean blue water, "
     "simple 2D flat icon, water visible inside glass, "
     "no character, centered on white background",
     "misc"),

    # ── Novos casos críticos ─────────────────────────────────────────────────

    ("feliz",
     "Pipa character with very happy expression: "
     "wide large arc smile, two rosy pink circular blush marks on cheeks, "
     "bright open eyes, both arms slightly raised outward in a joyful pose",
     "feelings"),

    ("sentar",
     "Pipa character sitting on a simple rectangular chair, "
     "side view (profile), legs bent at 90 degrees resting on chair seat, "
     "body upright, arms resting on lap, "
     "chair clearly visible below and behind the character",
     "actions"),
]

GROUP_LABELS = {
    "body":     "Partes do corpo",
    "feelings": "Sentimentos",
    "actions":  "Ações",
    "misc":     "Miscelânea",
}

# ── Geração de prompts ────────────────────────────────────────────────────────

def build_prompt(description: str) -> str:
    if "Pipa" in description:
        return f"AAC pictogram: {description}. {PIPA}. {STYLE}"
    else:
        return f"AAC pictogram: {description}. {STYLE}"

# ── Geração via fal.ai Flux Dev ───────────────────────────────────────────────

def generate_dev(prompt: str) -> bytes:
    payload = {
        "prompt": prompt,
        "image_size": "square_hd",
        "num_images": 1,
        "output_format": "png",
        "num_inference_steps": 28,
        "guidance_scale": 3.5,
        "enable_safety_checker": True,
    }
    data = json.dumps(payload).encode()
    req = urllib.request.Request(
        "https://fal.run/fal-ai/flux/dev",
        data=data,
        headers={
            "Authorization": f"Key {FAL_KEY}",
            "Content-Type": "application/json",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=120) as resp:
        result = json.loads(resp.read())

    img_url = result["images"][0]["url"]
    with urllib.request.urlopen(img_url, timeout=30) as resp:
        return resp.read()

# ── Runner ────────────────────────────────────────────────────────────────────

def run(words: list, style_test: bool):
    if not FAL_KEY:
        print("Erro: variável FAL_KEY não definida.")
        print("  export FAL_KEY=sua_chave_aqui")
        sys.exit(1)

    repeat   = 3 if style_test else 1
    out_dir  = Path("test-output/v3")
    out_dir.mkdir(parents=True, exist_ok=True)

    total     = len(words)
    img_count = total * repeat
    cost      = img_count * 0.025

    print(f"{'='*60}")
    print(f"  Modelo     : Flux Dev — 28 passos (fal.ai)")
    print(f"  Personagem : Pipa (âncora de estilo em todo prompt com figura)")
    print(f"  Palavras   : {total}  ×  {repeat} repetição{'' if repeat == 1 else 'ões'} = {img_count} imagens")
    print(f"  Custo est. : ~${cost:.2f}")
    print(f"  Tempo est. : ~{img_count * 4 / 60:.0f}–{img_count * 6 / 60:.0f} minutos")
    print(f"  Saída      : {out_dir}/")
    print(f"{'='*60}")
    if style_test:
        print("  Modo style-test: gerando 3 variações por palavra.")
        print("  Compare {word}_01/02/03 para avaliar consistência.\n")
    else:
        print()

    current_group = None
    success = 0
    img_num = 0

    for word_pt, description, group in words:
        if group != current_group:
            current_group = group
            print(f"\n── {GROUP_LABELS.get(group, group)} ──")

        prompt = build_prompt(description)

        for rep in range(1, repeat + 1):
            img_num += 1
            suffix   = f"_{rep:02d}" if style_test else ""
            out_file = out_dir / f"{word_pt}{suffix}.png"

            if out_file.exists():
                print(f"  [{img_num:02d}/{img_count}] {word_pt}{suffix:<16} já existe, pulando")
                success += 1
                continue

            print(f"  [{img_num:02d}/{img_count}] {word_pt}{suffix:<16} gerando... ", end="", flush=True)

            try:
                image_bytes = generate_dev(prompt)
                out_file.write_bytes(image_bytes)
                print("ok")
                success += 1
            except urllib.error.HTTPError as e:
                body = e.read().decode(errors="replace")
                print(f"ERRO HTTP {e.code}: {body[:100]}")
            except Exception as e:
                print(f"ERRO: {e}")

            if img_num < img_count:
                time.sleep(1)

    print(f"\n{'='*60}")
    print(f"  {success}/{img_count} imagens geradas.")
    print(f"  Saída: {out_dir}/")
    print(f"{'='*60}")

# ── CLI ───────────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description="Teste v3: Flux Dev + personagem Pipa",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument(
        "--style-test",
        action="store_true",
        help="Gera cada palavra 3× para avaliar consistência de estilo (~$1.12)",
    )
    parser.add_argument(
        "--word",
        metavar="SLUG",
        help="Gera apenas uma palavra específica (ex: --word nariz)",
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

    run(words, args.style_test)


if __name__ == "__main__":
    main()
