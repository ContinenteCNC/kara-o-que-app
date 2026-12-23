-- Ouvir a sessão de outra pessoa pelo placar mundial (pedido do dono, 2026-12-23).
--
-- Só com permissão de quem cantou, sessão por sessão. Vão dois arquivos para o Storage: a voz comprimida (MP3) e
-- os pontos da curva cantada. A música e o .txt nunca vão: quem ouve usa a própria cópia. A nota mostrada é a que já
-- está no placar.
--
-- Quem ouve: só quem entrou numa conta. Quem envia: só o dono da nota, e só a melhor nota dele em cada música (a que
-- aparece no placar), então há no máximo uma sessão por pessoa e música. O espaço total tem limite (`sessions_limit`),
-- para caber no plano grátis do Supabase (1 GB).
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo: não apaga nada.
-- Precisa das partes anteriores já aplicadas. Programas antigos continuam funcionando.

-- ---------------------------------------------------------------- onde ficam os arquivos

-- Nome de cada arquivo: <id da conta>/<número da nota>.mp3 e .curva.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('sessoes', 'sessoes', false, 8388608, array['audio/mpeg', 'application/octet-stream'])
on conflict (id) do update
    set public = false, file_size_limit = excluded.file_size_limit,
        allowed_mime_types = excluded.allowed_mime_types;

-- ---------------------------------------------------------------- o que está liberado

create table if not exists public.shared_sessions (
    score_id    bigint primary key references public.scores (id) on delete cascade,
    user_id     uuid not null references public.profiles (id) on delete cascade,
    -- Número da música no USDB, se quem cantou a baixou de lá: ajuda quem ouve a achar a mesma versão.
    usdb_id     integer check (usdb_id > 0),
    created_at  timestamptz not null default now()
);
create index if not exists shared_sessions_user on public.shared_sessions (user_id);
alter table public.shared_sessions enable row level security;
-- Só pelas funções abaixo.
revoke all on public.shared_sessions from anon, authenticated;

-- Espaço total das sessões (bytes). Com o plano pago, é só trocar este número e rodar de novo.
create or replace function public.sessions_limit()
returns bigint language sql immutable set search_path = '' as $$ select 900000000::bigint $$;

create or replace function public.sessions_full()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select coalesce(sum((o.metadata ->> 'size')::bigint), 0) >= public.sessions_limit()
    from storage.objects o where o.bucket_id = 'sessoes';
$$;

-- A nota é de quem pergunta e é a que aparece no placar (a melhor dele na música)?
create or replace function public.is_my_best(score bigint)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (
        select 1 from public.scores s
        where s.id = score and s.user_id = auth.uid() and not s.hidden
          and s.id = (select b.id from public.scores b
                      where b.user_id = s.user_id and b.song_hash = s.song_hash and not b.hidden
                      order by b.points desc, b.created_at, b.id limit 1)
    );
$$;

-- Dá para enviar este arquivo?
create or replace function public.can_send_session(name text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null or name !~ '^[0-9a-f-]{36}/[0-9]{1,18}\.(mp3|curva)$'
       or split_part(name, '/', 1) <> auth.uid()::text then
        return false;
    end if;
    return public.is_my_best(split_part(split_part(name, '/', 2), '.', 1)::bigint)
        and not public.sessions_full();
end;
$$;

-- Este arquivo é de uma sessão liberada?
create or replace function public.can_hear_session(name text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
    if name !~ '^[0-9a-f-]{36}/[0-9]{1,18}\.(mp3|curva)$' then
        return false;
    end if;
    return exists (
        select 1 from public.shared_sessions x
        join public.scores s on s.id = x.score_id
        where x.score_id = split_part(split_part(name, '/', 2), '.', 1)::bigint
          and x.user_id::text = split_part(name, '/', 1)
          and not s.hidden
    );
end;
$$;

drop policy if exists "sessoes: enviar" on storage.objects;
create policy "sessoes: enviar" on storage.objects for insert to authenticated
    with check (bucket_id = 'sessoes' and public.can_send_session(name));

drop policy if exists "sessoes: ouvir" on storage.objects;
create policy "sessoes: ouvir" on storage.objects for select to authenticated
    using (bucket_id = 'sessoes'
           and (split_part(name, '/', 1) = (select auth.uid())::text or public.can_hear_session(name)));

drop policy if exists "sessoes: apagar" on storage.objects;
create policy "sessoes: apagar" on storage.objects for delete to authenticated
    using (bucket_id = 'sessoes' and split_part(name, '/', 1) = (select auth.uid())::text);

-- ---------------------------------------------------------------- liberar e tirar

-- Antes de enviar os arquivos: diz logo se não vai dar. `hint`: login, not_best (não é a nota que aparece no placar) ou
-- full (acabou o espaço).
create or replace function public.share_check(score bigint)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null then
        raise exception 'precisa de login' using errcode = '42501', hint = 'login';
    end if;
    if not public.is_my_best(score) then
        raise exception 'não é a melhor nota' using hint = 'not_best';
    end if;
    if public.sessions_full() then
        raise exception 'sem espaço' using hint = 'full';
    end if;
end;
$$;

-- Depois de enviar os dois arquivos: a sessão passa a poder ser ouvida. Devolve as sessões da mesma pessoa na mesma
-- música que esta substitui; o programa apaga os arquivos delas.
create or replace function public.share_session(score bigint, usdb integer default null)
returns setof bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
    me uuid := auth.uid();
    song text;
begin
    if me is null then
        raise exception 'precisa de login' using errcode = '42501', hint = 'login';
    end if;
    if not public.is_my_best(score) then
        raise exception 'não é a melhor nota' using hint = 'not_best';
    end if;
    if (select count(*) from storage.objects o
        where o.bucket_id = 'sessoes'
          and o.name in (me::text || '/' || score || '.mp3', me::text || '/' || score || '.curva')) <> 2 then
        raise exception 'faltam os arquivos' using hint = 'files';
    end if;
    select s.song_hash into song from public.scores s where s.id = score;
    insert into public.shared_sessions (score_id, user_id, usdb_id)
    values (score, me, case when usdb > 0 then usdb end)
    on conflict (score_id) do update set usdb_id = excluded.usdb_id;
    return query
        delete from public.shared_sessions x using public.scores s
        where s.id = x.score_id and x.user_id = me and s.song_hash = song and x.score_id <> score
        returning x.score_id;
end;
$$;

-- Ninguém mais ouve, na hora. O programa apaga os arquivos em seguida.
create or replace function public.unshare_session(score bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null then
        raise exception 'precisa de login' using errcode = '42501', hint = 'login';
    end if;
    delete from public.shared_sessions x where x.score_id = score and x.user_id = auth.uid();
end;
$$;

-- O que o programa precisa para tocar uma sessão liberada. `chart` são as notas da música (sem letra), para desenhar a
-- curva mesmo sem ter a música. Nenhuma linha = a pessoa tirou.
create or replace function public.shared_session(score bigint)
returns table (owner uuid, username text, points integer, sung_at timestamptz, song_hash text, chart text,
               artist text, title text, usdb_id integer)
language sql
stable
security definer
set search_path = ''
as $$
    select x.user_id, p.username, s.points, s.created_at, s.song_hash, g.chart, g.artist, g.title, x.usdb_id
    from public.shared_sessions x
    join public.scores s on s.id = x.score_id
    join public.profiles p on p.id = x.user_id
    join public.songs g on g.hash = s.song_hash
    where x.score_id = score and not s.hidden and auth.uid() is not null;
$$;

-- ---------------------------------------------------------------- o placar diz o que dá para ouvir

-- `top` e `places` ganham o número da nota e se ela pode ser ouvida. Mudar as colunas pede apagar e criar de novo.
drop function if exists public.top(text, integer);
create function public.top(song_hash text, n integer default 20)
returns table (username text, points integer, tone smallint, sung_at timestamptz, country text,
               score_id bigint, shared boolean)
language sql
stable
security definer
set search_path = ''
as $$
    select p.username, b.points, b.tone, b.created_at, p.country, b.id,
           exists (select 1 from public.shared_sessions x where x.score_id = b.id)
    from (
        select distinct on (s.user_id) s.id, s.user_id, s.points, s.tone, s.created_at
        from public.scores s
        where s.song_hash = top.song_hash and not s.hidden
        order by s.user_id, s.points desc, s.created_at, s.id
    ) b
    join public.profiles p on p.id = b.user_id
    order by b.points desc, b.created_at
    limit least(greatest(n, 1), 100);
$$;

drop function if exists public.places(text, text[]);
create function public.places(song_hash text, names text[])
returns table (username text, place integer, points integer, tone smallint, sung_at timestamptz,
               country text, score_id bigint, shared boolean)
language sql
stable
security definer
set search_path = ''
as $$
    select r.username, r.place, r.points, r.tone, r.created_at, r.country, r.id,
           exists (select 1 from public.shared_sessions x where x.score_id = r.id)
    from (
        select p.username, p.country, b.id, b.points, b.tone, b.created_at,
               (rank() over (order by b.points desc, b.created_at))::integer as place
        from (
            select distinct on (s.user_id) s.id, s.user_id, s.points, s.tone, s.created_at
            from public.scores s
            where s.song_hash = places.song_hash and not s.hidden
            order by s.user_id, s.points desc, s.created_at, s.id
        ) b
        join public.profiles p on p.id = b.user_id
    ) r
    where lower(r.username) = any (select lower(x) from unnest(places.names) x);
$$;

-- ---------------------------------------------------------------- acesso pela API

revoke execute on function public.sessions_limit() from public, anon, authenticated;
revoke execute on function public.sessions_full() from public, anon, authenticated;
revoke execute on function public.is_my_best(bigint) from public, anon, authenticated;
revoke execute on function public.can_send_session(text) from public, anon;
revoke execute on function public.can_hear_session(text) from public, anon;
revoke execute on function public.share_check(bigint) from public, anon;
revoke execute on function public.share_session(bigint, integer) from public, anon;
revoke execute on function public.unshare_session(bigint) from public, anon;
revoke execute on function public.shared_session(bigint) from public, anon;
revoke execute on function public.top(text, integer) from public;
revoke execute on function public.places(text, text[]) from public;
grant execute on function public.can_send_session(text) to authenticated;
grant execute on function public.can_hear_session(text) to authenticated;
grant execute on function public.share_check(bigint) to authenticated;
grant execute on function public.share_session(bigint, integer) to authenticated;
grant execute on function public.unshare_session(bigint) to authenticated;
grant execute on function public.shared_session(bigint) to authenticated;
grant execute on function public.top(text, integer) to anon, authenticated;
grant execute on function public.places(text, text[]) to anon, authenticated;
