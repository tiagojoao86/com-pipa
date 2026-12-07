# Plano — App Flutter dentro do portal (um só editor)

**Versão:** 0.2 (aprovado em 2026-12-06)
**Data:** 2026-12-06
**Prova de conceito:** branches `poc/app-web` e `poc/app-web-portal`

---

## Decisão

O portal deixa de ter um editor próprio. **Usar e editar uma prancha no portal passa a ser o próprio app**, compilado para web e aberto dentro da página da prancha. O Angular continua com o que é do portal: login, lista de pranchas, tags, compartilhar, duplicar, baixar `.pipa` e conta.

**Por quê:** o editor vai crescer (modelos de página, conjugação, o que ainda nem está no radar). Com dois editores, cada mudança no app teria que ser refeita no portal, e o funcionamento nunca seria exatamente igual. Com o mesmo código, o que entra no app aparece no portal, e melhorias feitas para o portal (como o arrastar e soltar) chegam também ao tablet.

---

## O que a prova de conceito mostrou

| Item | Resultado |
|---|---|
| Login | Pela sessão do portal, sem pedir senha (`POST /auth/session/token`, exige sessão e CSRF) |
| Banco local | O mesmo SQLite do tablet, em WebAssembly no navegador; **um banco por conta** |
| Sync | Nos dois sentidos, pelo mesmo protocolo do tablet; edição chega ao servidor em ~2 s |
| Usar | Frase, Falar/Limpar, navegação, sub-páginas |
| Editar | Editor do app com mouse; **arrastar e soltar** na grade (mouse e toque) |
| Voz | Pela Web Speech API (o `flutter_tts` na web descartava toques alternados) |
| O que é do portal | Escondido por `PIPA_PORTAL` na compilação (conta, PIN, sync, `.pipa`, troca de prancha) |
| Tamanho | ~3,9 MB transferidos na primeira vez (motor gráfico 2,4 MB + app 1,3 MB) |
| Abertura | 1ª vez: 4,9 s em 4G (10 Mbps), 9,1 s com 4 Mbps. Com cache: 1,2–1,7 s |
| Testes do app | 43 passando; o build do tablet não muda (tudo por `kIsWeb`/`kInPortal`) |

---

## Arquitetura

```
portal (Angular)                      app (Flutter web, /app/)
├─ login, lista, tags, compartilhar   ├─ player + editor (o mesmo do tablet)
├─ página da prancha  ──── iframe ───▶├─ entra com a sessão do portal
│   /pranchas/:id                     │   (/auth/session/token → JWT)
└─ conta                              ├─ banco local por conta (IndexedDB/OPFS)
                                      └─ sync /api/v1/sync (igual ao tablet)
```

- Mesma origem: o nginx serve o portal em `/`, o app em `/app/` e a API em `/api/`. O app abre num iframe da mesma origem (`X-Frame-Options: SAMEORIGIN` só em `/app/`).
- Duas regras no código do app (`lib/core/platform.dart`):
  - `kIsWeb`: **limitação técnica** do navegador (sem `dart:io`, banco em WebAssembly, imagens pela rede).
  - `kInPortal`: **regra de produto** do portal. Vem de `--dart-define=PIPA_PORTAL=true`, então o que não se aplica sai do código compilado.
- Imagens na web: pictogramas do banco pelos WebP que o nginx já serve (`/image-bank/`); imagens enviadas direto da API, autenticadas pelo cookie.

---

## Etapas

### W1 — Base para produção do app web
1. **Build do Flutter dentro do Docker**: estágio com a imagem do Flutter (versão fixa, a mesma do projeto), rodando `tool/build_web.sh`. Hoje é preciso compilar na máquina antes do `docker compose build`.
2. **Cache**: arquivos com nome fixo (`main.dart.js`, `canvaskit/`) hoje são revalidados a cada abertura. Publicar o app num caminho com a versão do build (ex.: `/app/<versão>/`) para cache longo, e o portal sempre apontar para a versão atual. Sem service worker (decisão 2).
3. **Sessão expirada no meio do uso**: hoje cairia na tela de login do app. No portal, mostrar o aviso de "entre de novo pelo portal" (a mesma tela que já existe na abertura).
4. **Enviar foto pelo navegador**: o envio do app hoje lê um arquivo local (`dart:io`). Na web, ler os bytes do arquivo escolhido e enviar na hora para `/images` (precisa estar online, o que no portal é sempre o caso). Volta a mostrar Câmera/Galeria (na web vira "Escolher arquivo").
5. **Primeira abertura**: mostrar um carregamento com a marca enquanto o app baixa (hoje fica em branco por alguns segundos).

### W2 — Portal usando o app
1. Página da prancha: mostra só o app embutido (sem "Usar"/"Editar"/"App (teste)"); editar é pelo lápis do próprio app, que não aparece para leitor.
2. Comunicação portal ↔ app (`postMessage`, mesma origem): o app avisa quando o nome da prancha mudou, para o portal atualizar o título; o portal pode pedir para abrir já em modo edição.
3. **Remover o player e o editor Angular**: `board-player`, `board-store`, diálogos de botão/página/prancha, `speech.ts`, catálogo de pictogramas gerado (`scripts/pictogramas_portal.py`). O endpoint de sync continua o mesmo.
4. Tamanho da moldura: ocupar a altura útil da tela; no celular, avisar que a edição é melhor no computador ou tablet.

### W3 — Lacunas do app que o editor Angular cobria
1. **Criar sub-página** (o app não tem; o Angular tinha um "+").
2. **Arrastar entre sub-páginas** (hoje só dentro da sub-página visível).
3. Excluir página limpando os botões que navegavam para ela: hoje o app apaga a página e os botões dela, mas os botões de outras páginas e da barra lateral continuam apontando para a página excluída (o toque não faz nada). O editor Angular já limpava.
4. Atalhos de computador no editor: `Esc` fecha, `Delete` exclui o selecionado.

### W4 — Melhorias do app que valem para tablet e portal
1. **Tema Vila Azul** no app (hoje é o azul padrão do Material).
2. **Paleta de cores revista** com o especialista: hoje só tons claros, igual para fundo e borda. Bordas fortes ajudam a separar categorias (ex.: chave de cores por classe de palavra, comum em CAA).
3. Voz: a escolha de voz no portal fica coberta pela aba Voz do app (guardada no navegador). Sai a pendência anotada na F4.

### W5 — Fechamento
- Atualizar `PORTAL_PLANO.md` (F4/F5), `PORTAL_DESENVOLVIMENTO.md` (como compilar e rodar o app web) e este plano.
- Testes: widget test do arrastar e soltar; scripts de navegador (hoje no scratchpad) versionados para os fluxos principais.
- Revisar a CSP de `/app/` (hoje libera `fonts.gstatic.com` para as fontes do Flutter; avaliar empacotar as fontes).

---

## Decisões fechadas em 2026-12-06

1. **O "Usar" Angular sai** junto com o editor: a página da prancha mostra só o app. Leitor usa a prancha mas não edita, como no tablet. Conferido na prova: para leitor o lápis vira um "olho" com o aviso de somente leitura, as abas Prancha e Página só mostram o aviso, todas as funções de edição do app recusam, e o servidor rejeita qualquer alteração de leitor.
2. **Sem modo offline no navegador**: o app web, como o portal, só funciona online. Nada de service worker; o cache da W1.2 é só para abrir mais rápido.
3. **Ordem**: W1 → W2 → W3; W4 quando houver material do especialista.

## Riscos

| Risco | Mitigação |
|---|---|
| Primeira abertura lenta em conexão ruim | Cache longo por versão (W1.2), tela de carregamento (W1.5) |
| Acessibilidade (o Flutter desenha num canvas) | Público do portal é o profissional com mouse; avaliar o modo de semântica do Flutter se surgir necessidade |
| Navegador apagar os dados locais | No portal tudo está no servidor; o banco local é só cache e é refeito no próximo sync |
| Duas pessoas editando a mesma prancha | Igual ao tablet: a última gravação vale. Os **snapshots** (discussão futura) são a rede de segurança |
| Versão do app web diferente do tablet | O build sai do mesmo commit; o protocolo de sync é o mesmo |
