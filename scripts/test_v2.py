#!/usr/bin/env python3
"""
Teste v2 — prompts aprimorados para partes do corpo + transparência via fal.ai.

Mudanças em relação ao test_image_generation.py:
  - Somente Flux Schnell (modelo escolhido)
  - 50 palavras cobrindo 4 grupos: partes do corpo (20), sentimentos (10),
    ações (10), miscelânea (10)
  - Partes do corpo: prompts com contexto de face/corpo em vez de parte isolada
  - Transparência: remoção de fundo via fal-ai/imageutils/rembg (sem dependências locais)

Uso:
    export FAL_KEY=sua_chave_aqui
    python3 scripts/test_v2.py

    # Pular remoção de fundo (apenas gera com fundo branco):
    python3 scripts/test_v2.py --skip-transparency

    # Gerar apenas um grupo específico:
    python3 scripts/test_v2.py --group body
    python3 scripts/test_v2.py --group feelings
    python3 scripts/test_v2.py --group actions
    python3 scripts/test_v2.py --group misc

Custo estimado: 50 × $0.003 (Schnell) + rembg (gratuito no plano fal.ai) ≈ $0.15

Resultados em:
    test-output/v2/original/      ← PNG com fundo branco
    test-output/v2/transparent/   ← PNG com canal alpha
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

# ── Prompt base ───────────────────────────────────────────────────────────────

PROMPT_BASE = (
    "Simple flat AAC communication pictogram of {description}, "
    "bold black outlines, solid flat colors, white background, "
    "centered composition, clear and unambiguous symbolic illustration, "
    "no text, no shadows, no gradients, 2D flat vector style, "
    "simple cartoon, clean design"
)

# Variante para partes do corpo: enfatiza contexto e clareza da parte
PROMPT_BODY = (
    "Simple flat AAC communication pictogram, {description}, "
    "bold black outlines on the highlighted part, solid flat colors, white background, "
    "clear and unambiguous symbolic illustration, "
    "no text, no shadows, no gradients, 2D flat vector style, "
    "simple cartoon, clean design, educational icon"
)

# ── Palavras de teste ─────────────────────────────────────────────────────────

# Grupo A — Partes do corpo (20)
# Estratégia: mostrar a parte no contexto do rosto ou corpo, destacada
BODY_PARTS = [
    # Partes do rosto — mostrar rosto completo com a parte em destaque
    ("nariz",       "a simple cartoon human face with a prominent nose in the center, "
                    "the nose clearly highlighted with bold outline, minimal other features",    "body"),
    ("olho",        "a simple cartoon human face showing one large eye prominently, "
                    "with eyelashes and pupil clearly drawn, other face features simple",         "body"),
    ("boca",        "a simple cartoon human face with a clearly drawn open mouth, "
                    "showing lips prominently, other face features minimal",                     "body"),
    ("orelha",      "a simple cartoon human face shown from the side (profile view), "
                    "with a prominent ear clearly visible",                                      "body"),
    ("testa",       "a simple cartoon human face with the forehead area shaded or highlighted, "
                    "with an arrow or emphasis on the upper forehead region",                    "body"),
    ("lingua",      "a simple cartoon open smiling mouth with a tongue sticking out, "
                    "tongue prominently shown in pink",                                          "body"),
    ("dente",       "a simple cartoon smiling mouth showing large white teeth, "
                    "teeth prominently displayed, big friendly smile",                           "body"),
    ("sobrancelha", "a simple cartoon human face with thick prominent eyebrows, "
                    "eyebrows emphasized with bold lines",                                       "body"),
    # Partes do corpo — mostrar corpo ou membro em contexto
    ("mao",         "a simple cartoon human hand with five spread fingers, "
                    "palm facing the viewer, clear finger outlines",                             "body"),
    ("pe",          "a simple cartoon human foot seen from the side, "
                    "with toes visible, clear outline",                                          "body"),
    ("braco",       "a simple cartoon human upper body showing one arm extended outward, "
                    "the arm boldly outlined and prominent",                                     "body"),
    ("perna",       "a simple cartoon human lower body showing one leg, "
                    "with knee and foot visible, leg prominently outlined",                      "body"),
    ("joelho",      "a simple cartoon human leg bent at the knee, "
                    "with a circle or highlight marking the knee joint clearly",                 "body"),
    ("cotovelo",    "a simple cartoon human arm bent at the elbow, "
                    "elbow joint circled or highlighted prominently",                            "body"),
    ("ombro",       "a simple cartoon human upper torso with one shoulder prominently shown, "
                    "shoulder area highlighted or indicated with an arrow",                      "body"),
    ("pescoco",     "a simple cartoon human head and neck, "
                    "the neck area clearly shown between head and body",                         "body"),
    ("barriga",     "a simple cartoon human torso front view, "
                    "with the belly/abdomen area highlighted or indicated",                      "body"),
    ("cabelo",      "a simple cartoon human head with prominent stylized hair, "
                    "hair clearly shown and emphasized",                                         "body"),
    ("dedo",        "a simple cartoon human hand with one finger (index finger) "
                    "pointing upward, prominently shown",                                        "body"),
    ("costas",      "a simple cartoon human figure seen from behind, "
                    "showing the back view clearly",                                             "body"),
]

# Grupo B — Sentimentos (10)
# Mesmos prompts do teste original — aqui queremos validar a transparência
FEELINGS = [
    ("feliz",         "a happy smiling cartoon face with rosy cheeks",             "feelings"),
    ("triste",        "a sad cartoon face with a downturned mouth and teardrop",    "feelings"),
    ("raiva",         "an angry cartoon face with furrowed brows and red cheeks",   "feelings"),
    ("medo",          "a scared cartoon face with wide eyes and open mouth",        "feelings"),
    ("surpresa",      "a surprised cartoon face with wide eyes and raised eyebrows","feelings"),
    ("ansioso",       "a worried anxious cartoon face with sweat drops",            "feelings"),
    ("cansado",       "a tired sleepy cartoon face with half-closed eyes and yawn", "feelings"),
    ("animado",       "an excited enthusiastic cartoon face with big smile and stars around it", "feelings"),
    ("confuso",       "a confused cartoon face with one eyebrow raised and question mark", "feelings"),
    ("envergonhado",  "an embarrassed cartoon face with red cheeks and eyes looking away", "feelings"),
]

# Grupo C — Ações (10)
# Testar stick figure vs cartoon person (alternando)
ACTIONS = [
    ("comer",   "a simple stick figure person sitting at a table eating food with a spoon",  "actions"),
    ("beber",   "a simple cartoon person drinking from a glass, tilting it up to mouth",     "actions"),
    ("dormir",  "a simple stick figure lying in a bed sleeping, with ZZZ above",             "actions"),
    ("correr",  "a simple cartoon person running fast with arms and legs spread",            "actions"),
    ("pular",   "a simple stick figure jumping in the air with arms raised",                 "actions"),
    ("sentar",  "a simple cartoon person sitting on a chair, side view",                     "actions"),
    ("andar",   "a simple stick figure walking with one leg forward",                        "actions"),
    ("brincar", "a simple cartoon child playing happily with a colorful ball",               "actions"),
    ("abracar", "two simple cartoon people hugging each other warmly",                       "actions"),
    ("chorar",  "a simple cartoon person crying with tears falling from eyes",               "actions"),
]

# Grupo D — Miscelânea (10)
# Mix de conceitos abstratos, comunicação e ambiente
MISC = [
    ("agua",    "a clear glass of water with blue water and water drops",                 "misc"),
    ("comida",  "a plate of food with fork and knife beside it",                          "misc"),
    ("banheiro","a simple cartoon toilet and sink, bathroom symbols",                     "misc"),
    ("dor",     "a cartoon person holding the painful area with a red starburst symbol",  "misc"),
    ("ajuda",   "a cartoon hand reaching out to help another hand, helping symbol",       "misc"),
    ("sim",     "a large green checkmark tick symbol, affirmation symbol",                "misc"),
    ("nao",     "a large red X cross symbol, negation symbol",                            "misc"),
    ("mais",    "a large bold plus sign symbol in green, more symbol",                    "misc"),
    ("parar",   "a red octagon stop sign hand symbol, halt symbol",                       "misc"),
    ("quero",   "a cartoon hand pointing toward a desired object with an arrow",          "misc"),
]

ALL_WORDS = BODY_PARTS + FEELINGS + ACTIONS + MISC

GROUPS = {
    "body":     BODY_PARTS,
    "feelings": FEELINGS,
    "actions":  ACTIONS,
    "misc":     MISC,
    "all":      ALL_WORDS,
}

# ── Geração e transparência via fal.ai ───────────────────────────────────────

def _fal_post(endpoint: str, payload: dict) -> dict:
    data = json.dumps(payload).encode()
    req = urllib.request.Request(
        f"https://fal.run/{endpoint}",
        data=data,
        headers={
            "Authorization": f"Key {FAL_KEY}",
            "Content-Type": "application/json",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=90) as resp:
        return json.loads(resp.read())


def _download(url: str) -> bytes:
    with urllib.request.urlopen(url, timeout=30) as resp:
        return resp.read()


def generate_schnell(prompt: str) -> tuple[bytes, str]:
    """Gera imagem com Flux Schnell. Retorna (bytes, url)."""
    result = _fal_post("fal-ai/flux/schnell", {
        "prompt": prompt,
        "image_size": "square_hd",
        "num_images": 1,
        "output_format": "png",
        "num_inference_steps": 4,
        "guidance_scale": 3.5,
    })
    img_url = result["images"][0]["url"]
    return _download(img_url), img_url


def remove_background(image_url: str) -> bytes:
    """Remove fundo via fal-ai/imageutils/rembg. Recebe URL, retorna PNG com alpha."""
    result = _fal_post("fal-ai/imageutils/rembg", {
        "image_url": image_url,
    })
    out_url = result["image"]["url"]
    return _download(out_url)

# ── Runner ────────────────────────────────────────────────────────────────────

def run(words: list, skip_transparency: bool):
    if not FAL_KEY:
        print("Erro: variável FAL_KEY não definida.")
        print("  export FAL_KEY=sua_chave_aqui")
        sys.exit(1)

    out_orig  = Path("test-output/v2/original")
    out_trans = Path("test-output/v2/transparent")
    out_orig.mkdir(parents=True, exist_ok=True)
    if not skip_transparency:
        out_trans.mkdir(parents=True, exist_ok=True)

    total = len(words)
    cost  = total * 0.003
    print(f"{'='*58}")
    print(f"  Modelo       : Flux Schnell (fal.ai)")
    print(f"  Transparência: {'fal-ai/imageutils/rembg' if not skip_transparency else 'desativada'}")
    print(f"  Palavras     : {total}")
    print(f"  Custo        : ~${cost:.2f}")
    print(f"  Tempo        : ~{total * 2 / 60:.1f} minutos")
    print(f"  Saída        : test-output/v2/")
    print(f"{'='*58}\n")

    group_labels = {"body": "Partes do corpo", "feelings": "Sentimentos",
                    "actions": "Ações", "misc": "Miscelânea"}
    current_group = None

    success = 0
    for i, (word_pt, description, group) in enumerate(words, 1):
        if group != current_group:
            current_group = group
            print(f"\n── {group_labels.get(group, group)} ──")

        orig_file  = out_orig  / f"{word_pt}.png"
        trans_file = out_trans / f"{word_pt}.png"

        already_orig  = orig_file.exists()
        already_trans = trans_file.exists()

        if already_orig and (skip_transparency or already_trans):
            print(f"  [{i:02d}/{total}] {word_pt:<14} já existe, pulando")
            success += 1
            continue

        template = PROMPT_BODY if group == "body" else PROMPT_BASE
        prompt = template.format(description=description)

        print(f"  [{i:02d}/{total}] {word_pt:<14} ", end="", flush=True)

        try:
            # Geração (ou reutiliza original já salvo)
            if not already_orig:
                image_bytes, img_url = generate_schnell(prompt)
                orig_file.write_bytes(image_bytes)
                print("gerado", end="", flush=True)
            else:
                # Já temos o original mas falta o transparente:
                # precisamos re-gerar para obter a URL (fal.ai rembg precisa de URL)
                image_bytes, img_url = generate_schnell(prompt)
                orig_file.write_bytes(image_bytes)
                print("re-gerado (faltava transparente)", end="", flush=True)

            # Transparência via fal.ai (sem dependências locais)
            if not skip_transparency and not already_trans:
                print(" → rembg...", end="", flush=True)
                transparent = remove_background(img_url)
                trans_file.write_bytes(transparent)
                print(" ok", end="", flush=True)

            print()
            success += 1

        except urllib.error.HTTPError as e:
            body = e.read().decode(errors="replace")
            print(f" ERRO HTTP {e.code}: {body[:120]}")
        except Exception as e:
            print(f" ERRO: {e}")

        if i < total:
            time.sleep(1.5)

    print(f"\n{'='*58}")
    print(f"  {success}/{total} palavras processadas.")
    print(f"  Originais    : {out_orig}/")
    if not skip_transparency:
        print(f"  Transparentes: {out_trans}/")
    print(f"{'='*58}")

# ── CLI ───────────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description="Teste v2: prompts aprimorados + transparência",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--group",
        choices=list(GROUPS.keys()),
        default="all",
        help="Grupo a gerar (padrão: all)",
    )
    parser.add_argument(
        "--skip-transparency",
        action="store_true",
        help="Não aplicar rembg — gerar apenas com fundo branco",
    )
    args = parser.parse_args()

    words = GROUPS[args.group]
    run(words, args.skip_transparency)


if __name__ == "__main__":
    main()
