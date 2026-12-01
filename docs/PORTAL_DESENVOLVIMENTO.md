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

As pranchas de exemplo do perfil `dev` não têm páginas. O backend já recebe pranchas pelo sync (F2), mas o app só passa a enviá-las na F3.

## Desenvolvimento com recarga automática

```bash
# 1. Um Postgres local (padrão do backend: localhost:5432, banco/usuário/senha "pipa")
docker run -d --name pipa-dev-db -p 5432:5432 \
  -e POSTGRES_DB=pipa -e POSTGRES_USER=pipa -e POSTGRES_PASSWORD=pipa postgres:16-alpine

# 2. Backend (perfil dev: segredo de desenvolvimento, cookie sem Secure, dados de exemplo)
cd backend && mvn spring-boot:run -Dspring-boot.run.profiles=dev

# 3. Portal — o proxy.conf.json repassa /api para localhost:8080 (mesma origem, sem CORS)
cd portal && npm start      # http://localhost:4200
```

## Testes

```bash
cd backend && mvn test      # precisa do Docker rodando (Testcontainers sobe um Postgres)
```

28 testes. Cobrem: sync (permissões, propagação de edições e exclusões, ganhar/perder acesso, paginação), duplicar, excluir, exportar `.pipa`, imagens (acesso e tipo de arquivo), cadastro, login do app (JWT + refresh com rotação e detecção de reuso), login do portal (sessão + CSRF como o Angular envia, sessão gravada no Postgres), limite de tentativas, troca de senha revogando tokens, e todas as regras de compartilhamento (dono, editor, leitor, quem não tem acesso, convite para e-mail sem conta).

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

## Sync (F2) — contrato para o app (F3)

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
