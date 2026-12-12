-- Conjugação de verbos: botão com popup de conjugação e opções da prancha
alter table buttons add column conjugate_verb boolean not null default false;
alter table boards add column use_tu boolean not null default false;
alter table boards add column conjugation_long_press boolean not null default false;
