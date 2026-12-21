-- Placar online, parte 2: a lista "Geral" e a posição de quem está fora do top.
--
-- Só leitura, como `top`: mostra o nome de usuário e nunca o email.
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo: não
-- apaga nada. Precisa da primeira parte (`20261218090000_ranking.sql`) já aplicada.

-- As músicas com nota no placar: o 1º lugar e quantas pessoas cantaram, da mais cantada para a menos.
create or replace function public.board(n integer default 200)
returns table (song_hash text, artist text, title text, singers integer,
               leader text, points integer, sung_at timestamptz)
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
    select f.song_hash, g.artist, g.title, c.singers, p.username, f.points, f.created_at
    from lead f
    join per_song c on c.song_hash = f.song_hash
    join public.songs g on g.hash = f.song_hash
    join public.profiles p on p.id = f.user_id
    order by c.singers desc, f.points desc, g.artist, g.title
    limit least(greatest(n, 1), 1000);
$$;

-- A posição de cada nome pedido numa música (a melhor nota de cada um), para mostrar quem ficou fora do
-- top. Nome que não cantou a música não volta.
create or replace function public.places(song_hash text, names text[])
returns table (username text, place integer, points integer, tone smallint, sung_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
    select r.username, r.place, r.points, r.tone, r.created_at
    from (
        select p.username, b.points, b.tone, b.created_at,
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

revoke execute on function public.board(integer) from public;
revoke execute on function public.places(text, text[]) from public;
grant execute on function public.board(integer) to anon, authenticated;
grant execute on function public.places(text, text[]) to anon, authenticated;
