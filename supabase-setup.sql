-- Cole tudo isto em Supabase > SQL Editor > Run (uma vez só)
create table settings(id int primary key default 1 check(id=1), reveal_at timestamptz);
insert into settings(id) values(1);

create table letters(
  id uuid primary key default gen_random_uuid(),
  nome text not null check(char_length(nome) between 2 and 80),
  sala text not null check(char_length(sala) between 1 and 40),
  mensagem text not null check(char_length(mensagem) between 20 and 1500),
  hidden boolean not null default false,
  reveal_at timestamptz,
  created_at timestamptz not null default now()
);
alter table settings enable row level security;
alter table letters enable row level security;

-- horário geral: todos podem ler, só o admin altera
create policy "ler settings" on settings for select to anon, authenticated using (true);
create policy "admin altera settings" on settings for update to authenticated using (true) with check (true);

-- crianças só ENVIAM; só leem cartas já reveladas e não ocultas
create policy "enviar carta" on letters for insert to anon, authenticated with check (hidden=false and reveal_at is null);
create policy "ler reveladas" on letters for select to anon
  using (hidden=false and coalesce(reveal_at,(select reveal_at from settings where id=1)) <= now());
-- admin logado faz tudo
create policy "admin total" on letters for all to authenticated using (true) with check (true);
