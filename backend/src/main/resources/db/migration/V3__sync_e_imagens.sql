-- ============================================================
-- F2 — sync incremental, compartilhamento versionado e imagens
-- ============================================================

-- Campo que já existe no app (Drift) e faltava no schema
alter table boards add column sidebar_rows int not null default 4;

-- Mudanças de acesso também entram no sync: ganhar acesso traz a prancha
-- completa para o tablet; perder acesso a remove. Por isso o compartilhamento
-- ganha versão (mesma sequência do conteúdo) e exclusão lógica.
alter table board_members add column version bigint not null default nextval('sync_version_seq');
alter table board_members add column deleted_at timestamptz;
create index board_members_version_idx on board_members (user_id, version);

-- Quem enviou cada imagem. O arquivo é deduplicado pelo hash, então duas
-- contas que enviam a mesma imagem compartilham o mesmo registro em images.
create table image_uploads (
    image_id   uuid        not null references images (id) on delete cascade,
    user_id    uuid        not null references users (id) on delete cascade,
    created_at timestamptz not null,
    primary key (image_id, user_id)
);
