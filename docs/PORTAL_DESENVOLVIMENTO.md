# Backend + Portal — como rodar

Plano e decisões: [PORTAL_PLANO.md](PORTAL_PLANO.md).

```
backend/   Spring Boot 4 · Java 21 · Flyway · testes com Testcontainers
portal/    Angular 21 · Angular Material
deploy/    Docker Compose (nginx + backend + postgres)
```

## Tudo pelo Docker (mais próximo de produção)

```bash
cd deploy
cp .env.example .env
# preencha PIPA_DB_PASSWORD e PIPA_JWT_SECRET (openssl rand -base64 48)
# para testar localmente em http: PIPA_COOKIE_SECURE=false
# para ter contas e pranchas de exemplo: SPRING_PROFILES_ACTIVE=dev
docker compose up -d --build
```

Portal em http://localhost:8088. Com o perfil `dev`:

| Conta | Senha | Situação |
|---|---|---|
| `ana@pipa.dev` | `senha1234` | dona de 3 pranchas, uma compartilhada com o Bruno; leitora de uma prancha do Bruno |
| `bruno@pipa.dev` | `senha1234` | dono de 1 prancha; editor de uma prancha da Ana |

As pranchas de exemplo do perfil `dev` não têm páginas. Para ver a visualização no portal (F4), entre no app com uma dessas contas e sincronize uma prancha.

O **app Flutter compilado para web** (aberto dentro do portal em `/app/`, ver `APP_WEB_PLANO.md`) também é compilado pelo `docker compose build`: o `portal/Dockerfile` baixa o Flutter na versão do projeto e roda `app/tool/build_web.sh` (o primeiro build leva alguns minutos; depois fica em cache). Para compilar fora do Docker: `cd app && ./tool/build_web.sh` (saída em `app/build/web`).

Os pictogramas do banco (`app/assets/image-bank/`, os mesmos do APK) entram na imagem do nginx no build (o app web usa estes, mais leves que os PNG do APK): o `docker-compose.yml` passa a pasta como contexto extra (`imagebank`) e o `Dockerfile` do portal converte cada PNG de 1024 px para WebP de 384 px (26 MB → menos de 400 kB). O nginx serve em `/image-bank/<nome>.webp`, e o app web troca `assets/image-bank/<nome>.png` por esse endereço. Ao mudar o banco de imagens, refaça o build do `web`.

## Desenvolvimento com recarga automática

```bash
# 1. Um Postgres local (padrão do backend: localhost:5432, banco/usuário/senha "pipa")
docker run -d --name pipa-dev-db -p 5432:5432 \
  -e POSTGRES_DB=pipa -e POSTGRES_USER=pipa -e POSTGRES_PASSWORD=pipa postgres:16-alpine

# 2. Backend (perfil dev: segredo de desenvolvimento, cookie sem Secure, dados de exemplo)
cd backend && mvn spring-boot:run -Dspring-boot.run.profiles=dev

# 3. Portal — o proxy.conf.json repassa /api para localhost:8080 (mesma origem, sem CORS)
#    e /image-bank para o nginx do Docker (localhost:8088), que tem os pictogramas convertidos
cd portal && npm start      # http://localhost:4200
```

## Testes

```bash
cd backend && mvn test      # precisa do Docker rodando (Testcontainers sobe um Postgres)
```

45 testes. Cobrem: sync (permissões, propagação de edições e exclusões, ganhar/perder acesso, paginação, campos da conjugação preservados quando um app antigo não os envia), duplicar, excluir, exportar `.pipa`, imagens (acesso e tipo de arquivo), cadastro, login do app (JWT + refresh com rotação e detecção de reuso), login do portal (sessão + CSRF como o Angular envia, sessão gravada no Postgres), troca da sessão do portal por tokens do app web, limite de tentativas, troca de senha revogando tokens, e todas as regras de compartilhamento (dono, editor, leitor, quem não tem acesso, convite para e-mail sem conta) e as tags pessoais (normalização, cada conta vê só as suas, limites, cópia herda as tags de quem duplicou).

## App Flutter com o backend (F3)

`app/.dart_defines.json` (fora do git) precisa de `PIPA_API_URL` e `PIPA_EXPORT_KEY` (a mesma do `deploy/.env`):

| Onde o app roda | `PIPA_API_URL` |
|---|---|
| Emulador Android | `http://10.0.2.2:8088` |
| Tablet na mesma rede | `http://<IP do computador>:8088` |
| Produção (F6) | `https://...` (release não aceita HTTP sem TLS) |

```bash
cd app && flutter run --dart-define-from-file=.dart_defines.json
```

HTTP sem TLS só é liberado no build de debug (`android/app/src/debug/AndroidManifest.xml`). Sem `PIPA_API_URL`, o app roda offline, sem login.

**Como o app sincroniza**
- Cada edição local grava a alteração na tabela `outbox` (mesma transação). Várias edições do mesmo registro viram um envio só.
- O sync roda ao abrir o app, ao entrar na conta, 3 s depois de cada edição, a cada minuto com o app aberto e ao sair dele. Sem internet, a fila espera.
- Envio em lotes de 500, sempre prancha → página → botões (o servidor reordena dentro de um lote, mas não entre lotes).
- Recusa do servidor (leitor, item já excluído): a prancha é baixada de novo inteira (`GET /boards/{id}`), porque o pull incremental não reenviaria o estado dela.
- Registro com edição local pendente não é sobrescrito pelo pull: a edição vai no próximo envio.
- Fotos da câmera/galeria: o sync faz o upload e troca o caminho local por `image:<id>`. Imagens de outras contas são baixadas para `user_images/` e funcionam offline.
- Leitor: sem modo edição, sem renomear/excluir; "Sair da prancha" no lugar de "Excluir" para quem não é dono.
- O app funciona sem conta ("Usar sem conta" na tela inicial), começando pela prancha inicial (`lib/features/board/starter_board.dart`). Sair da conta não apaga nada: o tablet volta ao modo sem conta.
- Ao entrar, as pranchas locais que não são da conta geram a pergunta "importar ou remover" (regras em `PORTAL_PLANO.md`, "Uso sem conta (F3.1)"). Estado em `sync_meta`: `account_id`, `last_account_id`, `starter_board_id`.

**Testes do app**

```bash
cd app
flutter test                                              # unidade (integração é pulada)
PIPA_TEST_API=http://localhost:8088 flutter test test/features/sync   # + integração com o Docker no ar
```

A integração simula dois tablets (dois SQLite em memória) contra a API real: conteúdo criado offline chegando a outro tablet com foto, editor editando, leitor sendo recusado e restaurado, papel mudando e acesso removido, exclusão vencendo edição, uso sem conta (prancha inicial, importar/remover, sair e voltar, versão local, outra conta importando com fotos), 1200 botões em várias páginas de pull. Também há testes do editor (mover e trocar botões no arrastar e soltar, inclusive entre sub-páginas; excluir vários; excluir página limpando os links; no portal a prancha só abre depois do primeiro sync) e da conjugação de verbos (regulares, mudanças de grafia, irregulares, derivados, complemento, pronomes da barra de frase; a frase "eu comi"). São 59 ao todo com a integração.

## App web dentro do portal

O portal abre o próprio app em `/app/` na página da prancha (plano e decisões em `APP_WEB_PLANO.md`). O `docker compose build` já compila. Para compilar fora do Docker:

```bash
cd app && ./tool/build_web.sh      # saída em app/build/web (flutter build web + worker do Drift)
```

- Compilado com `--dart-define=PIPA_PORTAL=true`: o app esconde o que é do portal (conta, PIN, sync, `.pipa`, troca de prancha) e entra com a sessão do portal (`POST /auth/session/token`). Regra no código: `kIsWeb` para limitação técnica do navegador, `kInPortal` para regra de produto (`lib/core/platform.dart`).
- No navegador, cada conta tem o seu banco local (`pipa_db_<id da conta>`), a voz é pela Web Speech API e as imagens vêm da rede (pictogramas em WebP pelo nginx, imagens enviadas pela API).
- `app/web/sqlite3.wasm` vem da release oficial do pacote `sqlite3` (origem e sha256 em `app/tool/SQLITE3_WASM.md`).
- Cabeçalhos de `/app/` em `portal/nginx/snippets/app-headers.conf`: abre só dentro da mesma origem, permite WebAssembly, workers e `blob:` (imagem escolhida para enviar). Nenhum acesso externo: as fontes de reserva do Flutter (Roboto, ícones, emoji) vêm de `/fontes/`, que o nginx busca no `fonts.gstatic.com` e guarda em cache (`proxy_cache_path` em `conf.d/default.conf`). O servidor precisa de saída para a internet na primeira vez que cada fonte é pedida.

**Teste de navegador** (com o stack no ar e o perfil `dev`; usa o Chrome instalado):

```bash
cd e2e && npm ci && npm run app-web
# outro endereço/Chrome: E2E_URL=http://... E2E_CHROME=/caminho/do/chrome npm run app-web
```

Confere login no portal, o app abrindo na página da prancha já logado, sync, pictogramas, sem service worker, tocar num botão falando o texto, aviso para leitor, app sem sessão do portal e nenhuma violação de CSP.

## API — o que existe hoje (F1 + F2)

| Método | Rota | Quem usa |
|---|---|---|
| GET | `/api/v1/auth/csrf` | Portal, ao iniciar (cria o cookie XSRF-TOKEN) |
| POST | `/api/v1/auth/register` | App e portal |
| POST / DELETE | `/api/v1/auth/session` | Portal (login/logout com cookie `PIPA_SESSION`) |
| POST | `/api/v1/auth/token` · `/token/refresh` · `/token/revoke` | App (JWT) |
| GET / PATCH | `/api/v1/me` | Dados da conta (nome, apelido) |
| POST | `/api/v1/me/password` | Trocar senha (desconecta o app nos tablets) |
| GET | `/api/v1/boards` | Minhas pranchas + compartilhadas comigo |
| GET / POST | `/api/v1/boards/{id}/members` | Listar / compartilhar (só o dono) |
| PATCH / DELETE | `/api/v1/boards/{id}/members/{memberId}` | Mudar permissão / remover (só o dono) |
| DELETE | `/api/v1/boards/{id}/members/me` | Sair de uma prancha compartilhada |
| GET / DELETE | `/api/v1/boards/{id}` | Prancha completa · excluir (só o dono) |
| POST | `/api/v1/boards/{id}/duplicate` | Cópia independente na conta de quem pediu (qualquer papel) |
| GET | `/api/v1/boards/{id}/export.pipa` | Arquivo `.pipa` no formato do app |
| POST / GET | `/api/v1/images` · `/api/v1/images/{id}` | Upload (PNG/JPEG/WebP, até 5 MB) · download com checagem de acesso |
| GET | `/api/v1/sync/changes?cursor=N&limit=500` | Sync — o que mudou desde o cursor |
| POST | `/api/v1/sync/push` | Sync — alterações locais do app |

## Sync (F2) — contrato da API

Ciclo: **push** das alterações pendentes → **pull** a partir do cursor salvo, repetindo enquanto `hasMore`.

- **Push** `{"changes": [{"entity": "board|page|button|sidebarButton", "op": "upsert|delete", "id": "<uuid>", "<entity>": {...}}]}`
  - Resposta: um resultado por alteração, na mesma ordem: `ok` ou `rejected` + `reason` (`forbidden`, `deleted`, `parent_not_found`, `invalid`, `image_forbidden`). **Rejeitada sai da fila e não deve ser reenviada.** O próximo pull traz o estado do servidor.
  - O servidor aplica pais antes de filhos (prancha → página → botões) e exclusões na ordem inversa, independentemente da ordem enviada.
  - Prancha nova (id que não existe) pertence a quem enviou. Botão não precisa de `boardId`: vem da página.
  - Conflito no mesmo registro: vale a última alteração que chegou. **Editar algo já excluído é rejeitado** (a exclusão vence).
  - Excluir página exclui os botões dela. Só o dono exclui a prancha.
- **Pull** devolve `cursor`, `hasMore`, `boards` (com `role`), `pages`, `buttons`, `sidebarButtons` (com `deleted: true` para exclusões) e `revokedBoards` (perdeu acesso: apagar tudo da prancha localmente). Ao **ganhar acesso**, a prancha vem completa.
- **Imagens enviadas**: upload em `/images` devolve `ref` = `image:<id>`, que vai em `imageRef`/`coverImageRef`. Pictogramas do banco continuam `assets/...`.
- **Garantias** (cobertas por testes): sem perda nem repetição na paginação; escritas serializadas (`SyncLock`) e leitura em snapshot único (`REPEATABLE READ`), para que o cursor nunca pule uma versão.


Erros seguem o formato `application/problem+json`, com a mensagem pronta para o usuário em `detail` (e `fields` em erros de validação).

## Notas de segurança já implementadas

- Portal: sessão em cookie `HttpOnly; SameSite=Lax` (+ `Secure` em produção), guardada no Postgres. Reiniciar ou atualizar o backend não desconecta ninguém. CSRF obrigatório em toda escrita.
- App: JWT de 15 min + refresh token opaco (só o hash fica no banco), com rotação. Reusar um refresh token revoga todos os tokens da conta.
- Senhas em BCrypt (custo 12), compatível com os hashes do Supabase.
- 5 tentativas erradas por e-mail+IP em 15 min bloqueiam o login temporariamente.
- E-mail inexistente e senha errada têm a mesma resposta e o mesmo tempo de resposta.
- Prancha sem acesso responde 404 (não revela que existe). A lista de pessoas não indica se o e-mail já tem conta.
- nginx: CSP, X-Frame-Options, nosniff, Referrer-Policy. Backend e banco não expõem porta. HSTS será ativado com o HTTPS (F6).
