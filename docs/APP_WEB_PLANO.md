# Plano — App Flutter dentro do portal (um só editor)

**Versão:** 0.4 (W1–W3 e W5 feitas; W4: tema feito, paleta dos botões aguarda o especialista)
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

### W1 — Base para produção do app web ✅ (2026-12-06)
1. ✅ **Build do Flutter dentro do Docker**: estágio `flutter` no `portal/Dockerfile` clona o Flutter na versão exata do projeto (3.44.1; não há imagem pronta dessa versão) e roda `app/tool/build_web.sh`. O `docker compose build` já compila o app; não é mais preciso compilar na máquina. `app/.dockerignore` mantém fora o `.dart_defines.json` (segredos), e o build falha se ele aparecer.
2. ✅ **Cache**: mantido o que já existe (`no-cache` com revalidação: o navegador pergunta e o nginx responde "não mudou"). Medido: 1ª abertura 4,9 s em 4G, depois 1,2–1,7 s. Publicar por versão (`/app/<versão>/`) foi descartado: ganho pequeno e risco de o motor gráfico (`canvaskit/`) e o app ficarem de versões diferentes no cache.
3. ✅ **Sessão encerrada**: no portal não existem as telas de conta do app. Sem sessão (ao abrir ou no meio do uso), a rota `/portal/sessao` mostra "Entre de novo no portal".
4. ✅ **Enviar imagem do computador**: na web a imagem escolhida é enviada na hora (`UserImageStore.uploadBytes`) e o botão já grava `image:<id>`. O editor mostra "Enviar imagem do computador" no lugar de Câmera/Galeria. A CSP de `/app/` libera `blob:` no `connect-src` (o navegador entrega o arquivo escolhido como `blob:`).
5. ✅ **Primeira abertura**: `web/index.html` mostra "Abrindo a prancha…" até o primeiro quadro do Flutter. `web/flutter_bootstrap.js` próprio, **sem service worker** (decisão 2).
6. ✅ **Prancha só abre sincronizada** (2026-12-07): no portal o banco local é só cache, então o app mostra "Carregando a prancha…" até o **primeiro sync terminar** e só então abre a prancha. Antes ela abria com o que estava no cache e podia aparecer incompleta ou desatualizada, e dava para editar antes de o resto chegar. Se o sync falhar, aparece "Não foi possível carregar a prancha" com **Tentar de novo**. Os syncs seguintes (a cada minuto e depois de cada edição) atualizam a tela sozinhos quando chega algo novo. No tablet nada muda: ele abre na hora com o que tem, porque funciona offline.

### W2 — Portal usando o app ✅ (2026-12-06)
1. ✅ Página da prancha: só o app embutido, com título, papel e uma dica ("Para editar, toque no lápis" ou, para leitor, "pode usar, mas não editar"). Editar é pelo lápis do próprio app, que não aparece para leitor.
2. ✅ App → portal (`postMessage`, mesma origem; o portal confere a origem e que veio do iframe): o app avisa o nome da prancha e o portal atualiza o título da página e da aba (ex.: renomeada no app ou no tablet). "Abrir já em edição" não foi preciso.
3. ✅ **Removidos** o player e o editor Angular (`board-player`, `board-store`, diálogos de botão/página/prancha, `color-swatches`, `speech.ts`, `pictograms.ts`, `scripts/pictogramas_portal.py`) e os estilos que só eles usavam. A página da prancha caiu de 16 kB para 4 kB.
4. ✅ Moldura: proporção de tablet deitado em telas largas; no celular em pé usa a altura da tela e mostra "A edição fica melhor num computador ou tablet" (só para quem edita).

### W3 — Lacunas do app que o editor Angular cobria ✅ (2026-12-06)
Tudo no próprio app, então vale para o tablet também.
1. ✅ **Sub-páginas no modo edição**: coluna de controles à direita da grade (setas, posição e **"+" nova sub-página**). Antes o modo edição desligava o deslizar e escondia o indicador, então nem dava para navegar entre sub-páginas editando. A sub-página nova fica na tela, vazia, até receber um botão; se sair da edição sem usar, ela some.
2. ✅ **Arrastar entre sub-páginas**: arrastando um botão, parar sobre uma seta troca de sub-página (e segue trocando enquanto ficar ali); é só soltar no lugar.
3. ✅ **Excluir página limpa os links**: botões de outras páginas e da barra lateral que levavam a ela deixam de navegar, e a mudança entra na fila do sync (teste em `board_repository_test.dart`).
4. ✅ **Atalhos no modo edição**: `Esc` cancela a seleção e, sem seleção, sai do modo edição; `Delete`/`Backspace` exclui os botões selecionados (com confirmação). O `Esc` também fecha a edição de um botão.

### W4 — Melhorias do app que valem para tablet e portal
1. ✅ **Tema Vila Azul no app** (2026-12-06), versão **"fundo claro · colorida"** do manual (`Manual_Vila_Azul.pdf`): fundo creme, ação em azul maré, texto em marinho; modo edição em terracota; seleção e arrastar em maré; aviso de edição em argila/terracota escuro. Fontes do manual empacotadas no app (licença OFL): **Barlow** nos textos e **Zilla Slab** nos títulos. Tela de boas-vindas com o **logo colorido original** e "CAA", como no portal. Paleta em `lib/core/theme/brand.dart` (as mesmas cores `--va-*` do portal). As cores das pranchas (páginas e botões) são conteúdo e não mudam.
2. **Paleta de cores dos botões revista** com o especialista: hoje só tons claros, igual para fundo e borda. Bordas fortes ajudam a separar categorias (ex.: chave de cores por classe de palavra, comum em CAA). **Aguardando o especialista.**
3. Voz: a escolha de voz no portal fica coberta pela aba Voz do app (guardada no navegador).

### W5 — Fechamento ✅ (2026-12-06)
- ✅ Documentação: `PORTAL_PLANO.md` (F5 e API), `PORTAL_DESENVOLVIMENTO.md` (seção "App web dentro do portal": build, regras `kIsWeb`/`kInPortal`, cabeçalhos, teste de navegador) e este plano.
- ✅ Testes: controlador do editor (`test/features/player/player_notifier_test.dart`: mover, trocar, entre sub-páginas, excluir vários) e teste de navegador versionado em `e2e/` (`npm run app-web`).
- ✅ CSP de `/app/` revisada: `wasm-unsafe-eval` e estilos inline (exigências do Flutter), `blob:` só para ler a imagem escolhida, moldura só na mesma origem. ✅ **Privacidade das fontes** (2026-12-07): o motor do Flutter web baixava as fontes de reserva (Roboto, ícones, emoji, outras escritas) direto do `fonts.gstatic.com`. Agora o app pede em `/fontes/` (`fontFallbackBaseUrl` em `web/flutter_bootstrap.js`) e o nginx busca no Google uma vez e guarda por 30 dias: o Google não vê quem usa o app, e emoji e outras escritas continuam funcionando. O portal também deixou de carregar os ícones do Google Fonts (pacote `material-icons` local). As CSPs não liberam mais nenhum domínio externo, e o teste de navegador confere que nenhuma requisição sai do servidor.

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
