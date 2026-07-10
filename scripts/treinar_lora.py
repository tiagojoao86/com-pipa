#!/usr/bin/env python3
"""
Treina um LoRA Flux com as imagens do personagem Pipa.

Dependência:
    python3 -m pip install fal-client
    # ou, se não tiver pip:
    python3 -m venv venv && source venv/bin/activate && pip install fal-client

Workflow:
  1. Valida as imagens do diretório
  2. Gera legendas (.txt) automáticas para imagens sem legenda
  3. Empacota em ZIP, faz upload via fal-client (CDN automático)
  4. Aguarda conclusão do treinamento (~10–30 minutos)
  5. Salva a URL do LoRA em <dir>/lora_url.txt

Uso:
    export FAL_KEY=sua_chave_aqui

    python3 scripts/treinar_lora.py --personagem menino --imagens personagem/menino/
    python3 scripts/treinar_lora.py --personagem menina --imagens personagem/menina/

Trigger words:
    menino → pipamenino
    menina → pipamenina

Custo estimado: ~$2–4 por treinamento
"""

import argparse
import io
import os
import sys
import zipfile
from pathlib import Path

# ── Verificação do SDK ────────────────────────────────────────────────────────

try:
    import fal_client
except ImportError:
    print("Erro: fal-client não instalado.")
    print()
    print("Instale com um dos comandos abaixo:")
    print("  python3 -m pip install fal-client")
    print()
    print("Se não tiver pip:")
    print("  python3 -m venv venv")
    print("  source venv/bin/activate")
    print("  pip install fal-client")
    print("  python3 scripts/treinar_lora.py ...")
    sys.exit(1)

FAL_KEY = os.environ.get("FAL_KEY", "")

# ── Legendas automáticas por nome de arquivo ──────────────────────────────────

AUTO_CAPTIONS = {
    # Poses estruturais
    "frente":         "standing facing forward, neutral pose, arms at sides",
    "costas":         "standing seen from behind, back view, arms at sides",
    "perfil_dir":     "standing in right profile view, side view",
    "perfil_esq":     "standing in left profile view, side view",
    "sentado":        "sitting on a simple chair, legs bent at 90 degrees",
    "agachado":       "crouching down, knees bent, arms on knees",
    # Ações
    "correndo":       "running fast, body leaning forward, legs spread, arms pumping",
    "pulando":        "jumping in the air, legs bent, arms raised up",
    "andando":        "walking, one foot forward, arms swinging slightly",
    "comendo":        "eating, holding a spoon up to mouth, sitting",
    "bebendo":        "drinking from a glass, tilting glass up to mouth",
    "dormindo":       "lying down sleeping, eyes closed, ZZZ above head",
    "apontando":      "pointing forward with index finger, arm extended",
    "acenando":       "waving hello, arm raised, open palm waving",
    "abracando":      "arms open wide ready to hug, welcoming gesture",
    "chorando":       "crying, tears falling from eyes, sad expression",
    "pedindo":        "hand extended palm up, asking gesture",
    "negando":        "hand raised palm facing forward, stop or no gesture",
    "pensando":       "finger on chin, eyes looking up, thinking pose",
    "animado":        "both arms raised in celebration, big smile, excited pose",
    "ajudando":       "hand extended to side offering help, helping gesture",
    # Expressões
    "feliz":          "standing neutral, happy face expression, big smile, rosy cheeks",
    "triste":         "standing neutral, sad face expression, downturned mouth, teardrop on cheek",
    "bravo":          "standing neutral, angry face expression, furrowed brows, frown",
    "assustado":      "standing neutral, scared face expression, wide eyes, open mouth",
    "surpreso":       "standing neutral, surprised face expression, raised eyebrows, mouth open in O",
    "envergonhado":   "standing neutral, embarrassed expression, red cheeks, eyes looking away, hand near face",
    "cansado":        "standing neutral, tired face expression, half closed eyes, slight yawn",
    "dor":            "standing, pain expression, furrowed brows, eyes shut tight, grimace, hand on belly",
    # Partes do corpo
    "mostra_nariz":   "face close-up, nose prominently shown with red circle indicator",
    "mostra_boca":    "face close-up, mouth open and highlighted with red circle indicator",
    "mostra_orelha":  "profile view, ear prominently shown with red circle indicator",
    "mostra_mao":     "hand raised, palm facing viewer, fingers spread open",
    "mostra_braco":   "arm extended or bent, arm highlighted with red circle or arrow",
    "mostra_pe":      "sitting or lifting foot, foot prominently shown with indicator",
    "mostra_joelho":  "leg bent, knee joint circled with red indicator",
    "mostra_barriga": "hand placed on belly, belly area circled or indicated",
}

STYLE_SUFFIX = (
    "simple flat 2D cartoon style, bold black outlines, "
    "solid flat colors, white background, AAC pictogram"
)

# ── Validação ─────────────────────────────────────────────────────────────────

def validate_images(img_dir: Path) -> list[Path]:
    images = sorted(img_dir.glob("*.png"))
    if not images:
        print(f"Erro: nenhuma imagem PNG encontrada em '{img_dir}'")
        sys.exit(1)
    if len(images) < 10:
        print(f"Aviso: apenas {len(images)} imagens — mínimo recomendado: 15–20.")
    return images

# ── Legendas ──────────────────────────────────────────────────────────────────

def get_caption(img_path: Path, trigger: str) -> str:
    txt = img_path.with_suffix(".txt")
    if txt.exists():
        return txt.read_text(encoding="utf-8").strip()
    slug = img_path.stem.lower().replace("-", "_")
    desc = AUTO_CAPTIONS.get(slug, img_path.stem.replace("_", " "))
    return f"{trigger}, {desc}, {STYLE_SUFFIX}"

def write_captions(images: list[Path], trigger: str) -> int:
    count = 0
    for img in images:
        txt = img.with_suffix(".txt")
        if not txt.exists():
            txt.write_text(get_caption(img, trigger), encoding="utf-8")
            count += 1
    return count

# ── ZIP ───────────────────────────────────────────────────────────────────────

def create_zip(images: list[Path], trigger: str) -> bytes:
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as zf:
        for img in images:
            zf.write(img, img.name)
            zf.writestr(img.stem + ".txt", get_caption(img, trigger))
    return buf.getvalue()

# ── Runner ────────────────────────────────────────────────────────────────────

def run(personagem: str, img_dir: Path, steps: int):
    if not FAL_KEY:
        print("Erro: variável FAL_KEY não definida.")
        print("  export FAL_KEY=sua_chave_aqui")
        sys.exit(1)

    os.environ["FAL_KEY"] = FAL_KEY  # garante que fal_client lê a variável

    trigger = f"pipa{personagem}"

    print(f"{'='*60}")
    print(f"  Personagem : {personagem}  (trigger: {trigger})")
    print(f"  Diretório  : {img_dir}")
    print(f"  Passos     : {steps}")
    print(f"  Custo est. : ~$2–4")
    print(f"  Tempo est. : 10–30 minutos")
    print(f"{'='*60}\n")

    # 1. Validar
    images = validate_images(img_dir)
    print(f"  {len(images)} imagens encontradas.")

    # 2. Legendas
    n = write_captions(images, trigger)
    print(f"  {n} legenda(s) gerada(s) automaticamente." if n else "  Legendas já existem.")

    # 3. ZIP
    print("  Empacotando ZIP... ", end="", flush=True)
    zip_bytes = create_zip(images, trigger)
    local_zip = img_dir / "training.zip"
    local_zip.write_bytes(zip_bytes)
    print(f"{len(zip_bytes) // 1024} KB  (salvo em {local_zip})")

    # 4. Upload via fal-client (CDN automático com fallback)
    print("  Fazendo upload... ", end="", flush=True)
    zip_url = fal_client.upload(zip_bytes, "application/zip")
    print(f"ok\n  URL: {zip_url}")

    # 5. Treinar — subscribe() submete, aguarda e retorna o resultado
    print(f"\n  Iniciando treinamento (aguarde, pode levar 10–30 min)...")
    print(f"  Acompanhe em: https://fal.ai/dashboard\n")

    last_status = ""

    def on_update(update):
        nonlocal last_status
        status = getattr(update, "status", str(update))
        if status != last_status:
            last_status = status
            print(f"  [{status}]", flush=True)
        # Imprime logs de progresso do treinamento, se disponíveis
        for log in getattr(update, "logs", []):
            msg = log.get("message", "").strip()
            if msg:
                print(f"    {msg}")

    result = fal_client.subscribe(
        "fal-ai/flux-lora-fast-training",
        arguments={
            "images_data_url": zip_url,
            "trigger_word": trigger,
            "steps": steps,
            "is_style": False,
            "create_masks": False,
        },
        with_logs=True,
        on_queue_update=on_update,
    )

    # 6. Salvar URL do LoRA
    lora_url = (
        (result.get("diffusers_lora_file") or {}).get("url")
        or (result.get("lora_file") or {}).get("url")
        or result.get("output_url")
    )

    if not lora_url:
        import json
        print("\nAviso: URL do LoRA não encontrada na resposta.")
        print(json.dumps(result, indent=2))
        sys.exit(1)

    out_file = img_dir / "lora_url.txt"
    out_file.write_text(lora_url, encoding="utf-8")

    print(f"\n{'='*60}")
    print(f"  Treinamento concluído!")
    print(f"  Trigger word : {trigger}")
    print(f"  LoRA URL     : {lora_url}")
    print(f"  Salvo em     : {out_file}")
    print(f"\n  Próximo passo:")
    print(f"  python3 scripts/testar_lora.py --personagem {personagem}")
    print(f"{'='*60}")

# ── CLI ───────────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description="Treina LoRA Flux com imagens do personagem Pipa",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument("--personagem", choices=["menino", "menina"], required=True)
    parser.add_argument("--imagens", type=Path, required=True,
                        help="Diretório com as imagens PNG")
    parser.add_argument("--steps", type=int, default=1000,
                        help="Passos de treinamento (padrão 1000; use 1500 se resultado fraco)")
    args = parser.parse_args()

    if not args.imagens.is_dir():
        print(f"Erro: '{args.imagens}' não é um diretório válido.")
        sys.exit(1)

    run(args.personagem, args.imagens, args.steps)


if __name__ == "__main__":
    main()
