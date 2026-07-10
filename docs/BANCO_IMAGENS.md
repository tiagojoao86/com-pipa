# Banco de Imagens — Decisões e Aprendizados

**Última atualização:** 2026-06-10

---

## Estratégia Geral

O app possui um banco de pictogramas **próprio**, gerado com IA e distribuído junto com o APK. Não há dependência de serviços externos de terceiros no fluxo principal — o app funciona 100% offline.

- Palavras fora do banco → usuário gera sob demanda via IA (requer internet)
- Banco atualizado e expandido a cada nova versão do app via pipeline de geração
- ARASAAC usado apenas como **inspiração para curadoria da lista de palavras** — sem integração técnica (licença CC BY-NC-SA proíbe uso comercial)

---

## Lista de Palavras

**Fonte:** `Lista_CAA_Categorias.xlsx` (arquivo de referência, não versionado)

| | |
|---|---|
| Total bruto de entradas | 3.403 |
| Palavras únicas (sem cabeçalhos) | 2.595 |
| Palavras duplicadas entre categorias | 564 |
| **Imagens únicas a gerar** | **~2.031** |

**33 categorias:** Adjetivos, Saúde, Sentimentos, Pessoas, Ações, Comidas, Bebidas, Brinquedos, Roupas, Lugares, Partes da Casa, Animais Vertebrados, Animais Invertebrados, Escola, Tempo, Religião, Trabalho, Descrições, Cumprimentos, Datas e Eventos Especiais, Objetos, Banho e Higiene, Meios de Transporte, Personagens Populares, Números até 50, Cores, Acessórios, Movimentos Físicos, Profissões, Palavras Curtas, Partes do Corpo, Esportes, Perguntas.

### Casos especiais a tratar no pipeline

| Categoria | Problema | Solução |
|---|---|---|
| Personagens Populares | 133 personagens com copyright (Disney, Marvel, Pokémon, Turma da Mônica...) | Substituir por genéricos ou excluir |
| Números até 50 | Numerais simples | Gerar programaticamente (fonte bold, fundo branco) — sem custo de API |
| Palavras Curtas | "o", "a", "os" — muito abstratas | Símbolos gráficos, geração especial |
| Perguntas | "O quê?", "Quem?" — abstratas | Símbolos gráficos, geração especial |
| Duplicatas | 564 palavras em múltiplas categorias | Gerar uma vez, reutilizar via índice |

---

## Modelo de Geração: Flux Schnell (fal.ai)

**Decisão final após testes comparativos.**

### Modelos testados

| Modelo | Custo/img | Resultado | Decisão |
|---|---|---|---|
| **Flux Schnell** (fal.ai) | $0.003 | Mais "bruto" mas consistente e acertivo | ✅ Escolhido |
| Flux Dev (fal.ai) | $0.025 | Não melhorou significativamente; teve imagens borradas | ❌ Descartado |
| Gemini 2.5 Flash Image | $0.039 | Free tier = 0 na API (só gratuito no app consumer) | ❌ Descartado |
| Pollinations AI | "gratuito" | Requer ganhar "pólen" fazendo tarefas — inviável para batch | ❌ Descartado |

### Por que Schnell ganhou do Dev para pictogramas

Para estilo pictograma simples (flat, poucos detalhes, fundo branco), o Schnell performou igual ou melhor que o Dev. O Dev usa 28 passos de inferência onde o Schnell usa 4 — esse excesso de passos em prompts minimalistas causou algumas imagens borradas/super-processadas. Dev é superior para fotorrealismo e alta complexidade, não para ícones simples.

### Custo do banco completo

- ~2.031 imagens únicas × $0.003 = **~$6 (≈ R$30)**

---

## Prompt Template

```
Simple flat AAC communication pictogram of {description},
bold black outlines, solid flat colors, white background,
centered composition, clear and unambiguous symbolic illustration,
no text, no shadows, no gradients, 2D flat vector style,
simple cartoon, clean design
```

**Parâmetros fal.ai:**
- `image_size`: `square_hd` (1024×1024)
- `num_inference_steps`: 4
- `guidance_scale`: 3.5
- `output_format`: `png`

### Prompts por categoria (inglês — Flux performa melhor em inglês)

| Categoria | Complemento no prompt |
|---|---|
| Objetos | `"a [objeto]"` |
| Ações | `"a person [ação]"` ou `"a simple cartoon person [ação]"` |
| Sentimentos | `"a [emoção] face"` |
| Partes do corpo | `"a human [parte]"` |
| Adjetivos abstratos | Metáfora visual (ex: grande = objeto grande ao lado de objeto pequeno) |

### Melhorias a testar (pendente feedback do fono)

- Adicionar `"square format, 1:1 aspect ratio"` para composição centralizada
- Testar `"pictogram, icon, symbol"` no início do prompt
- Para ações: testar `"simple stick figure"` vs `"simple cartoon person"`

---

## Pipeline de Geração

Script: `scripts/test_image_generation.py` (teste comparativo, 30 palavras)  
Script de produção: **a criar** (`scripts/generate_bank.py`)

```
word-bank.json
     │
     ▼
scripts/generate_bank.py   ← chama fal.ai (Flux Schnell) em batch
     │                        com retry, rate limit e deduplicação
     ▼
assets/image-bank/         ← imagens PNG 1024×1024
     │
     ▼
assets/image-bank-index.db ← SQLite: palavra → arquivo, categoria, sinônimos
     │
     ▼
flutter build              ← bundled no APK
```

---

## Status

| Etapa | Status |
|---|---|
| Pesquisa de modelos e custos | ✅ Concluído |
| Teste comparativo Schnell vs Dev | ✅ Concluído |
| Validação com fonoaudiólogo | ⏳ Aguardando feedback |
| Ajuste fino do prompt | ⏳ Após feedback do fono |
| Curadoria da lista de palavras | ⏳ Pendente (tratar casos especiais) |
| Script de produção `generate_bank.py` | ⏳ Pendente |
| Geração do banco completo | ⏳ Pendente |
