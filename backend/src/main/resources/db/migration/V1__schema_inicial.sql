-- ============================================================
-- PIPA — schema inicial (ver docs/PORTAL_PLANO.md)
-- ============================================================

-- Sequência global de versões usada pelo sync incremental.
-- Toda alteração em prancha/página/botão recebe nextval desta sequência.
create sequence sync_version_seq;

-- ── Contas ───────────────────────────────────────────────────

create table users (
    id                uuid         primary key,
    email             varchar(320) not null,
    password_hash     varchar(100) not null,
    name              varchar(120),
    nickname          varchar(60),
    email_verified_at timestamptz,
    created_at        timestamptz  not null,
    updated_at        timestamptz  not null,
    deleted_at        timestamptz
);
-- E-mail único sem diferenciar maiúsculas
create unique index users_email_uk on users (lower(email));

create table refresh_tokens (
    id          uuid        primary key,
    user_id     uuid        not null references users (id) on delete cascade,
    token_hash  varchar(64) not null unique,   -- SHA-256 hex do token opaco
    device_name varchar(120),
    created_at  timestamptz not null,
    expires_at  timestamptz not null,
    revoked_at  timestamptz
);
create index refresh_tokens_user_idx on refresh_tokens (user_id);

create table password_resets (
    id         uuid        primary key,
    user_id    uuid        not null references users (id) on delete cascade,
    token_hash varchar(64) not null unique,
    created_at timestamptz not null,
    expires_at timestamptz not null,
    used_at    timestamptz
);

-- ── Pranchas ─────────────────────────────────────────────────
-- Colunas de sync em todas as tabelas de conteúdo:
--   version (sync_version_seq), updated_at, updated_by, deleted_at (tombstone)

create table boards (
    id                  uuid        primary key,
    owner_id            uuid        not null references users (id) on delete cascade,
    title               text        not null,
    default_layout_rows int         not null default 4,
    default_layout_cols int         not null default 4,
    show_activity_bar   boolean     not null default true,
    show_sidebar        boolean     not null default true,
    created_at          timestamptz not null,
    updated_at          timestamptz not null,
    updated_by          uuid        references users (id) on delete set null,
    version             bigint      not null default nextval('sync_version_seq'),
    deleted_at          timestamptz
);
create index boards_owner_idx on boards (owner_id);
create index boards_version_idx on boards (version);

-- Compartilhamento. user_id nulo = convite para um e-mail que ainda não tem conta;
-- é preenchido automaticamente quando a pessoa se cadastra com esse e-mail.
-- O dono não aparece aqui (está em boards.owner_id).
create table board_members (
    id         uuid         primary key,
    board_id   uuid         not null references boards (id) on delete cascade,
    email      varchar(320) not null,
    user_id    uuid         references users (id) on delete cascade,
    role       varchar(10)  not null check (role in ('EDITOR', 'VIEWER')),
    invited_by uuid         references users (id) on delete set null,
    created_at timestamptz  not null,
    updated_at timestamptz  not null
);
create unique index board_members_email_uk on board_members (board_id, lower(email));
create index board_members_user_idx on board_members (user_id);
create index board_members_email_idx on board_members (lower(email)) where user_id is null;

create table pages (
    id              uuid        primary key,
    board_id        uuid        not null references boards (id) on delete cascade,
    title           text        not null,
    sort_order      int         not null default 0,
    bg_color        bigint      not null default 4294967295,  -- 0xFFFFFFFF
    cover_image_ref text,
    layout_rows     int,
    layout_cols     int,
    created_at      timestamptz not null,
    updated_at      timestamptz not null,
    updated_by      uuid        references users (id) on delete set null,
    version         bigint      not null default nextval('sync_version_seq'),
    deleted_at      timestamptz
);
create index pages_board_idx on pages (board_id);
create index pages_version_idx on pages (version);

create table buttons (
    id                         uuid        primary key,
    board_id                   uuid        not null references boards (id) on delete cascade,
    page_id                    uuid        not null references pages (id) on delete cascade,
    sub_page_index             int         not null default 0,
    grid_row                   int         not null,
    grid_col                   int         not null,
    text_display               text        not null,
    text_tts                   text,
    image_ref                  text,
    bg_color                   bigint,
    border_color               bigint,
    action_vocalize            boolean     not null default true,
    action_navigate_to_page_id uuid,
    created_at                 timestamptz not null,
    updated_at                 timestamptz not null,
    updated_by                 uuid        references users (id) on delete set null,
    version                    bigint      not null default nextval('sync_version_seq'),
    deleted_at                 timestamptz
);
create index buttons_board_idx on buttons (board_id);
create index buttons_page_idx on buttons (page_id);
create index buttons_version_idx on buttons (version);

create table sidebar_buttons (
    id                         uuid        primary key,
    board_id                   uuid        not null references boards (id) on delete cascade,
    sort_order                 int         not null default 0,
    text_display               text        not null,
    text_tts                   text,
    image_ref                  text,
    bg_color                   bigint,
    border_color               bigint,
    action_vocalize            boolean     not null default true,
    action_navigate_to_page_id uuid,
    created_at                 timestamptz not null,
    updated_at                 timestamptz not null,
    updated_by                 uuid        references users (id) on delete set null,
    version                    bigint      not null default nextval('sync_version_seq'),
    deleted_at                 timestamptz
);
create index sidebar_buttons_board_idx on sidebar_buttons (board_id);
create index sidebar_buttons_version_idx on sidebar_buttons (version);

-- ── Imagens enviadas pelos usuários ──────────────────────────
-- Arquivo guardado pelo hash do conteúdo (deduplicado); acesso liberado
-- para quem tem acesso a alguma prancha que usa a imagem.

create table images (
    id           uuid         primary key,
    sha256       varchar(64)  not null unique,
    content_type varchar(100) not null,
    size_bytes   bigint       not null,
    created_by   uuid         references users (id) on delete set null,
    created_at   timestamptz  not null
);

create table board_images (
    board_id uuid not null references boards (id) on delete cascade,
    image_id uuid not null references images (id) on delete cascade,
    primary key (board_id, image_id)
);
