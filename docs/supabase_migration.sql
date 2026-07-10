-- ============================================================
-- PIPA — Supabase Migration
-- Rode este script no SQL Editor do Supabase Dashboard
-- ============================================================

-- ── Tabelas ──────────────────────────────────────────────────

create table if not exists boards (
  id                  text primary key,
  user_id             uuid not null references auth.users(id) on delete cascade,
  title               text not null,
  default_layout_rows int  not null default 4,
  default_layout_cols int  not null default 4,
  show_activity_bar   bool not null default true,
  show_sidebar        bool not null default true,
  created_at          timestamptz not null,
  updated_at          timestamptz not null
);

create table if not exists pages (
  id               text    primary key,
  user_id          uuid    not null references auth.users(id) on delete cascade,
  board_id         text    not null references boards(id) on delete cascade,
  title            text    not null,
  sort_order       int     not null default 0,
  bg_color         bigint  not null default 4294967295,  -- 0xFFFFFFFF
  cover_image_ref  text,
  layout_rows      int,
  layout_cols      int,
  created_at       timestamptz not null,
  updated_at       timestamptz not null
);

create table if not exists buttons (
  id                        text    primary key,
  user_id                   uuid    not null references auth.users(id) on delete cascade,
  page_id                   text    not null references pages(id) on delete cascade,
  sub_page_index            int     not null default 0,
  grid_row                  int     not null,
  grid_col                  int     not null,
  text_display              text    not null,
  text_tts                  text,
  image_ref                 text,
  bg_color                  bigint,
  border_color              bigint,
  action_vocalize           bool    not null default true,
  action_navigate_to_page_id text,
  created_at                timestamptz not null,
  updated_at                timestamptz not null
);

create table if not exists sidebar_buttons (
  id                        text    primary key,
  user_id                   uuid    not null references auth.users(id) on delete cascade,
  board_id                  text    not null references boards(id) on delete cascade,
  sort_order                int     not null default 0,
  text_display              text    not null,
  text_tts                  text,
  image_ref                 text,
  bg_color                  bigint,
  border_color              bigint,
  action_vocalize           bool    not null default true,
  action_navigate_to_page_id text,
  created_at                timestamptz not null,
  updated_at                timestamptz not null
);

-- ── Row Level Security ────────────────────────────────────────

alter table boards          enable row level security;
alter table pages           enable row level security;
alter table buttons         enable row level security;
alter table sidebar_buttons enable row level security;

-- Cada usuário só acessa os próprios dados
create policy "boards_self"          on boards          for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "pages_self"           on pages           for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "buttons_self"         on buttons         for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "sidebar_buttons_self" on sidebar_buttons for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ── Storage bucket para imagens do usuário ────────────────────

insert into storage.buckets (id, name, public)
values ('user-images', 'user-images', false)
on conflict do nothing;

-- Políticas de Storage: cada usuário só acessa sua própria pasta
create policy "user_images_insert" on storage.objects for insert
  with check (
    bucket_id = 'user-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

create policy "user_images_select" on storage.objects for select
  using (
    bucket_id = 'user-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

create policy "user_images_delete" on storage.objects for delete
  using (
    bucket_id = 'user-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );
