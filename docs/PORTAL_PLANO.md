# Plano — Backend próprio + Portal Web (substituindo o Supabase)

**Versão:** 0.3
**Data:** 2026-11-30

---

## Decisões tomadas

| Decisão | Valor |
|---|---|
| Backend | **Java 21 + Spring Boot 3 + PostgreSQL**, substituindo o Supabase **também no app** |
| Portal (front) | **Angular** para o portal (lista, compartilhar, conta); usar e editar a prancha é o **próprio app compilado para web**, dentro do portal (`APP_WEB_PLANO.md`) |
| Login | **O mesmo do app** (e-mail + senha). Uma conta serve para os dois |
| Origem única | nginx serve o Angular e repassa `/api/**` ao Spring. Mesmo domínio, sem CORS |
| Repositório | Único: `app/`, `backend/`, `portal/`, `deploy/`, `docs/` |
| Compartilhamento | **Livre, de conta para conta**, por prancha, com permissão de **editor** ou **leitor**. Não existem papéis de paciente, terapeuta ou fono |
| Sincronização | **Nos dois sentidos**: o que é editado no app aparece no portal e vice-versa, inclusive pranchas compartilhadas |
| Cópias | Qualquer prancha a que a conta tem acesso pode ser **duplicada**. Não existe seção de "modelos": pranchas são pranchas, e o usuário dá o nome que quiser |

---

## Arquitetura

```
                   ┌──────────────── docker compose ────────────────┐
navegador / app ──▶│ nginx :443 (TLS)                                │
                   │  ├─ /         → arquivos estáticos do Angular   │
                   │  └─ /api/**   → backend:8080 ──▶ postgres:5432  │
                   │                       └──────▶ volume de imagens│
                   └─────────────────────────────────────────────────┘
```

- Só a porta do nginx é exposta; backend e Postgres ficam na rede interna do Compose.
- Cada serviço roda no **seu próprio container** (nginx, backend, postgres). A origem é única, mas o Docker consegue monitorar e reiniciar cada um.
- Em desenvolvimento: `ng serve` com `proxy.conf.json` repassando `/api` para `localhost:8080`, imitando a mesma origem.

### Autenticação

| Cliente | Mecanismo |
|---|---|
| Portal (navegador) | **Sessão em cookie `HttpOnly; Secure; SameSite=Lax`** + proteção CSRF (`CookieCsrfTokenRepository`, que o `HttpClient` do Angular envia sozinho). Nenhum token fica acessível ao JavaScript |
| App (tablet) | **JWT**: access token curto (15 min) + refresh token com rotação, guardado no `flutter_secure_storage` |

As duas formas usam a mesma tabela `users` e o mesmo BCrypt.

### Stack

| Camada | Escolha |
|---|---|
| Backend | Spring Boot 3 — Web, Security, Data JPA, Validation, Mail · Flyway · Maven |
| Banco | PostgreSQL 16 |
| Portal | Angular (versão estável atual), standalone components, Angular Material ou CDK para drag-and-drop do editor |
| Arquivos | Interface `FileStorage`: volume local na v1, S3-compatível (R2/MinIO) depois |
| Testes | JUnit 5 + Testcontainers (Postgres real) · Angular: testes de componente + Playwright para fluxos principais |

---

## Modelo de compartilhamento

- Toda prancha tem **um dono** (quem criou) e pode ser compartilhada com outras contas **pelo e-mail**.
- Permissões por prancha:

| Ação | Dono | Editor | Leitor |
|---|:-:|:-:|:-:|
| Usar no app / visualizar no portal | ✅ | ✅ | ✅ |
| Duplicar para a própria conta | ✅ | ✅ | ✅ ¹ |
| Editar páginas, botões, barra lateral, configurações | ✅ | ✅ | — |
| Compartilhar, mudar permissões, remover pessoas | ✅ | — ² | — |
| Excluir a prancha (some para todos) | ✅ | — | — |
| Sair da prancha (remove o próprio acesso) | — | ✅ | ✅ |

¹ Decidido: leitor pode duplicar. ² Decidido: só o dono compartilha.

- Compartilhar com um e-mail **sem conta** cria um convite pendente. Quando a pessoa se cadastra com esse e-mail, a prancha já aparece para ela.
- A conta logada no app **sincroniza tudo o que tem acesso**: as próprias pranchas e as compartilhadas com ela. Uma prancha de **leitor** funciona normalmente no app, mas a edição fica bloqueada, com um aviso de "somente leitura".
- Ao perder o acesso, a prancha some do app no próximo sync.

### Duplicar
Copia a prancha inteira (páginas, botões, barra lateral e configurações) com novos IDs e remapeia os links de navegação entre páginas. A cópia pertence a quem duplicou e é independente da original. As imagens não são copiadas fisicamente; a cópia passa a referenciar os mesmos arquivos (ver "Imagens").

---

## Modelo de dados

```
users              id uuid, email (único), password_hash, nickname,
                   email_verified_at, created_at, updated_at, deleted_at
refresh_tokens     id, user_id, token_hash, device_name, expires_at, revoked_at
password_resets    id, user_id, token_hash, expires_at, used_at

boards             id uuid, owner_id → users, title, default_layout_rows/cols,
                   show_activity_bar, show_sidebar, ...
                   + colunas de sync (abaixo)
board_members      board_id, email, user_id (nulo = convite pendente), role (EDITOR | VIEWER),
                   invited_by, created_at   (o dono não fica aqui; está em boards.owner_id)
spring_session*    sessões do portal (Spring Session JDBC)

pages              id uuid, board_id, ... (mesmas colunas de hoje) + sync
buttons            id uuid, board_id, page_id, ... (mesmas colunas)  + sync
sidebar_buttons    id uuid, board_id, ...                            + sync

images             id uuid, sha256 (único), content_type, size, created_by, created_at
board_images       board_id, image_id    (quais pranchas usam qual imagem)

-- Colunas de sync em boards, pages, buttons e sidebar_buttons:
   version     bigint   -- valor de uma sequência global, atualizado a cada alteração
   updated_at  timestamptz
   updated_by  uuid → users
   deleted_at  timestamptz  -- exclusão "lógica" (tombstone), nunca apaga de verdade no sync
```

- `buttons` e `sidebar_buttons` ganham `board_id` (hoje só têm `page_id`). Assim toda checagem de permissão é feita por prancha, numa consulta simples.
- Os IDs continuam sendo **gerados no cliente** (UUID), o que permite criar coisas offline no app.
- **Toda** leitura e escrita passa por um serviço de permissão (`BoardAccessService`). Testes automatizados devem garantir que uma conta nunca lê nem altera prancha a que não tem acesso.

### Imagens
- Arquivos guardados pelo **hash do conteúdo** (sha256). A mesma imagem enviada duas vezes fica gravada uma vez só, e cópias de prancha não duplicam arquivos.
- Uma conta pode baixar uma imagem se tiver acesso a **alguma prancha** que a usa (`board_images`).
- Pictogramas do banco embutido no app continuam como referência de asset (`assets/image-bank/...`) e não passam pelo servidor.

---

## Sincronização (nova)

O sync atual (envia tudo e apaga do servidor o que o tablet não tem) **não funciona com várias pessoas editando**: um tablet apagaria o que outra pessoa criou no portal. Ele é substituído por um **sync incremental, registro a registro**.

### Princípios
1. **Offline-first continua**: o app edita localmente e envia depois.
2. Cada registro tem um `version` dado pelo servidor. O cliente guarda o maior `version` que já recebeu (**cursor**).
3. Exclusão = marcar `deleted_at` (tombstone), para que a exclusão também se propague.
4. Conflito (duas pessoas alteraram o mesmo registro): **vale a última alteração que chegou ao servidor**, registro a registro. Alterações em registros diferentes nunca se perdem.

### Protocolo

**Pull**: `GET /api/v1/sync/changes?cursor=1234`
```json
{
  "cursor": 1301,
  "boards":   [ { "id": "...", "role": "EDITOR", "data": { ... }, "deleted": false } ],
  "pages":    [ ... ],
  "buttons":  [ ... ],
  "sidebarButtons": [ ... ],
  "revokedBoards": [ "board-id-que-perdi-acesso" ]
}
```
- Devolve só o que mudou depois do cursor, em todas as pranchas acessíveis.
- Quando a conta **ganha acesso** a uma prancha, ela vem completa.
- Paginado (ex.: 500 registros por resposta, com `hasMore`).

**Push**: `POST /api/v1/sync/push`
```json
{ "changes": [ { "entity": "button", "id": "...", "op": "upsert", "data": { ... } },
               { "entity": "page",   "id": "...", "op": "delete" } ] }
```
- O servidor confere a permissão de **cada** alteração. Alteração em prancha de leitor é rejeitada e informada na resposta.
- Resposta traz, por item, `ok` + novo `version`, ou `rejected` + motivo.

### No app
- Nova tabela local **`outbox`**: cada edição local gera uma entrada, enviada no próximo push e removida quando o servidor confirma.
- Colunas novas nas tabelas Drift: `version`, `deletedAt`, e `role` em `boards`. Migration **v3 → v4**.
- Ciclo de sync: push do outbox → pull a partir do cursor. Dispara ao abrir o app, ao voltar a ficar online, depois de editar (com atraso de alguns segundos) e periodicamente.
- Pranchas com `role = VIEWER`: o editor e o "+" de slot vazio ficam desativados, com o aviso "somente leitura".

### No portal
- Desde 2026-12-06 o portal usa o **próprio app** (Flutter web) para usar e editar: mesmo outbox e mesmo sync do tablet, com um banco local por conta no navegador (`APP_WEB_PLANO.md`).
- Atualização em tempo real (ver o que outra pessoa está editando no mesmo instante) **fica fora da v1**. O portal recarrega as mudanças ao abrir a prancha e periodicamente. Se outra pessoa alterou o mesmo item, o portal avisa e mostra a versão nova.

### Casos de borda já mapeados
- **Duas pessoas põem botões no mesmo slot**: o servidor aceita os dois e o cliente move o segundo para o próximo slot livre (ou o mostra com indicação de conflito para o editor resolver).
- **Página excluída enquanto outra pessoa edita um botão dela**: a página é removida e o botão órfão é descartado.
- **Link de navegação para página excluída**: o botão perde a ação de navegar.

---

## API (`/api/v1`)

| Método | Rota | Uso |
|---|---|---|
| POST | `/auth/register` · `/auth/login` · `/auth/refresh` · `/auth/logout` | Conta e tokens (app). O portal usa `/auth/login` com sessão |
| POST | `/auth/forgot-password` · `/auth/reset-password` | Redefinição de senha por e-mail |
| GET/PATCH/DELETE | `/me` | Perfil, apelido, exclusão da conta (LGPD; `DELETE` pede a senha no corpo) |
| GET | `/sync/changes` · POST `/sync/push` | Sync incremental (app) |
| GET | `/boards` | Lista: minhas + compartilhadas comigo (com o papel) |
| POST | `/boards` | Prancha nova com a primeira página (botão "Nova prancha" do portal, que abre em seguida no app) |
| GET/DELETE | `/boards/{id}` | Nome e papel da conta · excluir (só o dono). Renomear é pelo app (sync) |
| POST | `/boards/{id}/duplicate` | Duplicar |
| GET/POST/PATCH/DELETE | `/boards/{id}/members` | Compartilhar por e-mail, mudar papel, remover |
| DELETE | `/boards/{id}/members/me` | Sair da prancha |
| PUT | `/boards/{id}/tags` | Tags **pessoais** da conta nesta prancha (qualquer papel; ninguém mais vê; até 10 tags de até 30 letras). Vêm em `tags` na lista `/boards`. Só o portal usa: não entram no sync |
| ~~CRUD~~ | ~~`/boards/{id}/pages` · `/pages/{id}/buttons` · `/boards/{id}/sidebar-buttons`~~ | Não foi preciso: o portal usa o próprio app, que grava por `POST /sync/push` |
| POST | `/auth/session/token` | Troca a sessão do portal por tokens do app (o app web dentro do portal entra sem pedir senha). Exige sessão e CSRF |
| POST | `/images` · GET `/images/{id}` | Upload (deduplicado por hash) e download com checagem de acesso |
| GET | `/boards/{id}/export.pipa` | Download do `.pipa` no mesmo formato do app |

### Arquivo `.pipa`
O formato atual (`export_service.dart`: `"PIPA"` + versão + IV + AES-256-CBC do JSON, chave `PIPA_EXPORT_KEY`) será implementado também em Java, para que o `.pipa` baixado no portal seja importado pelo app sem mudanças. Ele continua útil para backup e para enviar uma prancha a quem ainda não tem conta.

---

## Portal Angular — telas

| Tela | O que faz |
|---|---|
| Entrar · Cadastro · Esqueci a senha | Mesma conta do app |
| **Pranchas** | Lista única com filtro "minhas / compartilhadas comigo", busca por nome, papel de cada uma, ações: abrir, duplicar, compartilhar, baixar `.pipa`, excluir/sair |
| **Prancha** (usar e editar) | O próprio app do tablet, compilado para web e aberto na página da prancha (`APP_WEB_PLANO.md`). Leitor usa mas não edita, como no tablet |
| Visualizar | Prévia da prancha como no tablet, com fala pelo navegador (Web Speech API) para testar |
| Compartilhar | Adicionar e-mail + papel, listar pessoas, mudar papel, remover |
| Conta | Apelido, trocar senha, excluir conta |

Para o editor web mostrar os pictogramas do banco, o portal precisa ter acesso às mesmas imagens que vão no APK. Elas serão servidas como arquivos estáticos pelo nginx, gerados a partir de `app/assets/image-bank/`.

---

## Mudanças no app Flutter

1. `ApiAuthRepository` no lugar do `SupabaseAuthRepository` (a interface `AuthRepository` já existe; telas não mudam).
2. Tokens no `flutter_secure_storage` + renovação automática (interceptor HTTP).
3. Migration Drift v4: `role` em `boards`, tabela `outbox`, tabela `sync_meta` (cursor e conta dona dos dados). `board_id` nos botões não foi necessário: a fila guarda a prancha de cada alteração.
4. Repositórios locais passam a registrar cada edição no `outbox`.
5. Novo `SyncService` (push do outbox + pull incremental).
6. Modo somente leitura para pranchas de leitor.
7. Tela de compartilhamento no app (opcional na v1, já que o portal faz isso).
8. Remover `supabase_flutter`.

## Uso sem conta (F3.1)

O app tem que funcionar sem conta, como diz o PRD (offline-first): a pessoa baixa e já sai usando. A conta é opcional e serve só para sincronizar e compartilhar. Decidido em 2026-12-01.

### Estados do app

| Estado | Como chega | Sincroniza? |
|---|---|---|
| **Sem conta** | "Usar sem conta" na tela inicial, ou depois de sair da conta | Não |
| **Com conta** | Entrar ou criar conta | Sim |

A tela inicial oferece **Entrar**, **Criar conta** e **Usar sem conta**. Sem conta, Configurações → Usuário/Sincronização mostram "Entre para sincronizar e compartilhar".

### Prancha inicial

- Criada **no próprio app**, offline, quando o tablet está **sem conta e sem nenhuma prancha**: na primeira vez que o app abre, ou se a pessoa excluir tudo.
- O conteúdo fica num arquivo próprio (`app/lib/features/board/starter_board.dart`), fácil de trocar. Por enquanto é provisório, com os pictogramas embarcados. O vocabulário definitivo será definido com o especialista.
- Fica marcada como "inicial, nunca editada" até a primeira edição.
- Contas criadas pelo portal **não** ganham prancha inicial.

### Sair da conta

**Sair apagando do aparelho** (2026-12-12): a janela "Sair da conta?" tem a caixa "Apagar também as pranchas deste aparelho", desmarcada por padrão. Marcada, o app apaga do tablet as pranchas, as fotos e a fila de envio, e volta com a prancha inicial. Nada é enviado ao servidor: as pranchas continuam na conta e no portal, e voltam quando a pessoa entrar de novo. Alterações ainda não enviadas (sem internet) são perdidas, e a janela avisa em vermelho. Serve para tablet devolvido, emprestado ou vendido.

- **Nada é apagado.** As pranchas, inclusive as compartilhadas com a conta, ficam no tablet e o app passa ao estado sem conta.
- Pranchas compartilhadas viram cópias locais editáveis, o que é coerente com a regra "leitor pode copiar".
- O tablet guarda **qual conta saiu** (`last_account_id`) para reconhecer as pranchas quando ela voltar.

### Entrar com pranchas no tablet

Antes do primeiro sync da conta, o app classifica cada prancha local:

1. **Mesma prancha da conta, sem alteração local** (mesmo id, nenhuma edição desde a saída): volta a sincronizar normalmente, sem perguntar.
2. **Prancha inicial nunca editada**: é descartada se a conta já tem pranchas. Numa conta vazia, vai para a conta.
3. **Pranchas não vinculadas à conta**: criadas sem conta, editadas depois de sair, ou vindas de outra conta que usou o tablet.

Para as do caso 3:

- **Vão direto para a conta, sem perguntar**, só no caso óbvio: o tablet nunca teve conta e a conta que entra está vazia (quem usava sem conta acabou de criar a conta).
- **Em qualquer outro caso, o app pergunta:** "Existem N pranchas neste tablet que não estão vinculadas à sua conta. Deseja importá-las para a sua conta ou removê-las do tablet?"
  - **Importar**: cada prancha vai para a conta como prancha nova (regras abaixo).
  - **Remover**: elas são apagadas do tablet. Se vieram de outra conta, continuam intactas lá. Se a conta ficar sem nenhuma prancha, uma prancha inicial nova é criada.
  - O aviso informa quantas alterações nunca enviadas há entre elas, já que remover perde essas alterações.

Ao importar uma prancha para a conta:

- Se o tablet já teve conta, ela ganha **ids novos** (prancha, páginas e botões), então a original no servidor continua intacta. Num tablet que nunca teve conta, os ids são mantidos, porque nada dele existe no servidor.
- Se o nome coincidir com o de uma prancha da conta, vira **"Nome (versão local)"**.
- As imagens `image:<id>` voltam a ser o arquivo em cache e são reenviadas pela conta nova. O servidor não guarda cópia duplicada, porque deduplica por sha256. O reenvio é necessário porque outra conta não pode usar a imagem original.

Em todos os casos:

- O pull é feito do zero (cursor zerado), para trazer papéis e conteúdo atualizados.
- **Exclusões feitas sem conta não são enviadas.** Uma prancha da conta apagada no tablet enquanto estava sem conta volta no próximo sync.

### Implementação

- `sync_meta`:
  - `account_id` = conta atual (vazio = sem conta);
  - `last_account_id` = última conta que saiu;
  - `starter_board_id` (some ao editar a prancha inicial).
- "Alterada desde a saída" = tem entrada no `outbox` com aquele `boardId`. A fila continua registrando edições no modo sem conta.
- `AuthState` ganha o estado `guest`; o roteador deixa entrar no player nesse estado.
- Testes de integração para:
  - sem conta → criar conta;
  - sem conta → conta existente (sim/não);
  - sair e voltar sem alterar;
  - sair, editar e voltar (versão local);
  - entrar em outra conta: importar (imagens reenviadas) e remover (prancha inicial recriada).

## Migração do Supabase

- Contas: `auth.users` guarda a senha em **BCrypt**, que o Spring valida, então quem já tem conta mantém a senha. Mesmos UUIDs.
- Pranchas: copiar as tabelas, preenchendo `owner_id`, `board_id`, `version` e `deleted_at = null`.
- Imagens: mover do bucket `user-images` para o novo storage, calculando o sha256.
- Se só existem contas de teste, recomeçar do zero.

---

## Segurança e LGPD

- Pranchas podem revelar **condição de saúde ou deficiência**, que a LGPD trata como **dado pessoal sensível**: HTTPS em tudo, mínimo de dados, exclusão de conta real (incluindo pranchas próprias; as compartilhadas continuam com os outros membros só se forem deles), backups criptografados.
- Permissão checada **no servidor** em toda requisição. O Angular só esconde botões; a regra de verdade está no Spring.
- BCrypt, limite de tentativas de login, tokens de reset de uso único e curtos, refresh tokens revogáveis por dispositivo.
- Cabeçalhos de segurança no nginx (CSP, HSTS, X-Frame-Options, etc.).
- Compartilhar com um e-mail não revela se ele tem conta.

---

## Fases

| Fase | Entrega | Pronto quando |
|---|---|---|
| **F1** ✅ | Monorepo (`backend/`, `portal/`, `deploy/`), Docker Compose com nginx + Spring + Postgres, Flyway, cadastro/login (JWT para app, sessão para web). **Adiantado da F4/F5:** portal com login, cadastro, lista de pranchas, compartilhamento, meus dados e trocar senha | Feito em 2026-11-30 — ver `PORTAL_DESENVOLVIMENTO.md` |
| **F2** ✅ | Domínio de pranchas no backend: CRUD, membros, convites, duplicar, imagens, sync `changes`/`push`, `.pipa` | Feito em 2026-11-30 — `.pipa` gerado no servidor validado com a biblioteca de criptografia do app (Dart). Contrato do sync em `PORTAL_DESENVOLVIMENTO.md` |
| **F3** ✅ | App: login pela API, migration v4, outbox, novo sync, modo leitura | Duas contas em dois tablets editando a mesma prancha, sem perda (testes de integração; validado no aparelho em 2026-12) |
| **F3.1** ✅ | App: uso sem conta, prancha inicial, sair sem apagar, levar pranchas locais para a conta | Feito em 2026-12-06: 8 testes de integração novos; validado no aparelho em 2026-12 |
| **F4** ✅ | Portal: login, lista de pranchas, compartilhar, duplicar, baixar `.pipa`, visualizar | Fluxo completo de compartilhamento pelo portal. Redesenho com a marca Vila Azul/CAA em 2026-12-06 (`PORTAL_REDESIGN.md`). **Visualização** feita em 2026-12-06: a prancha como no tablet (barra de frase, grade, sub-páginas, barra lateral, navegação entre páginas), com fala pelo navegador (Web Speech API, pt-BR) e seletor de página. Pictogramas do banco servidos pelo nginx em WebP. **Pendente:** escolher voz e velocidade no portal (guardadas no navegador, já que as vozes variam por computador); hoje usa a primeira voz pt-BR do navegador, que não é a mesma do tablet |
| **F5** ✅ | Portal: **editor de pranchas** | Editar no portal e ver no tablet, e vice-versa. Primeira entrega com editor Angular (2026-12-06, `cba2db4`), **substituída no mesmo dia pelo próprio app compilado para web** dentro do portal: um só editor para tablet e portal. Plano e etapas em `APP_WEB_PLANO.md`. **Nova prancha** pelo portal (2026-12-07): cria com a primeira página e abre no app |
| **F6** | Esqueci a senha, exclusão de conta, deploy na VPS com HTTPS e backup | Produção no ar. **Exclusão de conta**, **esqueci a senha** (SMTP genérico; falta escolher o provedor) e **fontes sem Google** feitos em 2026-12-07 (ver abaixo). Falta: deploy na VPS com HTTPS e backup. **Adiado** (2026-12-12): hospedagem, domínio e provedor de e-mail serão decididos depois |
| **F7** | ~~Migrar dados do Supabase~~ e desligá-lo | **Sem migração** (2026-12-12): não há dados reais no Supabase. Falta só desligar o projeto e apagar `docs/supabase_migration.sql` |

---

## Esqueci a senha (2026-12-07)

- **Portal:** "Esqueci a senha" no login → e-mail → link `/redefinir-senha#codigo=...` → nova senha. **App:** o botão "Esqueci a senha" do login abre essa página do portal no navegador.
- O link vale por **1 hora** e uma vez só. Pedir de novo invalida o anterior. No máximo 3 pedidos por conta por hora.
- A resposta do pedido é sempre a mesma, exista ou não a conta, e o e-mail sai em segundo plano: a tela não revela quem tem cadastro.
- O código vai no fragmento do link (`#`), que o navegador não envia ao servidor (não aparece em log), e sai da barra de endereço quando a página abre. No banco fica só o hash.
- Trocar a senha desconecta a conta em todo lugar: tablets (tokens revogados) e portal (sessões apagadas).
- **E-mail:** SMTP de qualquer provedor (`PIPA_SMTP_*` no `deploy/.env`). Sem SMTP nada é enviado; com o perfil `dev`, o e-mail aparece no log do backend.

## Exclusão de conta (2026-12-07)

Em **Meus dados → Excluir conta** no portal, confirmando com a senha (`DELETE /me`). O que acontece:

- **Pranchas da conta:** excluídas para todos. Fica só a marca de exclusão (id e versão, sem nome nem conteúdo), para que os tablets de quem tinha acesso também as apaguem na próxima sincronização. Páginas, botões, convites pendentes e tags dessas pranchas são apagados.
- **Pranchas de outras pessoas:** a conta sai da lista de pessoas delas.
- **Imagens enviadas:** apagadas (banco e disco), menos as que continuam em uso numa prancha de outra pessoa, como uma cópia feita por um membro.
- **Sessões e tokens:** apagados. O acesso cai na hora, mesmo com um token do app ainda válido (o servidor confere se a conta existe a cada requisição).
- **Cadastro:** anonimizado (sem e-mail, nome nem senha). O registro fica porque as marcas de exclusão apontam para ele. O e-mail fica livre para uma conta nova.
- **Tablets da pessoa:** o app sai da conta, como numa sessão expirada. O que já estava no tablet continua lá, sem sincronizar.

**No app** (2026-12-12): "Excluir conta…" na aba Usuário pede a senha e exclui direto pelo `DELETE /me`, sem passar pelo navegador. As pranchas também saem do tablet, que volta ao modo sem conta com a prancha inicial.

## Decisões fechadas em 2026-11-30

- **Leitor pode duplicar**: sim.
- **Só o dono compartilha**, muda permissões e remove pessoas.
- **Transferir dono**: não. Quem quiser ser dono faz uma cópia.

## Decisões em aberto

1. **Hospedagem**, **domínio** e **provedor de e-mail**: definir na F6 (adiado em 2026-12-12).
2. ~~Existem usuários reais no Supabase?~~ Não (2026-12-12): a F7 é só desligar.
