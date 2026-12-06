"""Gera o catálogo de pictogramas do portal a partir do banco do app.

Fonte: app/lib/core/database/seeders/pictogram_seeds.dart (o mesmo que o app usa).
Saída: portal/src/app/core/pictograms.ts. Rode de novo quando o banco mudar:

    python3 scripts/pictogramas_portal.py
"""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SEEDS = ROOT / 'app/lib/core/database/seeders/pictogram_seeds.dart'
OUT = ROOT / 'portal/src/app/core/pictograms.ts'

STR = r"'((?:[^'\\]|\\.)*)'"
ROW = re.compile(rf"\(\s*{STR}\s*,\s*{STR}\s*,\s*{STR}\s*,\s*{STR}\s*,\s*(?:{STR}|null)\s*\)")

items = []
for slug, label, category, path, synonyms in ROW.findall(SEEDS.read_text(encoding='utf-8')):
    items.append({
        'ref': path,
        'label': label,
        'category': category,
        'synonyms': [s for s in synonyms.split('|') if s],
    })
if not items:
    raise SystemExit(f'Nenhum pictograma encontrado em {SEEDS}')

body = ',\n'.join('  ' + json.dumps(i, ensure_ascii=False) for i in items)
OUT.write_text(f"""// GERADO por scripts/pictogramas_portal.py a partir de
// app/lib/core/database/seeders/pictogram_seeds.dart. Não edite à mão.

export interface Pictogram {{
  /** Valor gravado em imageRef (o mesmo do app). */
  ref: string;
  label: string;
  category: string;
  synonyms: string[];
}}

export const PICTOGRAMS: Pictogram[] = [
{body},
];
""", encoding='utf-8')
print(f'{len(items)} pictogramas -> {OUT.relative_to(ROOT)}')
