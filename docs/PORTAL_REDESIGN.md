# Redesenho visual do portal — marca Vila Azul

**Data:** 2026-12-06
**Escopo:** só o `portal/` (Angular). Backend e app não mudam.
**Referência visual:** canvas "Portal CAA — redesenho com a marca Vila Azul" (telas Entrar, Pranchas e Compartilhar). As medidas e cores deste documento vêm de lá.

---

## Decisões

| Decisão | Valor |
|---|---|
| Nome do produto no portal | **CAA** (PIPA era a marca antiga). Some de toda a interface; nomes técnicos (pacotes Java, `.pipa`, `PIPA_EXPORT_KEY`, cookies) ficam como estão |
| Marca | Vila Azul, versão **fundo claro · colorida**. Logo + divisor + "CAA" em Zilla Slab. O logo nunca é redesenhado, recolorido nem recomposto |
| Fontes | **Zilla Slab** (títulos), **Barlow** (textos), **Caveat** (só pequenos destaques manuscritos). Roboto sai |
| Componentes | Continua Angular Material (M3). O visual vem do tema e de overrides, não de componentes novos |
| Acessibilidade | Alvos de toque ≥ 44px, contraste de texto ≥ 4.5:1, foco visível, tudo operável por teclado |

## Arquivos da marca (já prontos)

Vêm junto com este documento, em `portal/public/brand/`:

| Arquivo | Uso |
|---|---|
| `vila-azul-logo.png` | Logo horizontal colorido, fundo transparente (header e login) |
| `vila-azul-simbolo.png` | Símbolo isolado (aviso no rodapé da lista, estados vazios) |
| `pattern-nevoa.jpg` | Pattern neutro "tom sobre tom em azul névoa" (painel do login) |
| `icon-32.png`, `icon-180.png`, `icon-192.png` | Favicon e ícones de atalho |

Os PNGs foram recortados do PDF do manual. Quando houver os arquivos originais da designer (SVG), troque mantendo os mesmos nomes.

---

## Tokens

Criar `src/styles/_brand.scss` com as variáveis CSS abaixo em `:root`, e usá-las nos componentes no lugar de hex soltos.

```scss
:root {
  // Paleta do manual
  --va-marinho: #1A3346;        // texto principal, chips escuros
  --va-mare: #235D80;           // ação principal (botões, links)
  --va-terracota: #CB7042;      // detalhes e ilustrações (NÃO usar como texto nem como fundo de texto branco)
  --va-nevoa: #96B7C6;
  --va-argila: #D2AF99;
  --va-oliva: #7D8537;
  --va-creme: #F7F0DC;          // fundo da página

  // Derivadas (contraste conferido sobre creme)
  --va-terracota-texto: #A4532B;  // texto terracota (eyebrows, Caveat)
  --va-terracota-escuro: #8A4421; // "Sair", remover, chip de leitor
  --va-texto-2: #4A5B68;          // texto secundário
  --va-superficie: #FBF7EC;       // cartões, header, diálogos, menus
  --va-superficie-topo: #F1E8D0;  // topo dos cartões de prancha
  --va-trilho: #EFE5CB;           // fundo do filtro segmentado, chip "Só você"
  --va-borda: #E6DBC0;            // bordas suaves
  --va-borda-forte: #D9CBA8;      // borda da busca, botões redondos
  --va-borda-campo: #B9AC8C;      // borda de campos de formulário
  --va-nevoa-claro: #E3EDF1;      // avisos, item ativo do menu, chip "Compartilhada"
  --va-nevoa-texto: #1B4A66;      // texto sobre névoa claro
  --va-argila-claro: #F3E2D6;     // chip "Você é leitor"
  --va-oliva-claro: #E8EAD3;      // chip "Você é editor"
  --va-oliva-texto: #545A1F;

  --va-font-titulo: 'Zilla Slab', Georgia, serif;
  --va-font-texto: 'Barlow', system-ui, sans-serif;
  --va-font-mao: 'Caveat', cursive;

  --va-raio-cartao: 20px;
  --va-raio-campo: 14px;
}
```

---

## Etapas

Fazer na ordem. Cada etapa termina com `npm run build` sem erro e sem estourar os budgets do `angular.json` (atenção ao `anyComponentStyle` de 6 kB: estilos repetidos vão para o global).

### 1. Marca, fontes e tema

1. Copiar `public/brand/` para o projeto.
2. **Fontes self-hosted** (sem Google Fonts, pensando na CSP planejada para a F6 e na LGPD):
   `npm i @fontsource/zilla-slab @fontsource/barlow @fontsource/caveat`
   e importar só os pesos usados no `styles.scss`: Zilla Slab 500/600/700, Barlow 400/500/600, Caveat 700.
   Remover o `<link>` do Roboto no `index.html`. Manter o de Material Icons (ou trocar também por self-hosted, se preferir).
3. `index.html`: `<title>Portal CAA</title>`, favicon `brand/icon-32.png`, `apple-touch-icon` `brand/icon-180.png`, `<meta name="theme-color" content="#F7F0DC">`.
4. `styles.scss`:
   - `@use 'styles/brand'`.
   - `mat.theme(...)` com `typography: (plain-family: var(--va-font-texto), brand-family: var(--va-font-titulo))`.
   - `@include mat.theme-overrides((...))` para os tokens de sistema: `primary: #235D80`, `on-primary: #fff`, `primary-container: #E3EDF1`, `on-primary-container: #1B4A66`, `secondary-container: #E3EDF1`, `on-secondary-container: #1A3346`, `surface: #F7F0DC`, `on-surface: #1A3346`, `on-surface-variant: #4A5B68`, `surface-container-lowest: #FFFFFF`, `surface-container-low`/`surface-container`: `#FBF7EC`, `surface-container-high`: `#EFE5CB`, `outline: #B9AC8C`, `outline-variant: #E6DBC0`, `error`: manter o do Material.
   - Overrides de componentes:
     - botões: `mat.button-overrides` com `filled-container-height: 48px`, raio de pílula;
     - campos: `mat.form-field-overrides` com raio `14px` no outline;
     - diálogo: `mat.dialog-overrides` com raio `28px` e fundo `#FBF7EC`;
     - menu: `mat.menu-overrides` com raio `20px` e fundo `#FBF7EC`.
   - `body`: fundo `var(--va-creme)`, cor `var(--va-marinho)`, `font: 400 16px/1.5 var(--va-font-texto)`.
   - `h1, h2, h3`: `font-family: var(--va-font-titulo)`.
   - Classe utilitária `.sr-only`, global, em vez de repetida nos componentes.
5. Trocar "PIPA" por "CAA" na interface: títulos das rotas em `app.routes.ts` (`'Pranchas · CAA'` etc.), textos do login/cadastro e o estado vazio da lista ("As pranchas criadas no app CAA aparecem aqui depois de sincronizar.").

**Pronto quando:** o portal todo já usa as fontes e cores novas, mesmo antes das telas mudarem, e não sobra "PIPA" na interface (`grep -rn PIPA src` só acha `.pipa`).

### 2. Header e menu da conta (`layout/shell.*`)

- Toolbar: fundo `--va-superficie`, borda inferior `--va-borda`, conteúdo centralizado em `max-width: 1200px` com `padding: 14px 32px`.
- Marca: `<a routerLink="/pranchas" aria-label="Portal CAA — início">` com `<img src="brand/vila-azul-logo.png" alt="Vila Azul" height="44">` + divisor vertical (1px × 32px, `--va-borda-forte`) + `<span>CAA</span>` (Zilla Slab 700, 22px, `letter-spacing: .04em`, marinho).
- Nav "Pranchas": pílula, ativo com fundo `--va-nevoa-claro` e texto marinho 600.
- Botão da conta: pílula branca com borda `--va-borda` e altura ≥ 44px. Dentro: avatar redondo de 32px com fundo `--va-terracota-texto` (#A4532B; a terracota pura não dá contraste com letra branca) e a inicial em Zilla Slab 700 branca, depois o nome e o `expand_more`.
  - Com o menu aberto (`[aria-expanded="true"]`, que o `matMenuTrigger` já põe): borda `--va-mare`, fundo `--va-nevoa-claro`, seta girada 180°.
- `mat-menu` (largura 300px):
  - Cabeçalho com avatar de 44px, nome em Zilla Slab 700 18px e e-mail 14px em `--va-texto-2`.
  - Divisor, "Meus dados" (`person`), "Trocar senha" (`lock`), divisor, "Sair" (`logout`) em `--va-terracota-escuro`.
  - Itens com 48px de altura e raio 12px.
- `.content`: `max-width: 1200px; padding: 48px 32px 80px` (no celular, `24px 16px 48px`).

**Pronto quando:** o menu abre e fecha por clique e por teclado (Enter, setas, Esc) e mostra nome e e-mail reais.

### 3. Lista de pranchas (`features/boards/boards-page.*`)

A tabela vira uma **grade de cartões**. A lógica de filtro, busca, carregamento e erro continua a mesma.

**Cabeçalho da página**
- Linha pequena em Caveat 700 26px, `--va-terracota-texto`: `oi, {{ auth.displayName() }}!`
- `h1` "Suas pranchas" em Zilla Slab 700 44px.
- Subtítulo em `--va-texto-2`, 17px: "Tudo o que você usa no tablet, guardado aqui. Abra, compartilhe ou faça uma cópia para adaptar."
- À direita, dois contadores (cartão `--va-superficie`, borda, raio 16px): número em Zilla Slab 700 28px + rótulo 14px. Um mostra as pranchas da conta (`role === 'OWNER'`, rótulo "suas"); o outro, as compartilhadas com ela (rótulo "com você"). São `computed()` sobre `boards()`.

**Filtros**
- O `mat-button-toggle-group` vira um controle segmentado:
  - trilho `--va-trilho`, raio pílula, `padding: 4px`;
  - cada opção com altura 44px, 600 15px e a contagem ao lado em opacidade .75;
  - opção selecionada com fundo **marinho** e texto branco.
  Pode continuar sendo `mat-button-toggle` estilizado, ou `<button role="tab">` simples. O que importa é manter `aria-pressed`/`aria-selected`.
- Busca: campo em pílula de 48px, fundo branco, borda `--va-borda-forte` de 1.5px, ícone de lupa à esquerda e `flex: 0 1 360px`. Não precisa ser `mat-form-field`; um `<label>` + `<input type="search">` resolve e fica mais leve.

**Grade**
`display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 24px;`

**Cartão** (`<article>`, fundo `--va-superficie`, borda `--va-borda`, raio 20px, `overflow: hidden`)
1. **Topo** (fundo `--va-superficie-topo`, borda inferior, `padding: 18px 12px 16px 20px`):
   - `h2` com o nome da prancha em Zilla Slab 700 24px;
   - "De {{ ownerName || ownerEmail }}" em 14px, só quando `role !== 'OWNER'`;
   - à direita, botão redondo "⋯" de 44px (`more_vert`), com `aria-label="Mais ações para {{ title }}"`.
   - Não há miniatura: só o nome. Se um dia houver miniatura da tela inicial, ela entra aqui.
2. **Corpo** (`padding: 16px 20px 20px`, coluna com `gap: 14px`):
   - Linha com o chip de compartilhamento e "Atualizada {{ updatedAt | date: "dd/MM 'às' HH:mm" }}" em 14px.
   - Chips (pílula, 14px 600, ícone de 14–16px):

     | Situação | Texto | Fundo / texto | Ícone |
     |---|---|---|---|
     | `OWNER` e não `shared` | Só você | `--va-trilho` / `#3B4A55` | `lock` |
     | `OWNER` e `shared` | Compartilhada | `--va-nevoa-claro` / `--va-nevoa-texto` | `group` |
     | `EDITOR` | Você é editor | `--va-oliva-claro` / `--va-oliva-texto` | `edit` |
     | `VIEWER` | Você é leitor | `--va-argila-claro` / `--va-terracota-escuro` | `visibility` |

   - Ações, alinhadas no pé do cartão (`margin-top: auto`):
     - **"Abrir prancha"**: botão principal ocupando o resto da largura (`flex: 1`), altura 48px, fundo `--va-mare`, texto branco 600 16px.
     - **Compartilhar**: só para `OWNER`. Botão redondo de 48px só com ícone (`person_add`), borda `--va-mare` de 1.5px e ícone `--va-mare`. Tem `aria-label="Compartilhar {{ title }}"` e `matTooltip="Compartilhar"`. Abre o `ShareDialog` como hoje.

**Menu "⋯"** (os endpoints já existem no backend; falta só o `BoardsApi`)
- Todos os papéis:
  - "Duplicar" (`content_copy`): `POST /api/v1/boards/{id}/duplicate`. Inserir a cópia no topo da lista e mostrar o snackbar "Cópia criada: {{ title }}".
  - "Baixar arquivo .pipa" (`download`): `<a mat-menu-item [href]="'/api/v1/boards/' + id + '/export.pipa'" download>`. É GET e na mesma origem, então o cookie de sessão vai sozinho.
- `OWNER`: divisor e "Excluir prancha" (`delete`, `--va-terracota-escuro`). Usa o `ConfirmDialog` com o texto "\"{{ title }}\" será excluída para você e para todas as pessoas com quem foi compartilhada. Não dá para desfazer." Depois chama `DELETE /api/v1/boards/{id}` e remove o cartão da lista.
- `EDITOR`/`VIEWER`: divisor e "Sair da prancha" (o fluxo que já existe).
- Adicionar ao `BoardsApi`: `duplicate(id, title?)` e `delete(id)`.

**"Abrir prancha"**
A tela de visualização é da F4 e ainda não existe. Criar a rota `pranchas/:id` com uma página provisória: título da prancha, botão "Voltar" e o texto "A visualização da prancha no navegador está chegando. Por enquanto, use a prancha no app." Quando a F4 entrar, a rota já está no lugar.

**Estados**
- Carregando: spinner centralizado.
- Erro: ícone, mensagem e "Tentar de novo".
- Sem pranchas: o caso abaixo.
- Busca sem resultado: caixa com borda tracejada `--va-borda-forte`, raio 24px, título "Nenhuma prancha com esse nome" e o texto "Confira a grafia ou limpe a busca."

Os quatro estados ficam com o mesmo visual (fundo `--va-superficie`). O "Sem pranchas" ganha o símbolo da Vila Azul acima do título, sem alterar o símbolo.

**Rodapé da lista**
Caixa `--va-superficie` com o símbolo (48px, `alt=""`), o título "Mais ações no menu de cada prancha" e o texto "Duplicar para a sua conta, baixar o arquivo .pipa para backup, excluir ou sair de uma prancha compartilhada." É opcional: pode sair se ficar redundante.

**Pronto quando:**
- Filtro, busca, duplicar, baixar, excluir e sair funcionam.
- Um leitor vê só "Abrir" e o menu, sem compartilhar nem excluir.
- Em 360px de largura os cartões ficam em uma coluna e nada transborda.

### 4. Entrar e Criar conta (`features/auth/*`)

As duas telas dividem o mesmo layout. Criar `features/auth/auth-frame.ts`, um componente com `<ng-content>`, para não duplicar estilos (o budget de 6 kB por componente é apertado).

- Layout: duas colunas com `flex-wrap: wrap`, cada uma `flex: 1 1 520px`, altura mínima de 100vh. No celular, o painel do pattern vai para cima e fica mais baixo (`min-height: 240px`, `padding: 24px`).
- **Painel esquerdo:** fundo `#96B7C6` com `url(/brand/pattern-nevoa.jpg)` e `background-size: 900px auto`. O manual permite pôr elementos sobre o pattern neutro, desde que maiores que o desenho dele, então o texto fica sobre um cartão creme (`--va-creme`, raio 28px, `padding: 36px`, `max-width: 520px`) alinhado embaixo. O cartão tem:
  - "que bom te ver por aqui" em Caveat 700 28px, `--va-terracota-texto` (no cadastro: "boas-vindas!");
  - "Suas pranchas guardadas e prontas para compartilhar." em Zilla Slab 700 40px;
  - três itens com marcador redondo em `--va-mare` e `check` branco:
    - "O que você edita no tablet aparece aqui, e vice-versa."
    - "Compartilhe com a família, a escola ou quem acompanha você."
    - "Faça uma cópia de qualquer prancha e adapte do seu jeito."
  - Esse painel é decorativo para leitores de tela: `aria-hidden` no fundo, mas o texto continua legível.
- **Coluna do formulário** (`max-width: 440px`, centralizada, `gap: 28px`):
  - Logo (72px de altura) + divisor + "CAA" (Zilla Slab 700 28px).
  - `h1` "Entrar" em Zilla Slab 700 40px e o subtítulo "Use o mesmo e-mail e senha do app CAA." em 17px.
  - Aviso de sessão expirada (`role="status"`): fundo `--va-nevoa-claro`, texto `--va-nevoa-texto`, raio 14px, ícone `schedule` e o texto "Sua sessão expirou. Entre de novo para continuar."
  - Erro: mesmo formato, com as cores de erro do tema.
  - Campos: o `mat-form-field` outline continua, com raio 14px e 52px de altura.
  - Botão "Entrar": pílula de 54px, `--va-mare`, ocupando a largura toda.
  - Abaixo, divisor e "Ainda não tem conta?" com o botão contornado "Criar conta" em pílula de 50px, largura toda.
  - **Não** incluir "Esqueci a senha" ainda: a rota só chega na F6. Deixar um comentário no template marcando o lugar.
- No cadastro, mesma estrutura, com `h1` "Criar conta", o texto de apoio atual e, embaixo, "Já tem conta?" com o botão "Entrar".

**Pronto quando:** as duas telas ficam iguais ao canvas no desktop, empilham bem no celular, e o fluxo `?expirou=1&voltar=` continua funcionando.

### 5. Diálogo de compartilhar (`features/boards/share-dialog.*`)

- `panelClass: 'va-dialog'`, largura 600px (`maxWidth: calc(100vw - 32px)`), raio 28px, `padding: 36px` no desktop e 24px no celular.
- Cabeçalho:
  - "COMPARTILHAR" em 14px 600, caixa alta, `letter-spacing: .08em`, `--va-terracota-texto`;
  - nome da prancha como `h2 mat-dialog-title` em Zilla Slab 700 32px;
  - botão "Fechar" redondo de 44px, fundo `--va-trilho`, ícone `close`, que fecha com o mesmo resultado de "Concluído".
- Formulário:
  - rótulo "Adicionar pessoa pelo e-mail";
  - na mesma linha (com quebra), campo de e-mail, select de permissão e "Adicionar" (pílula `--va-mare`);
  - embaixo, o texto: "Se a pessoa ainda não tiver conta, ela recebe a prancha assim que se cadastrar com esse e-mail."
- Rótulos das permissões **só neste diálogo**: `EDITOR` → "Pode editar", `VIEWER` → "Só visualizar". Os chips da lista continuam usando editor/leitor.
- **"Quem tem acesso"** (`h3` em Zilla Slab 600 20px):
  - **Primeira linha: o dono, que é a conta logada** (só o dono abre este diálogo). Mostra o avatar (mesmo do header) com a inicial, "{{ nome }} (você)", o e-mail embaixo e o chip "Dono" (fundo marinho, texto branco).
  - Depois, um item por membro:
    - avatar de 40px com a inicial do e-mail, a cor escolhida por hash do e-mail entre `--va-mare`, `--va-oliva-texto` e `--va-terracota-texto`, todas com contraste ≥ 4.5:1 para a letra branca;
    - o **e-mail** em 600;
    - select de permissão com 44px de altura;
    - botão de remover (`person_remove`, `--va-terracota-escuro`) com `aria-label` e tooltip.
  - Linhas separadas por borda `--va-borda`.
  - **Não mostrar nome nem "convite pendente":** a API não diz se o e-mail tem conta, de propósito (ver "Segurança e LGPD" no `PORTAL_PLANO.md`). O canvas mostra nomes e um convite pendente, mas isso foi só ilustração.
- Caixa de ajuda (fundo `--va-nevoa-claro`, ícone `info`): "**Pode editar:** muda páginas e botões. **Só visualizar:** usa no tablet e pode fazer uma cópia, mas não altera a sua."
- Rodapé: "Concluído", pílula de 48px com fundo **marinho**.

**Pronto quando:** adicionar, mudar a permissão e remover continuam funcionando, o foco abre no campo de e-mail, e Esc fecha o diálogo.

### 6. Meus dados e Trocar senha (`features/account/*`)

Sem redesenho próprio, só alinhar ao resto:
- `h1` em Zilla Slab 700 40px;
- o formulário num cartão `--va-superficie` com borda `--va-borda` e raio 20px;
- botão "Salvar" em pílula `--va-mare` de 48px.

O `ConfirmDialog` herda o tema. O botão destrutivo dele usa `--va-terracota-escuro`.

### 7. Revisão final

- [ ] `npm run build` sem avisos de budget.
- [ ] Nenhum hex solto nos `.scss` de componente: tudo via `--va-*` ou tokens do Material.
- [ ] Navegação só por teclado em todas as telas, com foco visível (anel `--va-mare` de 2px com offset de 2px).
- [ ] Larguras de 360px, 768px e 1440px sem quebra nem rolagem horizontal.
- [ ] Contraste: texto secundário `#4A5B68` e terracota de texto `#A4532B` sobre `#FBF7EC`/`#F7F0DC` passam de 4.5:1. Terracota pura `#CB7042` nunca é usada como texto nem como fundo de texto branco (dá só 3.1–3.5:1).
- [ ] O logo aparece só nos dois lugares previstos (header e login/cadastro), sem efeitos, sombra ou contorno, e sempre sobre fundo claro.
- [ ] `grep -rn "PIPA" src` só encontra `.pipa`.

---

## Fora do escopo

- Contagem de pessoas no chip ("Compartilhada · 3 pessoas"): o `BoardSummary` não traz esse número. Se quiser, é uma mudança pequena no backend (`memberCount`), em outra tarefa.
- Visualização real da prancha (F4) e editor (F5).
- "Esqueci a senha" (F6).
