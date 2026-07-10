# Especificação do Personagem Pipa
## Guia para o Artista

Este documento define tudo que precisa ser entregue para treinarmos um modelo de IA
capaz de gerar o personagem em qualquer pose ou ação — com consistência total.

---

## 1. Contexto

O personagem vai aparecer em pictogramas de uma prancha de Comunicação Aumentativa e
Alternativa (CAA) para tablets. Cada pictogram é um ícone quadrado (~200×200 px na tela)
com o personagem realizando uma ação ou expressando uma emoção. Precisamos de dois
personagens: **Menino** e **Menina**. Eles compartilham o mesmo estilo e proporções —
só mudam cabelo, roupa e cor de destaque.

---

## 2. Estilo

| Característica | Especificação |
|---|---|
| Estilo | Flat 2D — sem sombras, sem gradientes, sem texturas |
| Contorno | Preto (#1A1A1A), uniforme, espessura 4–5px no arquivo final |
| Cores | Sólidas e planas. Máximo 6 cores por imagem |
| Fundo | Branco puro (#FFFFFF) |
| Software | Qualquer (Illustrator, Procreate, Inkscape, Krita…) |

**Referência de estilo**: ARASAAC, SymbolStix, ou qualquer pictograma plano de CAA.
O ideal é algo entre "ícone de app" e "boneco de banheiro com alma".

---

## 3. Proporções do personagem

```
        ┌───────┐
        │       │   ← cabeça: ~35% da altura total
        │  o o  │      redonda ou levemente oval
        │   ^   │      olhos: dois círculos/pontos preenchidos
        │  \_/  │      boca: curva simples (muda por emoção)
        └───┬───┘
        ┌───┴───┐   ← tronco: ~30% da altura total
        │       │      oval ou retangular com cantos arredondados
        └─┬───┬─┘
          │   │     ← pernas: ~35% da altura total
         _│   │_       rechonchudas, arredondadas na ponta (pé)
        (___) (___)
```

- **Largura da cabeça ≈ largura do tronco** (personagem "cabeçudo", estilo chibi)
- Braços: saem dos lados do tronco, rechonchudos, terminam em mão oval
- Mãos: oval simples com 2–3 linhas indicando dedos (sem dedos separados)
- Sem pescoço aparente (ou pescoço mínimo)
- O personagem deve ser **facilmente reconhecível a 128×128 px**

---

## 4. Paleta de cores

### Compartilhado (menino e menina)
| Elemento | Cor | Hex |
|---|---|---|
| Contorno | Preto | `#1A1A1A` |
| Pele (rosto, mãos) | Tom neutro claro-médio | `#F0C89A` |
| Cabelo | Castanho | `#5C3A1E` |
| Sapatos | Cinza escuro | `#555555` |

### Menino
| Elemento | Cor | Hex |
|---|---|---|
| Camiseta | Azul | `#4A90D9` |
| Calça | Azul escuro | `#2E5F9E` |
| Detalhe (bochechas, coração…) | Laranja claro | `#F5A623` |

### Menina
| Elemento | Cor | Hex |
|---|---|---|
| Vestido/camiseta | Vermelho coral | `#E84B6A` |
| Calça/saia | Rosa escuro | `#C0396A` |
| Detalhe (bochechas, laço…) | Rosa claro | `#F9A8C0` |

> As cores exatas podem variar um pouco — o importante é que sejam **consistentes
> entre todos os desenhos do mesmo personagem**.

---

## 5. Diferença entre menino e menina

A distinção precisa ser clara mesmo a 128×128 px:

| | Menino | Menina |
|---|---|---|
| **Cabelo** | Curto, estruturado | Comprido com rabo-de-cavalo ou tranças |
| **Roupa** | Camiseta + calça | Vestido simples ou camiseta + saia |
| **Cor principal** | Azul | Vermelho/rosa |

---

## 6. Lista de imagens a entregar

Entregue **cada personagem separado** (menino e menina). Nomear os arquivos exatamente
como indicado abaixo — isso facilita o treinamento automático da IA.

### 6.1 Poses estruturais (obrigatórias)

| Arquivo | Descrição |
|---|---|
| `frente.png` | Em pé, frente, postura neutra, braços ao longo do corpo |
| `costas.png` | Em pé, de costas, mesma postura |
| `perfil_dir.png` | Em pé, perfil direito |
| `sentado.png` | Sentado em cadeira simples, perfil ou 3/4 |
| `agachado.png` | Agachado, joelhos dobrados |

### 6.2 Ações (obrigatórias)

| Arquivo | Descrição |
|---|---|
| `correndo.png` | Correndo, corpo inclinado, pernas abertas, braços em movimento |
| `pulando.png` | No ar, pernas dobradas, braços levantados |
| `andando.png` | Caminhando, um pé à frente |
| `comendo.png` | Segurando colher/garfo, levando à boca |
| `bebendo.png` | Segurando copo, bebendo |
| `dormindo.png` | Deitado de lado, olhos fechados |
| `apontando.png` | Braço estendido, dedo indicador apontando para frente |
| `acenando.png` | Braço levantado, mão aberta acenando |
| `abraçando.png` | Braços abertos em "v" (posição de quem vai abraçar) |
| `chorando.png` | Em pé, lágrimas visíveis |

### 6.3 Expressões faciais (obrigatórias)
Corpo em pé neutro, só o rosto muda.

| Arquivo | Expressão |
|---|---|
| `feliz.png` | Sorriso largo, bochechas rosadas |
| `triste.png` | Boca curvada pra baixo, lágrima na bochecha |
| `bravo.png` | Sobrancelhas franzidas e inclinadas, boca fechada ou grimace |
| `assustado.png` | Olhos arregalados, boca aberta, sobrancelhas levantadas |
| `surpreso.png` | Boca em "O", sobrancelhas bem levantadas |
| `envergonhado.png` | Bochechas vermelhas grandes, olhos desviando, mão na frente do rosto |
| `cansado.png` | Olhos semicerrados, boca entreaberta com bocejo |
| `dor.png` | Sobrancelhas franzidas, olhos fechados (careta), não sorri |

### 6.4 Partes do corpo destacadas (obrigatórias)
Corpo neutro, com um círculo vermelho ou seta indicando a parte.

| Arquivo | O que mostrar |
|---|---|
| `mostra_nariz.png` | Rosto em close, nariz indicado com círculo ou seta |
| `mostra_boca.png` | Rosto em close, boca aberta e indicada |
| `mostra_orelha.png` | Perfil, orelha indicada |
| `mostra_mao.png` | Mão espalmada, dedos abertos, levantada |
| `mostra_braco.png` | Braço estendido ou dobrado, indicado |
| `mostra_pe.png` | Pé visível, indicado (personagem sentado ou levantando o pé) |
| `mostra_joelho.png` | Perna dobrada, joelho indicado com círculo |
| `mostra_barriga.png` | Mão na barriga ou círculo na região |

### 6.5 Imagens extras (desejável)

| Arquivo | Descrição |
|---|---|
| `pedindo.png` | Mão estendida para frente, palma pra cima |
| `negando.png` | Mão levantada, palma pra frente (gesto de "não/para") |
| `pensando.png` | Dedo na cabeça, olhar pra cima |
| `animado.png` | Braços levantados, sorriso grande, postura de comemoração |
| `ajudando.png` | Mão estendida para outro lado (gesto de oferecer ajuda) |

---

## 7. Formato de entrega

- **Formato**: PNG
- **Resolução**: 1024 × 1024 pixels (quadrado)
- **Fundo**: branco puro (#FFFFFF) — sem transparência
- **Margem interna**: o personagem deve ocupar ~70–80% do quadro, centrado
- **Nomenclatura**: exatamente como na tabela acima
- **Organização**: uma pasta `menino/` e uma pasta `menina/`

---

## 8. O que evitar

- Sombras projetadas ou internas
- Gradientes em qualquer elemento
- Linhas com espessura variável (linhas de pressão de caneta)
- Fundo com cor ou textura
- Dois personagens na mesma imagem (exceto `abraçando`)
- Detalhes excessivos que desaparecem em tamanho pequeno
- Roupas com padrões/estampas

---

## 9. Exemplos de referência

Pesquise no Google Imagens por:
- **"ARASAAC pictograms"** — o padrão de facto para CAA no mundo
- **"SymbolStix"** — personagem chibi consistente em thousands de símbolos
- **"flat icon people cartoon white background"** — estilo geral

O personagem ARASAAC é uma boa referência de proporções e simplicidade.
Não precisa copiar — só usar como referência de nível de detalhe aceitável.

---

## 10. Checklist final antes de enviar

- [ ] Todos os 35+ arquivos obrigatórios entregues
- [ ] Menino e menina em pastas separadas
- [ ] Todos os arquivos são PNG 1024×1024, fundo branco
- [ ] Nomes de arquivo exatamente como na tabela
- [ ] Estilo consistente entre todas as imagens (mesma espessura de contorno, mesmas cores)
- [ ] Personagem reconhecível em tamanho reduzido (teste: abra a pasta em visualização de ícones)
