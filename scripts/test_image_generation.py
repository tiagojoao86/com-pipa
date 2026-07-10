#!/usr/bin/env python3
"""
Teste comparativo de modelos de geração de imagem para o banco de pictogramas CAA.
Gera as mesmas 30 palavras em cada modelo para comparação visual de qualidade.

Uso:
    # Pollinations AI — gratuito, sem chave (1 req/15s)
    python3 scripts/test_image_generation.py --model pollinations

    # Pollinations AI com conta gratuita (1 req/5s, sem watermark)
    # Registre-se em https://auth.pollinations.ai e exporte o token:
    export POLLINATIONS_TOKEN=seu_token
    python3 scripts/test_image_generation.py --model pollinations

    # fal.ai Flux Schnell (~$0.09 o teste) ou Flux Dev (~$0.75)
    export FAL_KEY=sua_chave_aqui
    python3 scripts/test_image_generation.py --model schnell
    python3 scripts/test_image_generation.py --model dev

    # Rodar todos de uma vez
    python3 scripts/test_image_generation.py --model all

Chaves de API:
    Pollinations: https://auth.pollinations.ai  (gratuito)
    fal.ai:       https://fal.ai/dashboard/keys (pago)

Resultados em:
    test-output/pollinations/
    test-output/schnell/
    test-output/dev/
"""

import argparse
import json
import os
import time
import urllib.request
import urllib.error
import urllib.parse
from pathlib import Path

POLLINATIONS_TOKEN = os.environ.get("POLLINATIONS_TOKEN", "")
FAL_KEY = os.environ.get("FAL_KEY", "")

PROMPT_TEMPLATE = (
    "Simple flat AAC communication pictogram of {description}, "
    "bold black outlines, solid flat colors, white background, "
    "centered composition, clear and unambiguous symbolic illustration, "
    "no text, no shadows, no gradients, 2D flat vector style, "
    "simple cartoon, clean design"
)

# 30 palavras cobrindo diferentes categorias e graus de dificuldade
TEST_WORDS = [
    # Objetos simples
    ("casa",       "a house"),
    ("carro",      "a car"),
    ("arvore",     "a tree"),
    ("copo",       "a drinking cup"),
    ("livro",      "a book"),
    # Ações (requer figura humana)
    ("comer",      "a person eating food with a fork"),
    ("dormir",     "a person sleeping in a bed"),
    ("correr",     "a person running"),
    ("brincar",    "a child playing with a ball"),
    ("estudar",    "a person reading a book at a desk"),
    # Sentimentos (expressão facial)
    ("feliz",      "a happy smiling face"),
    ("triste",     "a sad face with a frown"),
    ("raiva",      "an angry face"),
    ("medo",       "a scared face"),
    ("surpresa",   "a surprised face with wide eyes"),
    # Partes do corpo
    ("mao",        "a human hand"),
    ("olho",       "a human eye"),
    ("boca",       "a human mouth"),
    ("nariz",      "a human nose"),
    ("pe",         "a human foot"),
    # Adjetivos/conceitos abstratos (mais difícil)
    ("grande",     "a very large object next to a tiny small object showing size contrast"),
    ("pequeno",    "a tiny small object next to a large object showing size contrast"),
    ("quente",     "a hot object with heat waves and steam"),
    ("frio",       "a cold object with snowflakes and ice"),
    ("rapido",     "a figure moving fast with motion speed lines"),
    # Natureza e ambiente
    ("agua",       "a glass of clear water with water drops"),
    ("sol",        "a bright yellow sun with rays"),
    ("cachorro",   "a friendly dog"),
    ("medico",     "a doctor wearing a white coat with a stethoscope"),
    ("escola",     "a school building"),
]


# ── Pollinations AI ───────────────────────────────────────────────────────────

def generate_pollinations(prompt: str) -> bytes:
    params = {
        "model":  "flux",
        "width":  "1024",
        "height": "1024",
        "seed":   "42",       # seed fixo garante reprodutibilidade
        "nologo": "true",
    }
    if POLLINATIONS_TOKEN:
        params["token"] = POLLINATIONS_TOKEN

    encoded_prompt = urllib.parse.quote(prompt)
    query = urllib.parse.urlencode(params)
    url = f"https://image.pollinations.ai/prompt/{encoded_prompt}?{query}"

    headers = {}
    if POLLINATIONS_TOKEN:
        headers["Authorization"] = f"Bearer {POLLINATIONS_TOKEN}"

    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=120) as resp:
        return resp.read()


# ── fal.ai (Flux) ─────────────────────────────────────────────────────────────

def generate_flux(prompt: str, endpoint: str, params: dict) -> bytes:
    payload = {
        "prompt": prompt,
        "image_size": "square_hd",
        "num_images": 1,
        "output_format": "png",
        **params,
    }
    data = json.dumps(payload).encode()
    req = urllib.request.Request(
        endpoint,
        data=data,
        headers={
            "Authorization": f"Key {FAL_KEY}",
            "Content-Type": "application/json",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=90) as resp:
        result = json.loads(resp.read())

    img_url = result["images"][0]["url"]
    with urllib.request.urlopen(img_url, timeout=30) as resp:
        return resp.read()


# ── Configuração dos modelos ──────────────────────────────────────────────────

def _pollinations_delay():
    # Com token: 5s entre req. Sem token (anônimo): 15s
    return 5.5 if POLLINATIONS_TOKEN else 16.0

MODELS = {
    "pollinations": {
        "label": "Pollinations AI — Flux (gratuito)",
        "cost_usd": 0.0,
        "delay_s": _pollinations_delay,   # função pois depende do token
        "env_var": None,
        "generate": lambda prompt: generate_pollinations(prompt),
    },
    "schnell": {
        "label": "Flux Schnell (fal.ai)",
        "cost_usd": 0.003,
        "delay_s": 1.5,
        "env_var": "FAL_KEY",
        "generate": lambda prompt: generate_flux(
            prompt,
            "https://fal.run/fal-ai/flux/schnell",
            {"num_inference_steps": 4, "guidance_scale": 3.5},
        ),
    },
    "dev": {
        "label": "Flux Dev (fal.ai)",
        "cost_usd": 0.025,
        "delay_s": 1.5,
        "env_var": "FAL_KEY",
        "generate": lambda prompt: generate_flux(
            prompt,
            "https://fal.run/fal-ai/flux/dev",
            {"num_inference_steps": 28, "guidance_scale": 3.5},
        ),
    },
}


# ── Runner ────────────────────────────────────────────────────────────────────

def run_test(model_name: str):
    cfg = MODELS[model_name]

    if cfg["env_var"] and not os.environ.get(cfg["env_var"], ""):
        print(f"Erro: variável {cfg['env_var']} não definida.")
        return

    out_dir = Path(f"test-output/{model_name}")
    out_dir.mkdir(parents=True, exist_ok=True)

    delay = cfg["delay_s"]() if callable(cfg["delay_s"]) else cfg["delay_s"]
    total_cost = len(TEST_WORDS) * cfg["cost_usd"]
    cost_str = f"${total_cost:.2f}" if total_cost > 0 else "gratuito"
    tempo_min = (len(TEST_WORDS) * delay) / 60

    print(f"\n{'='*55}")
    print(f"Modelo : {cfg['label']}")
    print(f"Custo  : {cost_str}")
    print(f"Tempo  : ~{tempo_min:.1f} minutos")
    if model_name == "pollinations":
        if POLLINATIONS_TOKEN:
            print(f"Token  : definido (5s entre requests)")
        else:
            print(f"Token  : não definido (15s entre requests, pode ter watermark)")
    print(f"Saída  : {out_dir}/")
    print(f"{'='*55}")

    success = 0
    for i, (word_pt, description) in enumerate(TEST_WORDS, 1):
        out_file = out_dir / f"{word_pt}.png"
        if out_file.exists():
            print(f"  [{i:02d}/{len(TEST_WORDS)}] {word_pt:<12} já existe, pulando")
            success += 1
            continue

        prompt = PROMPT_TEMPLATE.format(description=description)
        print(f"  [{i:02d}/{len(TEST_WORDS)}] {word_pt:<12} ...", end=" ", flush=True)

        try:
            image_bytes = cfg["generate"](prompt)
            out_file.write_bytes(image_bytes)
            print("ok")
            success += 1
        except urllib.error.HTTPError as e:
            body = e.read().decode(errors="replace")
            print(f"ERRO HTTP {e.code}: {body[:150]}")
        except Exception as e:
            print(f"ERRO: {e}")

        if i < len(TEST_WORDS):
            time.sleep(delay)

    print(f"\n  {success}/{len(TEST_WORDS)} imagens geradas.")


# ── CLI ───────────────────────────────────────────────────────────────────────

def main():
    model_choices = list(MODELS.keys()) + ["all"]
    parser = argparse.ArgumentParser(description="Teste de geração de pictogramas CAA")
    parser.add_argument(
        "--model",
        choices=model_choices,
        default="pollinations",
        help=f"Modelo a testar (padrão: pollinations). Opções: {', '.join(model_choices)}",
    )
    args = parser.parse_args()

    models_to_run = list(MODELS.keys()) if args.model == "all" else [args.model]

    total_cost = sum(len(TEST_WORDS) * MODELS[m]["cost_usd"] for m in models_to_run)
    print(f"Custo total estimado: {'gratuito' if total_cost == 0 else f'${total_cost:.2f}'}")

    for model_name in models_to_run:
        run_test(model_name)

    print("\nPronto! Resultados em:")
    for model_name in models_to_run:
        print(f"  test-output/{model_name}/")


if __name__ == "__main__":
    main()
