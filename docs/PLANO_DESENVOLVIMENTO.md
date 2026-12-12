# Plano de Desenvolvimento — PIPA

**Versão:** 1.0
**Data:** 2026-06-15

---

## Decisões de produto

| Decisão | Valor |
|---|---|
| **Orientação** | Somente landscape (fixado via `SystemChrome.setPreferredOrientations`). Toda UI deve ser projetada para tela horizontal. |
| **Plataforma alvo** | Android (tablet). |

---

## Conceitos importantes (glossário técnico)

| Termo | Definição |
|---|---|
| **Prancha** | Conjunto de páginas que o usuário usa e salva. Possui configurações próprias e uma barra lateral exclusiva. |
| **Página** | Agrupa botões por tema/contexto. Tem um layout (linhas × colunas) que define quantos botões cabem por tela. |
| **Tela de botões** | Uma "folha" dentro de uma página. Uma página pode ter várias telas — o usuário navega entre elas deslizando para cima/baixo (como virar páginas de um livro físico). O número de telas cresce automaticamente conforme botões são adicionados. |
| **Slot** | Posição disponível para um botão no grid (linha, coluna, tela). Oculto no modo uso quando vazio; visível no modo edição. |
| **Botão** | Pictograma + texto associado a uma ou mais ações (vocalizar, navegar). |
| **Barra de atividades** | Área no topo da tela principal que acumula botões tocados para montar frases. |
| **Barra lateral** | Coluna persistente à **direita**, visível em todas as páginas. Cada prancha tem a sua. |

---

## Schema de dados (referência para todas as etapas)

```
Board (prancha)
  ├─ id, title, created_at, updated_at
  ├─ default_layout_rows, default_layout_cols
  ├─ show_activity_bar (bool)
  ├─ show_sidebar (bool)
  │
  ├─ Page[] (páginas)
  │    ├─ id, board_id, title, sort_order
  │    ├─ bg_color
  │    ├─ layout_rows, layout_cols (override do board; nulo = usa o do board)
  │    ├─ cover_image_ref (pictograma que representa a página)
  │    │
  │    └─ Button[] (botões)
  │         ├─ id, page_id
  │         ├─ sub_page_index  ← qual tela dentro da página (0, 1, 2...)
  │         ├─ row, col        ← posição na grade
  │         ├─ text_display    ← texto exibido no botão
  │         ├─ text_tts        ← texto falado (nulo = usa text_display)
  │         ├─ image_ref       ← caminho do pictograma (asset ou arquivo local)
  │         ├─ bg_color        ← cor de fundo do botão
  │         ├─ border_color    ← cor da borda (independente do fundo)
  │         ├─ action_vocalize (bool)
  │         └─ action_navigate_to_page_id (nullable)
  │
  └─ SidebarButton[] (botões da barra lateral)
       └─ mesmos campos de Button, sem sub_page_index/row/col (usa sort_order)
```

---

## Etapa 1 — Fundação de Dados

**Objetivo:** Schema e camada de domínio prontos para todos os módulos usarem. Nenhuma UI nesta etapa.

### Entregas

- Schema Drift completo: `boards`, `pages`, `buttons`, `sidebar_buttons`
- Entidades de domínio com `freezed`: `Board`, `Page`, `Button`, `SidebarButton`
- Repositórios locais: interface na camada de domínio + implementação Drift na camada de dados
- Seeder de desenvolvimento: prancha de teste com 2 páginas, cada uma com 2 telas de botões

### Como testar

**Testes automatizados (unit tests):**
- Criar uma prancha com 2 páginas → salvar → ler de volta → todos os campos batem
- Adicionar botão na tela 0 e botão na tela 1 de uma página → ler separados por `sub_page_index`
- Atualizar `text_tts` de um botão → confirmar que `text_display` não mudou
- Excluir uma página → confirmar que seus botões também foram excluídos (cascade)
- Criar cópia de uma página → confirmar que todos os botões foram duplicados com novo `page_id`

---

## Etapa 2 — Player MVP

**Objetivo:** Exibir e usar uma prancha. É a experiência core do app — sem ela nada mais faz sentido. Auth vem depois.

> A prancha usada nesta etapa vem do seeder (dados hardcoded). Auth será adicionada na Etapa 3.

### Entregas

**Top bar:**
- Relógio (data + hora) centralizado
- Botão de configurações à direita (drawer — ainda sem conteúdo funcional nesta etapa)

**Barra de atividades:**
- Strip horizontal que acumula pictogramas + palavras dos botões tocados
- Botão "Vocalizar" → lê a sequência de palavras acumuladas via TTS
- Botão "Limpar" → esvazia a barra

**Área de página:**
- Renderizar grid de botões no layout da página (linhas × colunas)
- Botão exibe: pictograma (se houver) + texto
- Slots vazios ficam invisíveis (não ocupam espaço visual, mas mantêm posição no grid)
- Swipe para cima/baixo troca a tela de botões (dentro da mesma página)
- Indicador de tela atual (ex: pontos ou "1/3")

**Ações dos botões:**
- Vocalizar: TTS fala o `text_tts` (ou `text_display` se `text_tts` for nulo)
- Navegar: abre a página destino
- Ambos: vocaliza e navega

**Barra lateral:**
- Coluna fixa à esquerda, 1 coluna de largura
- Botões da sidebar têm as mesmas ações que os normais
- Permanece inalterada ao navegar entre páginas

### Como testar

- Abrir app → ver a prancha de teste carregada
- Tocar um botão de vocalização → ouvir a palavra pelo TTS
- Tocar vários botões → frase vai se acumulando na barra de atividades
- Tocar "Vocalizar" na barra → ouvir a frase completa em sequência
- Tocar "Limpar" → barra de atividades esvazia
- Tocar botão de navegação → página muda; top bar e sidebar permanecem
- Em uma página com 2+ telas: deslizar para cima → ver a próxima tela de botões; deslizar para baixo → voltar
- Indicador de tela reflete a posição atual (ex: "2/3")
- Tocar botão da sidebar → executa a ação (vocaliza ou navega)

---

## Etapa 3 — Auth & Primeiro Acesso

**Objetivo:** Conta de usuário, sessão persistente, apelido do dispositivo.

> Após esta etapa, o app segue o fluxo de entrada completo dos cenários 3.1, 3.2 e 3.3 do APP_CAA.md.

### Entregas

- Configurar projeto Supabase + variáveis no app (`SUPABASE_URL`, `SUPABASE_ANON_KEY`)
- Tela de boas-vindas (primeira abertura): opções "Criar conta" e "Já tenho conta"
- Tela de cadastro: e-mail + senha
- Tela de login: e-mail + senha
- Tela de apelido: nome do vínculo app/conta (ex: "Tablet da Ana")
- Persistência de sessão: ao reabrir o app, não pede login novamente
- Guard no router: usuário não autenticado é redirecionado para boas-vindas
- Seção "Usuário" no drawer de configurações: nome, e-mail, botão de logout
- Ao abrir pela primeira vez após login: abre a prancha modelo padrão

### Como testar

- Fresh install → tela de boas-vindas
- Criar conta → inserir apelido → abre prancha modelo
- Fechar app completamente → reabrir → vai direto para prancha (sem pedir login)
- Abrir configurações → Usuário → Logout → volta para tela de boas-vindas
- Fazer login com e-mail/senha → abre prancha

---

## Etapa 4 — Editor: Pranchas e Páginas

**Objetivo:** Criar e gerenciar pranchas e páginas. Nesta etapa os botões ainda são configurados manualmente via código — a edição de botões vem na Etapa 5.

### Entregas

**Drawer de configurações (abre de baixo para cima):**
- Seção "Prancha": configurações da prancha ativa
- Seção "Página": configurações da página atual
- Seção "Usuário": (já feito na Etapa 3)

**Seção Prancha:**
- Criar nova prancha (escolher layout padrão: linhas × colunas)
- Renomear prancha
- Excluir prancha
- Trocar prancha ativa (lista de pranchas do usuário)
- Configurar visibilidade: mostrar/ocultar barra de atividades e barra lateral
- Visualizar lista de páginas da prancha

**Gestão de páginas:**
- Criar página: título, pictograma representativo, layout (ou herdar do board)
- Criar página a partir de template (cópia de página existente)
  - Título padrão: "Cópia de [nome original]"
  - Copia todos os botões
- Reordenar páginas (drag)
- Excluir página

**Seção Página:**
- Editar título
- Editar cor de fundo
- Editar layout override (linhas × colunas diferentes do padrão da prancha)

**Prancha modelo padrão:**
- Prancha pré-configurada inspirada no modelo ARASAAC de palavras essenciais em PT-BR
- Imagens do banco bundled (geradas com Flux Schnell)
- Carregada automaticamente para novos usuários na Etapa 3

### Como testar

- Criar prancha nova → define layout 4×4 → abre com 1 página vazia
- Adicionar 3 páginas → vê todas na lista
- Criar cópia de uma página → título é "Cópia de X" → botões idênticos
- Reordenar páginas → nova ordem reflete na navegação do player
- Excluir página → some da lista e não aparece mais no player
- Alterar cor de fundo de uma página → muda no player
- Alterar layout de uma página para 3×3 → grid muda no player
- Ocultar barra de atividades → desaparece no player
- Criar prancha 2 → trocar para ela → player mostra a nova prancha

---

## Etapa 5 — Editor: Botões

**Objetivo:** Criar e configurar botões — individualmente e em lote.

### Entregas

**Modo de edição:**
- Toggle nas configurações (ou gesto a definir)
- No modo edição: slots vazios ficam visíveis (indicando disponibilidade)
- Top bar indica visualmente que está em modo edição

**Editor de botão (single):**
- Tap em slot vazio → abre editor para criar botão
- Tap em botão existente → abre editor para editar
- Campos editáveis:
  - Texto exibido
  - Texto falado (TTS override; campo vazio = usa texto exibido)
  - Cor de fundo
  - Cor da borda
  - Ação: vocalizar (on/off)
  - Ação: navegar para página (selecionar página existente ou criar nova inline)
- Excluir botão (slot volta a ficar vazio/oculto no player)

**Editor de botão (lote):**
- Modo seleção múltipla: tap longo no primeiro botão → modo ativo → tap nos demais para selecionar
- Abre editor de lote com os mesmos campos do single
- Campos não alterados pelo usuário são preservados individualmente em cada botão
- Campos alterados são aplicados a todos os selecionados

**Pré-visualização:**
- Botão no modo edição para "testar" a prancha sem sair do editor
- Volta ao modo edição com um toque

### Como testar

- Criar prancha do zero → adicionar 8 botões com configurações variadas → usar no player
- Botão só com vocalização → toca → ouve a palavra; não muda de página
- Botão só de navegação → toca → muda de página; não vocaliza nem vai para barra de atividades
- Botão com os dois → toca → vocaliza E muda de página
- `text_tts` diferente do `text_display` → ouvir o texto falado, ver o texto exibido
- Criar botão que navega para nova página → página é criada → botão funciona no player
- Selecionar 4 botões → alterar cor de fundo para vermelho → todos ficam vermelhos; demais campos inalterados
- Selecionar 4 botões → alterar apenas `text_tts` → somente TTS muda; cores e textos exibidos preservados
- Excluir botão → slot fica vazio no player

---

## Etapa 6 — Banco de Imagens

**Objetivo:** Pictogramas nos botões — banco bundled + câmera e galeria.

### Entregas

**Banco bundled:**
- Assets de imagens no app (WebP, 256×256)
- Índice SQLite (Drift): busca por palavra, categoria, sinônimo
- Seletor de imagem no editor de botão: campo de busca por palavra

**Fontes do usuário:**
- Câmera: tirar foto diretamente no app e usar como imagem do botão
- Galeria: importar imagem do dispositivo
- Imagens do usuário salvas no diretório do app (`path_provider`)

**Player:**
- Botões com imagem exibem pictograma acima do texto
- Barra de atividades exibe pictograma + texto de cada botão tocado

### Como testar

- No editor de botão: buscar "comer" → ver resultado → selecionar → botão exibe pictograma no player
- Buscar "brincar" → sinônimo "jogar" também retorna resultado
- Buscar palavra inexistente → resultado vazio (sem erro)
- Tirar foto com câmera → atribuir ao botão → foto aparece no player
- Importar imagem da galeria → aparece no botão → persiste após reiniciar app

---

## Etapa 7 — Sincronização com Supabase

**Objetivo:** Pranchas salvas na nuvem; restauração em reinstalação ou novo dispositivo.

### Entregas

- Schema Postgres no Supabase espelhando o schema Drift local
- Sync automático ao abrir app (pull, se online)
- Sync automático ao fechar app (push, se online)
- Estratégia de conflito: last-write-wins por `updated_at`
- Seção "Sincronização" no drawer:
  - Status (última sync, online/offline)
  - Botão de sync manual
  - Lista de pranchas disponíveis no servidor para download
- Imagens do usuário (câmera/galeria) sincronizadas via Supabase Storage
- Imagens do banco bundled **não** são sincronizadas (já estão no app)

### Como testar

- Criar prancha → fechar app → limpar dados do app (ou reinstalar) → reabrir → login → prancha restaurada automaticamente
- Editar prancha offline → conectar à internet → sync manual → confirmar dados atualizados no Supabase Dashboard
- Criar prancha em outro login (simulando segundo dispositivo) → fazer download no primeiro → prancha aparece como cópia independente
- Editar o mesmo botão em dois "dispositivos" → versão mais recente (por timestamp) prevalece

---

## Etapa 8 — IA: Geração de Imagens Sob Demanda

**Objetivo:** Gerar pictograma para qualquer palavra via fal.ai (Flux Schnell).

### Entregas

- Integração fal.ai (Flux Schnell) no Flutter
- No editor de botão, quando busca não retorna resultado: botão "Gerar com IA"
- Campo para descrever a imagem desejada (pré-preenchido com a palavra buscada)
- Prompt template consistente com o estilo visual do banco bundled
- Fluxo de geração:
  1. Usuário toca "Gerar" → spinner de carregamento
  2. Imagem gerada é exibida para aprovação
  3. Opções: "Usar esta", "Gerar outra", "Cancelar"
- Imagem aceita: salva localmente (`path_provider`) + sincronizada via Supabase Storage

### Como testar

- Buscar palavra não existente no banco → ver opção "Gerar com IA"
- Tocar "Gerar" → imagem aparece em menos de 15 segundos
- Tocar "Gerar outra" → nova imagem diferente da anterior
- Tocar "Usar esta" → botão fica com a imagem no player
- Fechar e reabrir app → imagem persiste
- Reinstalar app → fazer login → imagem restaurada via sync

---

## Etapa 9 — Lock Mode, Sidebar Completa & Finalização

**Objetivo:** Segurança, sidebar completa, polish e preparação para distribuição.

### Entregas

**Lock mode:**
- Configurar PIN de bloqueio (4–6 dígitos)
- Prompt de PIN ao tentar abrir o editor (drawer de configurações)
- Biometria (Android BiometricPrompt) como alternativa ao PIN
- Opção de desativar o lock mode (requer PIN atual)

**Sidebar completa:**
- Edição de botões da sidebar no modo editor (mesmos campos que botões normais)
- Reordenar botões da sidebar
- Comportamento confirmado: sidebar não muda ao navegar entre páginas

**Configurações de TTS:**
- Velocidade de fala
- Tom (pitch)
- Seleção de voz: listar as vozes disponíveis no dispositivo, com destaque para pelo menos uma voz feminina e uma masculina em PT-BR
- Preview da voz selecionada (tocar uma frase de exemplo ao selecionar)

**Compartilhamento de pranchas:**
- Exportar prancha como código/link de compartilhamento
- Importar prancha de outro usuário pelo código/link
- Prancha importada é criada como cópia independente na conta do receptor

**Release:**
- App icon personalizado (substituir ícone padrão Flutter)
- Splash screen nativo
- Keystore Android para builds de release assinados
- Gerar APK de release

### Como testar

- Configurar PIN → sair do editor → tocar "Configurações" → prompt de PIN → PIN errado: não abre; PIN correto: abre
- Biometria: configurar → usar impressão digital → abre configurações
- Editar 3 botões na sidebar → navegar por 5 páginas diferentes → sidebar idêntica em todas
- Ocultar sidebar nas configurações da prancha → desaparece no player
- Alterar velocidade do TTS → vocalizar botão → fala mais rápido/lento
- Exportar prancha → obter código → logar com outra conta → importar pelo código → prancha aparece como cópia
- Gerar APK de release assinado → instalar no tablet sem Android Studio → app funciona completamente

---

## Conjugação de verbos ✅ (decidida em 2026-12-09/10, feita em 2026-12-10)

Botão com a opção **"Conjugar o verbo"** ligada abre um popup com o verbo conjugado. Vale para os botões da grade (os da barra lateral não entram na barra de frase).

**Conteúdo do popup**
- 3 tempos: passado ("comi"), presente ("como") e futuro com "vou" ("vou comer").
- 5 pessoas: eu, tu **ou** você, ele, nós, eles.
- Gerúndio e particípio, sempre (também com o filtro pelo pronome, a pedido do especialista).
- Cada opção usa o **mesmo pictograma** do botão.
- Verbos com complemento conjugam só o verbo: "tomar banho" → "tomei banho", "vou tomar banho".

**Filtro pelo pronome**
- Se a palavra imediatamente anterior na barra de frase for um pronome, o popup mostra só os 3 tempos dessa pessoa, mais o gerúndio e o particípio.
- Pronomes reconhecidos: eu; tu; você, ele, ela, a gente; nós; vocês, eles, elas.
- O pronome escrito vence a opção da prancha: com a prancha em "você" e "tu" na frase, aparecem as formas de "tu".

**Ao tocar numa forma**
- Fala só o verbo ("comi") e o coloca na barra de frase. Com "eu" antes, a frase fica "eu comi".

**Opções da prancha (conjunto de páginas)**
- **"Tu" ou "você"**: qual das duas pessoas aparece no popup.
- **"Toque longo mostra as conjugações"**:
  - Marcada: toque curto fala o verbo (como qualquer botão); toque longo abre o popup.
  - Desmarcada (padrão): toque curto abre o popup.

**Técnico**
- Campos novos: `conjugate_verb` no botão; `use_tu` e `conjugation_long_press` na prancha (app, backend, sync e `.pipa`).
- Conjugação dentro do app, sem internet: regras dos verbos regulares (com as mudanças de grafia, como "fiquei", "conheço") e tabela dos irregulares mais usados. A lista deve ser revisada pelo especialista.
- Código: `app/lib/features/player/domain/verb_conjugation.dart` (regras e tabela) e `verb_conjugation_dialog.dart` (popup). No editor do botão, a opção "Conjugar o verbo" só aparece quando o texto começa com um verbo no infinitivo; nas configurações da prancha, a seção "Conjugação de verbos".
- Botões com conjugação ligada têm um **sinal no canto** (círculo azul com reticências), para quem usa saber que há mais formas, principalmente com o toque longo ligado.
- No editor, **"Ver todas as formas"** abre a tabela antes de salvar. A opção só aparece se o texto termina como verbo (-ar, -er, -ir, ou um irregular conhecido); o app não tem dicionário, então uma palavra escrita errada ("comar") ou que só parece verbo ("mar") gera formas sem sentido, que a pessoa vê ali e desliga.
- No modo de uso, o toque longo só é registrado nos verbos com conjugação no toque longo: nos outros botões, segurar mais tempo continua falando a palavra.

**Para o especialista revisar:** a tabela de irregulares e as listas de verbos com mudança no radical ("sinto", "durmo", "sobes"), os particípios irregulares ("ganho", "pago", "aceito") e a forma do futuro de "ir" ("vou ir").

---

## Fora do escopo desta versão

- Geração de páginas/pranchas via linguagem natural (Claude API) — seção 3.x do APP_CAA.md, marcada como "não implementar ainda"
- Botões de navegação de tela dentro de uma página (navegar entre telas de botões sem swipe) — simplificado para swipe apenas no protótipo inicial
- Tamanho relativo de botão (botão ocupando múltiplas células) — listado no PRD, não está nas estórias desta versão

---

*Última atualização: 2026-06-15*
