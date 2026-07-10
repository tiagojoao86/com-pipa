#!/usr/bin/env python3
"""
Teste comparativo — 50 pictogramas em múltiplos modelos.

Estratégia:
  Ações do personagem → Kontext apenas (já validado)
  Corpo, substantivos, advérbios, adjetivos → 3 modelos para comparar:
    Kontext ($0.04), nano-banana-pro/edit ($0.15), Ideogram v3 TURBO ($0.03)

Total de chamadas: 15 + 35×3 = 120
Custo estimado  : ~$8.30

Saída:
    test-output/comparativo/acoes/      ← Kontext
    test-output/comparativo/kontext/    ← itens multi-modelo
    test-output/comparativo/nanobana/   ← itens multi-modelo
    test-output/comparativo/ideogram/   ← itens multi-modelo

Uso:
    source venv/bin/activate
    export FAL_KEY=sua_chave

    # Tudo (~$8.30):
    python3 scripts/teste_comparativo.py

    # Só um modelo (para retomar ou testar individualmente):
    python3 scripts/teste_comparativo.py --modelo kontext
    python3 scripts/teste_comparativo.py --modelo nanobana
    python3 scripts/teste_comparativo.py --modelo ideogram
    python3 scripts/teste_comparativo.py --modelo acoes

    # Só ações + um modelo específico:
    python3 scripts/teste_comparativo.py --modelo acoes kontext

    # Só uma palavra (em todos os modelos cabíveis):
    python3 scripts/teste_comparativo.py --palavra agua
"""

import argparse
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
    print("Erro: fal-client não instalado.\n  source venv/bin/activate")
    sys.exit(1)

FAL_KEY = os.environ.get("FAL_KEY", "")

# ── Caminhos ──────────────────────────────────────────────────────────────────

REF_DIR    = Path("personagem/menino")
OUT_BASE   = Path("test-output/comparativo")
CACHE_FILE = REF_DIR / "ref_urls_comparativo.json"

# ── Listas de palavras ────────────────────────────────────────────────────────
#
# Formato:
#   (slug, descrição_en, categoria, tem_personagem, safety)
#
# tem_personagem=True  → passa imagem do personagem como referência
# tem_personagem=False → item isolado (ícone, símbolo, objeto)
# safety: "4"=padrão, "5"=moderado, "6"=máximo (emoções bloqueadas)

ACOES = [
    # 15 ações → Kontext apenas (já validado)
    ("correndo",   "Show the character running fast: body leaning forward, legs spread wide, arms pumping",                      "acoes", True,  "4"),
    ("comendo",    "Show the character sitting and eating, holding a spoon raised to their mouth",                               "acoes", True,  "4"),
    ("dormindo",   "Show the character lying on a bed sleeping, eyes closed, with ZZZ above the head",                          "acoes", True,  "4"),
    ("pulando",    "Show the character jumping in the air, arms raised up, legs bent",                                          "acoes", True,  "4"),
    ("bebendo",    "Show the character drinking from a glass, tilting it up to their mouth",                                    "acoes", True,  "4"),
    ("sentado",    "Show the character sitting on a simple chair, side view, legs bent at 90 degrees",                         "acoes", True,  "4"),
    ("andando",    "Show the character walking, one foot forward, arms swinging",                                               "acoes", True,  "4"),
    ("brincando",  "Show the character playing happily, both arms raised up, big smile",                                        "acoes", True,  "4"),
    ("estudando",  "Show the character sitting at a desk looking at an open book",                                              "acoes", True,  "4"),
    ("ajudando",   "Show the character extending one hand to the side in a helping gesture",                                    "acoes", True,  "4"),
    ("abraçando",  "Show the character hugging another person, arms wrapped around warmly, both smiling",                       "acoes", True,  "4"),
    ("apontando",  "Show the character pointing forward with one index finger clearly extended, arm straight",                  "acoes", True,  "4"),
    ("acenando",   "Show the character waving with one arm raised and hand open, happy expression",                             "acoes", True,  "4"),
    ("pedindo",    "Show the character with one hand extended palm up in a requesting gesture",                                 "acoes", True,  "4"),
    ("chorando",   "Show the character standing with tears falling down their cheeks, sad expression",                         "acoes", True,  "6"),
]

MULTI = [
    # ── Partes do corpo (8) ── tem_personagem=True ─────────────────────────────
    ("nariz",      "Close-up of the character's face. A thin red circle outline is drawn AROUND the nose — not covering it — as an annotation indicator. The nose is clearly visible inside the circle.",     "corpo",       True,  "4"),
    ("mao",        "The character's arm extended with hand open, palm facing viewer, five fingers spread. Close-up framing of the arm and hand.",                                                            "corpo",       True,  "4"),
    ("joelho",     "Side view of the character's lower body. Leg slightly bent. A thin red circle outline marks the knee joint area as an indicator.",                                                       "corpo",       True,  "4"),
    ("costas",     "The character seen entirely from behind: back of head, back of body, back of legs. Face not visible. Full back view.",                                                                   "corpo",       True,  "4"),
    ("boca",       "Close-up of the character's face. Mouth is open. A thin red circle outline is drawn AROUND the mouth as an annotation indicator, not covering it.",                                     "corpo",       True,  "4"),
    ("olho",       "Close-up of the character's face. A thin red circle outline is drawn AROUND one eye as an annotation indicator.",                                                                        "corpo",       True,  "4"),
    ("orelha",     "Side profile view of the character's head. A thin red circle outline marks the ear as an indicator.",                                                                                   "corpo",       True,  "4"),
    ("barriga",    "Front view of the character. A thin red circle outline is drawn around the belly/stomach area as an indicator.",                                                                         "corpo",       True,  "4"),

    # ── Substantivos (12) ── tem_personagem=False ──────────────────────────────
    ("agua",       "A simple clear glass filled with clean blue water. Flat 2D icon, white background, bold black outlines.",                                                                               "substantivos", False, "4"),
    ("pao",        "A simple loaf of bread with a golden-brown crust. Flat 2D icon, white background, bold black outlines.",                                                                               "substantivos", False, "4"),
    ("pipoca",     "A red and white striped popcorn bucket with popcorn kernels popping out of the top. Flat 2D icon, white background.",                                                                  "substantivos", False, "4"),
    ("casa",       "A simple house shape with a triangular roof, a centered door, and one window. Flat 2D icon, white background, bold black outlines.",                                                   "substantivos", False, "4"),
    ("escola",     "A simple school building facade with a flag on top. Flat 2D icon, white background, bold black outlines.",                                                                             "substantivos", False, "4"),
    ("carro",      "A simple side-view car with 4 wheels and windows. Flat 2D icon, white background, bold black outlines.",                                                                               "substantivos", False, "4"),
    ("bola",       "A round soccer ball with black and white pentagon pattern. Flat 2D icon, white background, bold black outlines.",                                                                       "substantivos", False, "4"),
    ("livro",      "An open book with two visible pages. Flat 2D icon, white background, bold black outlines.",                                                                                            "substantivos", False, "4"),
    ("cama",       "A simple bed with pillow and blanket, side view. Flat 2D icon, white background, bold black outlines.",                                                                                "substantivos", False, "4"),
    ("sapato",     "A simple sneaker shoe, side view. Flat 2D icon, white background, bold black outlines.",                                                                                               "substantivos", False, "4"),
    ("telefone",   "A simple smartphone with a dark screen, front view. Flat 2D icon, white background, bold black outlines.",                                                                             "substantivos", False, "4"),
    ("comida",     "A simple round plate with food and a fork beside it. Flat 2D icon, white background, bold black outlines.",                                                                            "substantivos", False, "4"),

    # ── Advérbios / palavras funcionais (8) ── tem_personagem=False ───────────
    ("sim",        "A large bold green checkmark tick symbol, centered on white background. No character. No text. Simple symbol only.",                                                                    "adverbios",   False, "4"),
    ("nao",        "A large bold red X symbol, centered on white background. No character. No text. Simple symbol only.",                                                                                   "adverbios",   False, "4"),
    ("talvez",     "A large bold question mark symbol in blue, centered on white background. No character. No text. Simple symbol only.",                                                                   "adverbios",   False, "4"),
    ("depois",     "A simple clock face with a forward-pointing arrow indicating 'later'. Flat 2D icon, white background.",                                                                                "adverbios",   False, "4"),
    ("agora",      "A simple clock face with an exclamation point or bold dot indicating 'right now'. Flat 2D icon, white background.",                                                                    "adverbios",   False, "4"),
    ("mais",       "A large bold green plus sign (+), centered on white background. No character. No text. Simple symbol only.",                                                                            "adverbios",   False, "4"),
    ("menos",      "A large bold red minus sign (−), centered on white background. No character. No text. Simple symbol only.",                                                                             "adverbios",   False, "4"),
    ("muito",      "Three upward arrows of increasing height, indicating 'a lot'. Bold, flat, centered on white background. No character.",                                                                "adverbios",   False, "4"),

    # ── Adjetivos (7) ── tem_personagem=False ─────────────────────────────────
    ("bom",        "A large bold green thumbs up hand icon. Simple flat 2D symbol, white background, bold black outlines.",                                                                                "adjetivos",   False, "4"),
    ("ruim",       "A large bold red thumbs down hand icon. Simple flat 2D symbol, white background, bold black outlines.",                                                                                "adjetivos",   False, "4"),
    ("gostoso",    "A simple flat face icon with closed happy eyes and a blissful smile, with small hearts nearby. Flat 2D icon, white background.",                                                       "adjetivos",   False, "4"),
    ("quente",     "A simple red thermometer showing high temperature, with wavy heat lines beside it. Flat 2D icon, white background.",                                                                   "adjetivos",   False, "4"),
    ("frio",       "A simple blue thermometer showing low temperature, with a snowflake symbol nearby. Flat 2D icon, white background.",                                                                   "adjetivos",   False, "4"),
    ("grande",     "A large bold square on the left and a small square on the right, with an outward arrow between them indicating 'big'. Flat 2D icon, white background.",                               "adjetivos",   False, "4"),
    ("pequeno",    "Two inward-pointing arrows toward a small dot in the center, indicating 'tiny/small'. Flat 2D icon, white background.",                                                                "adjetivos",   False, "4"),
]

CAT_LABELS = {
    "acoes":       "Ações",
    "corpo":       "Partes do corpo",
    "substantivos":"Substantivos",
    "adverbios":   "Advérbios",
    "adjetivos":   "Adjetivos",
}

# ── Upload de referências ─────────────────────────────────────────────────────

def _make_white_png(size: int = 64) -> bytes:
    def chunk(tag: bytes, data: bytes) -> bytes:
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    raw = b"\x00" + b"\xFF" * (size * 3)
    idat = zlib.compress(raw * size)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", idat)
        + chunk(b"IEND", b"")
    )

def upload_refs(force: bool = False) -> dict:
    cache = {} if force else (
        json.loads(CACHE_FILE.read_text()) if CACHE_FILE.exists() else {}
    )
    changed = False

    def upload_if_missing(key: str, label: str, get_bytes):
        nonlocal changed
        if key not in cache:
            print(f"  Upload {label}... ", end="", flush=True)
            cache[key] = fal_client.upload(get_bytes(), "image/png")
            print("ok")
            changed = True
        return cache[key]

    char1 = upload_if_missing("char_single", "frente.png",
                               lambda: (REF_DIR / "frente.png").read_bytes())

    char3 = cache.get("char_triple")
    if not char3:
        urls = [char1]
        for fname in ["perfil_dir.png", "mostra_boca.png"]:
            fpath = REF_DIR / fname
            if fpath.exists():
                print(f"  Upload {fname}... ", end="", flush=True)
                url = fal_client.upload(fpath.read_bytes(), "image/png")
                print("ok")
                urls.append(url)
        cache["char_triple"] = urls
        changed = True

    upload_if_missing("white", "PNG branco (itens sem personagem)", _make_white_png)

    if changed:
        CACHE_FILE.write_text(json.dumps(cache, indent=2))
    else:
        print("  Referências em cache.")

    return cache

# ── Geração — Kontext ─────────────────────────────────────────────────────────

AAC = (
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
NB_STYLE = (
    "Keep the exact same character design and flat 2D art style as the reference images. "
    "White background. Bold black outlines. Solid flat colors. "
    "No shadows. No gradients. No text. Centered composition. AAC pictogram."
)
NB_SYSTEM = (
    "You are generating AAC (Augmentative and Alternative Communication) pictograms "
    "for a tablet app used by children and adults with communication difficulties. "
    "Generate simple, clear, flat 2D educational pictograms. "
    "Strictly maintain the exact character design, proportions, colors and art style "
    "shown in the reference images. White background only."
)

def gen_kontext(item: tuple, refs: dict) -> bytes:
    slug, desc, cat, has_char, safety = item
    image_url = refs["char_single"] if has_char else refs["white"]
    prompt = (
        f"{AAC}{desc}. {CHAR_STYLE}" if has_char
        else f"{AAC}Draw only: {desc}. {ICON_STYLE}"
    )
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
    return _download(result["images"][0]["url"])

def gen_nanobana(item: tuple, refs: dict) -> bytes:
    slug, desc, cat, has_char, safety = item
    if has_char:
        prompt = f"{desc}. {NB_STYLE}"
        image_urls = refs["char_triple"]
    else:
        prompt = (
            f"No character. Draw only: {desc}. "
            "White background. Bold black outlines. Flat 2D icon. "
            "No shadows. No gradients. No text. Centered composition."
        )
        image_urls = [refs["char_single"]]  # nano-banana requer ao menos 1 URL

    result = fal_client.subscribe(
        "fal-ai/nano-banana-pro/edit",
        arguments={
            "prompt": prompt,
            "system_prompt": NB_SYSTEM,
            "image_urls": image_urls,
            "aspect_ratio": "1:1",
            "output_format": "png",
            "resolution": "1K",
            "safety_tolerance": safety,
            "num_images": 1,
        },
    )
    return _download(result["images"][0]["url"])

def gen_ideogram(item: tuple, refs: dict) -> bytes:
    slug, desc, cat, has_char, safety = item
    style_note = (
        "Keep the same character design and flat 2D art style as the reference image. "
        "White background. Bold black outlines. Solid flat colors. No shadows. No gradients. AAC pictogram."
        if has_char else
        "Simple flat 2D icon. White background. Bold black outlines. Solid flat colors. No shadows. No gradients. No text."
    )
    prompt = f"{AAC}{desc}. {style_note}"
    args = {
        "prompt": prompt,
        "rendering_speed": "TURBO",
        "style": "GENERAL",
        "aspect_ratio": "1:1",
        "expand_prompt": False,
        "num_images": 1,
    }
    if has_char:
        args["reference_image_urls"] = [refs["char_single"]]

    result = fal_client.subscribe("fal-ai/ideogram/v3", arguments=args)
    return _download(result["images"][0]["url"])

def _download(url: str) -> bytes:
    with urllib.request.urlopen(url, timeout=30) as r:
        return r.read()

# ── Runner ────────────────────────────────────────────────────────────────────

MODELOS = {
    "kontext":  ("fal-ai/flux-pro/kontext",     "$0.04/img", gen_kontext),
    "nanobana": ("fal-ai/nano-banana-pro/edit",  "$0.15/img", gen_nanobana),
    "ideogram": ("fal-ai/ideogram/v3 TURBO",     "$0.03/img", gen_ideogram),
}

PRECO = {"kontext": 0.04, "nanobana": 0.15, "ideogram": 0.03}

def run_model(model_key: str, items: list, refs: dict, out_dir: Path):
    endpoint, preco_str, gen_fn = MODELOS[model_key]
    total   = len(items)
    custo   = total * PRECO[model_key]
    out_dir.mkdir(parents=True, exist_ok=True)

    print(f"\n{'─'*60}")
    print(f"  Modelo  : {endpoint} ({preco_str})")
    print(f"  Itens   : {total}  (~${custo:.2f})")
    print(f"  Saída   : {out_dir}/")
    print(f"{'─'*60}")

    success = 0
    cur_cat = None

    for i, item in enumerate(items, 1):
        slug, desc, cat, has_char, safety = item

        if cat != cur_cat:
            cur_cat = cat
            print(f"\n  ── {CAT_LABELS.get(cat, cat)} ──")

        out_file = out_dir / f"{slug}.png"
        if out_file.exists():
            print(f"  [{i:02d}/{total}] {slug:<16} já existe, pulando")
            success += 1
            continue

        note = f" [safety={safety}]" if safety != "4" else ""
        print(f"  [{i:02d}/{total}] {slug:<16} gerando{note}... ", end="", flush=True)

        try:
            data = gen_fn(item, refs)
            out_file.write_bytes(data)
            print("ok")
            success += 1
        except Exception as e:
            err = str(e)
            if any(w in err.lower() for w in ("safety", "policy", "blocked")):
                print(f"bloqueado, tentando safety=6... ", end="", flush=True)
                try:
                    item6 = (slug, desc, cat, has_char, "6")
                    data  = gen_fn(item6, refs)
                    out_file.write_bytes(data)
                    print("ok com safety=6")
                    success += 1
                except Exception as e2:
                    print(f"BLOQUEADO: {e2}")
            else:
                print(f"ERRO: {err[:80]}")

        if i < total:
            time.sleep(0.5)

    print(f"\n  {success}/{total} geradas em {out_dir}/")
    return success

def main():
    parser = argparse.ArgumentParser(
        description="Teste comparativo: 50 pictogramas em múltiplos modelos",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument(
        "--modelo", nargs="+",
        choices=["acoes", "kontext", "nanobana", "ideogram"],
        help="Quais modelos rodar (padrão: todos)",
    )
    parser.add_argument(
        "--palavra", metavar="SLUG",
        help="Gera apenas uma palavra específica em todos os modelos",
    )
    parser.add_argument(
        "--force-upload", action="store_true",
        help="Refaz upload das referências mesmo se já em cache",
    )
    args = parser.parse_args()

    if not FAL_KEY:
        print("Erro: FAL_KEY não definida.\n  export FAL_KEY=sua_chave")
        sys.exit(1)
    os.environ["FAL_KEY"] = FAL_KEY

    modelos = args.modelo or ["acoes", "kontext", "nanobana", "ideogram"]

    # Filtro por palavra
    all_items = ACOES + MULTI
    if args.palavra:
        found = [w for w in all_items if w[0] == args.palavra]
        if not found:
            slugs = ", ".join(w[0] for w in all_items)
            print(f"Palavra '{args.palavra}' não encontrada.\nDisponíveis: {slugs}")
            sys.exit(1)
        acoes_items = [w for w in found if w[2] == "acoes"]
        multi_items = [w for w in found if w[2] != "acoes"]
    else:
        acoes_items = ACOES
        multi_items = MULTI

    # Custo total
    custo_total = 0.0
    if "acoes" in modelos:
        custo_total += len(acoes_items) * 0.04
    for m in modelos:
        if m != "acoes":
            custo_total += len(multi_items) * PRECO[m]

    print(f"\n{'='*60}")
    print(f"  Teste comparativo CAA — banco de imagens")
    print(f"  Ações  : {len(acoes_items)} itens → Kontext")
    print(f"  Multi  : {len(multi_items)} itens × {sum(1 for m in modelos if m != 'acoes')} modelo(s)")
    print(f"  Custo  : ~${custo_total:.2f}")
    print(f"{'='*60}")

    # Upload de referências
    print("\n[ Referências ]")
    refs = upload_refs(force=args.force_upload)

    # Ações → Kontext
    if "acoes" in modelos and acoes_items:
        run_model("kontext", acoes_items, refs, OUT_BASE / "acoes")

    # Itens multi-modelo
    for modelo in modelos:
        if modelo == "acoes" or not multi_items:
            continue
        run_model(modelo, multi_items, refs, OUT_BASE / modelo)

    print(f"\n{'='*60}")
    print(f"  Concluído. Resultados em test-output/comparativo/")
    print()
    print("  Compare cada categoria entre as pastas:")
    print("    kontext/  nanobana/  ideogram/")
    print()
    print("  Avalie por categoria:")
    print("    corpo      → consistência de personagem + destaque preciso")
    print("    substantivos → clareza do objeto")
    print("    adverbios  → clareza do símbolo")
    print("    adjetivos  → clareza do conceito")
    print(f"{'='*60}")

if __name__ == "__main__":
    main()
