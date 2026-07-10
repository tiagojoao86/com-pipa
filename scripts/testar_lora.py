#!/usr/bin/env python3
"""
Testa o LoRA treinado gerando um conjunto de pictogramas de exemplo.

Lê a URL do LoRA de personagem/{menino|menina}/lora_url.txt e gera imagens
usando fal-ai/flux-lora com o trigger word correto.

Uso:
    export FAL_KEY=sua_chave_aqui

    # Testa com os prompts padrão (~$0.50):
    python3 scripts/testar_lora.py --personagem menino
    python3 scripts/testar_lora.py --personagem menina

    # Testa ambos e salva comparação lado a lado:
    python3 scripts/testar_lora.py --personagem menino menina

    # Testa um prompt específico:
    python3 scripts/testar_lora.py --personagem menino --prompt "pipamenino comendo maçã"

    # Passa a URL do LoRA diretamente (sem precisar do arquivo):
    python3 scripts/testar_lora.py --personagem menino --lora-url https://...

Resultados em: test-output/lora/{menino|menina}/
"""

import argparse
import os
import sys
import time
from pathlib import Path

try:
    import fal_client
except ImportError:
    print("Erro: fal-client não instalado.")
    print("  python3 -m pip install fal-client")
    sys.exit(1)

FAL_KEY = os.environ.get("FAL_KEY", "")

# ── Prompts de teste ──────────────────────────────────────────────────────────
# Cobre os principais grupos de pictogramas: ações, emoções, corpo

TEST_PROMPTS = [
    # Ações básicas
    ("correndo",      "{t} running fast, legs spread, arms pumping"),
    ("comendo",       "{t} eating with a spoon, sitting at table"),
    ("dormindo",      "{t} lying down sleeping, eyes closed, ZZZ above"),
    ("pulando",       "{t} jumping in the air, arms raised, happy"),
    ("sentado",       "{t} sitting on a simple chair, side view"),
    ("bebendo",       "{t} drinking from a glass, tilting it up"),
    ("apontando",     "{t} pointing forward with index finger"),
    ("abraçando",     "{t} hugging another {t}, both smiling"),

    # Emoções
    ("feliz",         "{t} very happy expression, big smile, rosy cheeks"),
    ("triste",        "{t} sad expression, downturned mouth, teardrop on cheek"),
    ("bravo",         "{t} angry expression, furrowed brows, frown"),
    ("assustado",     "{t} scared expression, wide eyes, open mouth"),
    ("dor",           "{t} pain expression, eyes shut, grimace, hand on belly"),
    ("envergonhado",  "{t} embarrassed, red cheeks, eyes looking away"),

    # Partes do corpo
    ("nariz",         "{t} face close-up, prominent nose with red circle indicator"),
    ("mao",           "{t} hand raised, palm open, fingers spread"),
    ("joelho",        "{t} leg bent, knee joint circled with red indicator"),
    ("costas",        "{t} seen from behind, back view"),

    # Miscelânea
    ("sim",           "{t} nodding yes, thumbs up gesture, happy"),
    ("nao",           "{t} shaking head no, hand raised, palm forward"),
]

STYLE_SUFFIX = (
    "simple flat AAC pictogram style, bold black outlines, "
    "solid flat colors, white background, 2D flat illustration, "
    "no shadows, no gradients, centered composition"
)

# ── Geração via fal-ai/flux-lora ──────────────────────────────────────────────

def generate_with_lora(prompt: str, lora_url: str) -> bytes:
    import urllib.request
    result = fal_client.run(
        "fal-ai/flux-lora",
        arguments={
            "prompt": f"{prompt}, {STYLE_SUFFIX}",
            "loras": [{"path": lora_url, "scale": 1.0}],
            "image_size": "square_hd",
            "num_inference_steps": 28,
            "guidance_scale": 3.5,
            "num_images": 1,
            "output_format": "png",
            "enable_safety_checker": True,
        },
    )
    img_url = result["images"][0]["url"]
    with urllib.request.urlopen(img_url, timeout=30) as resp:
        return resp.read()

# ── Runner ────────────────────────────────────────────────────────────────────

def run_one(personagem: str, lora_url: str, custom_prompt: str | None):
    trigger = f"pipa{personagem}"
    out_dir = Path(f"test-output/lora/{personagem}")
    out_dir.mkdir(parents=True, exist_ok=True)

    if custom_prompt:
        prompts = [("custom", custom_prompt)]
    else:
        prompts = [
            (slug, template.format(t=trigger))
            for slug, template in TEST_PROMPTS
        ]

    total = len(prompts)
    cost  = total * 0.025
    print(f"\n  Personagem : {personagem} (trigger: {trigger})")
    print(f"  LoRA       : {lora_url[:60]}...")
    print(f"  Imagens    : {total} (~${cost:.2f})")
    print(f"  Saída      : {out_dir}/\n")

    success = 0
    for i, (slug, prompt) in enumerate(prompts, 1):
        out_file = out_dir / f"{slug}.png"
        if out_file.exists():
            print(f"  [{i:02d}/{total}] {slug:<16} já existe, pulando")
            success += 1
            continue

        print(f"  [{i:02d}/{total}] {slug:<16} gerando... ", end="", flush=True)
        try:
            image_bytes = generate_with_lora(prompt, lora_url)
            out_file.write_bytes(image_bytes)
            print("ok")
            success += 1
        except urllib.error.HTTPError as e:
            body = e.read().decode(errors="replace")
            print(f"ERRO HTTP {e.code}: {body[:100]}")
        except Exception as e:
            print(f"ERRO: {e}")

        if i < total:
            time.sleep(1)

    print(f"\n  {success}/{total} imagens geradas em {out_dir}/")
    return success

def load_lora_url(personagem: str, explicit_url: str | None) -> str:
    if explicit_url:
        return explicit_url

    candidates = [
        Path(f"personagem/{personagem}/lora_url.txt"),
        Path(f"personagem/lora_{personagem}.txt"),
    ]
    for f in candidates:
        if f.exists():
            url = f.read_text(encoding="utf-8").strip()
            if url:
                return url

    print(f"Erro: URL do LoRA não encontrada para '{personagem}'.")
    print(f"Esperado em: {candidates[0]}")
    print(f"Ou passe diretamente: --lora-url https://...")
    sys.exit(1)

# ── CLI ───────────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description="Testa LoRA do personagem Pipa",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument(
        "--personagem",
        nargs="+",
        choices=["menino", "menina"],
        required=True,
        help="Qual(is) personagem(ns) testar",
    )
    parser.add_argument(
        "--lora-url",
        help="URL do LoRA (sobrepõe o arquivo lora_url.txt)",
    )
    parser.add_argument(
        "--prompt",
        help="Prompt customizado (gera apenas essa imagem)",
    )
    args = parser.parse_args()

    if not FAL_KEY:
        print("Erro: variável FAL_KEY não definida.")
        print("  export FAL_KEY=sua_chave_aqui")
        sys.exit(1)

    os.environ["FAL_KEY"] = FAL_KEY

    if len(args.personagem) > 1 and args.lora_url:
        print("Erro: --lora-url só pode ser usado com um personagem por vez.")
        sys.exit(1)

    total_imgs  = len(TEST_PROMPTS) if not args.prompt else 1
    total_chars = len(args.personagem)
    print(f"{'='*60}")
    print(f"  Modelo  : fal-ai/flux-lora (Flux Dev + LoRA)")
    print(f"  Total   : {total_chars} personagem(ns) × {total_imgs} imagem(ns)")
    print(f"  Custo   : ~${total_chars * total_imgs * 0.025:.2f}")
    print(f"{'='*60}")

    for personagem in args.personagem:
        lora_url = load_lora_url(personagem, args.lora_url if total_chars == 1 else None)
        run_one(personagem, lora_url, args.prompt)

    print(f"\n{'='*60}")
    print(f"  Teste concluído. Verifique test-output/lora/")
    print(f"  Avalie:")
    print(f"    1. O personagem é consistente entre as imagens?")
    print(f"    2. As ações/emoções estão corretas?")
    print(f"    3. O estilo flat/AAC foi mantido?")
    print(f"  Se precisar retreinar: --steps 1500 no treinar_lora.py")
    print(f"{'='*60}")


if __name__ == "__main__":
    main()
