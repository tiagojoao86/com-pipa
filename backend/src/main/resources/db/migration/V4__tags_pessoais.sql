-- Tags pessoais: cada conta organiza as pranchas a que tem acesso (próprias e
-- compartilhadas). Ninguém mais vê as tags de uma conta. Só o portal usa: as
-- tags não entram no sync com o app.
create table board_tags (
    user_id    uuid        not null references users (id) on delete cascade,
    board_id   uuid        not null references boards (id) on delete cascade,
    tag        varchar(30) not null,
    created_at timestamptz not null default now()
);

create unique index board_tags_unica on board_tags (user_id, board_id, lower(tag));
create index board_tags_conta on board_tags (user_id);
