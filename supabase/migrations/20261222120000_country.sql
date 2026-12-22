-- País de cada conta, para a bandeira ao lado do nome no placar online (pedido do dono, 2026-12-22).
--
-- Opcional: sem país, o placar mostra só o nome. É um código ISO 3166-1 de duas letras ("BR"), escolhido
-- no cadastro ou depois em Configurações > Placar online. Público como o nome de usuário; o email não.
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo: não
-- apaga nada. Precisa das partes anteriores já aplicadas. Programas antigos continuam funcionando: as
-- funções só ganham uma coluna.

alter table public.profiles add column if not exists country text;
alter table public.profiles drop constraint if exists country_format;
alter table public.profiles add constraint country_format check (country ~ '^[A-Z]{2}$');

-- O cadastro manda o país nos metadados (`country`); código estranho vira "sem país".
create or replace function public.create_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
    c text := upper(new.raw_user_meta_data ->> 'country');
begin
    insert into public.profiles (id, username, country)
    values (new.id, new.raw_user_meta_data ->> 'username', case when c ~ '^[A-Z]{2}$' then c end);
    return new;
end;
$$;

-- Troca o país da própria conta; `null` tira.
create or replace function public.set_country(code text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null then
        raise exception 'login' using hint = 'login';
    end if;
    if code is not null and code !~ '^[A-Z]{2}$' then
        raise exception 'country' using hint = 'country';
    end if;
    update public.profiles set country = code where id = auth.uid();
end;
$$;

-- As três leituras do placar ganham o país. Mudar as colunas pede apagar e criar de novo.
drop function if exists public.top(text, integer);
create function public.top(song_hash text, n integer default 20)
returns table (username text, points integer, tone smallint, sung_at timestamptz, country text)
language sql
stable
security definer
set search_path = ''
as $$
    select p.username, b.points, b.tone, b.created_at, p.country
    from (
        select distinct on (s.user_id) s.user_id, s.points, s.tone, s.created_at
        from public.scores s
        where s.song_hash = top.song_hash and not s.hidden
        order by s.user_id, s.points desc, s.created_at
    ) b
    join public.profiles p on p.id = b.user_id
    order by b.points desc, b.created_at
    limit least(greatest(n, 1), 100);
$$;

drop function if exists public.board(integer);
create function public.board(n integer default 200)
returns table (song_hash text, artist text, title text, singers integer,
               leader text, points integer, sung_at timestamptz, leader_country text)
language sql
stable
security definer
set search_path = ''
as $$
    with best as (
        select distinct on (s.song_hash, s.user_id) s.song_hash, s.user_id, s.points, s.created_at
        from public.scores s
        where not s.hidden
        order by s.song_hash, s.user_id, s.points desc, s.created_at
    ),
    per_song as (
        select b.song_hash, count(*)::integer as singers
        from best b
        group by b.song_hash
    ),
    lead as (
        select distinct on (b.song_hash) b.song_hash, b.user_id, b.points, b.created_at
        from best b
        order by b.song_hash, b.points desc, b.created_at
    )
    select f.song_hash, g.artist, g.title, c.singers, p.username, f.points, f.created_at, p.country
    from lead f
    join per_song c on c.song_hash = f.song_hash
    join public.songs g on g.hash = f.song_hash
    join public.profiles p on p.id = f.user_id
    order by c.singers desc, f.points desc, g.artist, g.title
    limit least(greatest(n, 1), 1000);
$$;

drop function if exists public.places(text, text[]);
create function public.places(song_hash text, names text[])
returns table (username text, place integer, points integer, tone smallint, sung_at timestamptz,
               country text)
language sql
stable
security definer
set search_path = ''
as $$
    select r.username, r.place, r.points, r.tone, r.created_at, r.country
    from (
        select p.username, p.country, b.points, b.tone, b.created_at,
               (rank() over (order by b.points desc, b.created_at))::integer as place
        from (
            select distinct on (s.user_id) s.user_id, s.points, s.tone, s.created_at
            from public.scores s
            where s.song_hash = places.song_hash and not s.hidden
            order by s.user_id, s.points desc, s.created_at
        ) b
        join public.profiles p on p.id = b.user_id
    ) r
    where lower(r.username) = any (select lower(x) from unnest(places.names) x);
$$;

revoke execute on function public.create_profile() from public, anon, authenticated;
revoke execute on function public.set_country(text) from public, anon;
grant execute on function public.set_country(text) to authenticated;
revoke execute on function public.top(text, integer) from public;
revoke execute on function public.board(integer) from public;
revoke execute on function public.places(text, text[]) from public;
grant execute on function public.top(text, integer) to anon, authenticated;
grant execute on function public.board(integer) to anon, authenticated;
grant execute on function public.places(text, text[]) to anon, authenticated;
