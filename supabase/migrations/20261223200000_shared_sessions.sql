-- A nota vai ao placar mundial junto com a voz de quem cantou (pedido do dono, 2026-12-23): serve para outros ouvirem e
-- como evidência da nota. Sem a voz, a nota não vai.
--
-- Vão dois arquivos para o Storage: a voz comprimida (MP3) e os pontos da curva cantada. A música e o .txt nunca vão:
-- quem ouve usa a própria cópia. Só fica no servidor a melhor sessão de cada pessoa em cada música. O espaço total tem
-- limite (`sessions_limit`), para caber no plano grátis do Supabase (1 GB). Quem ouve: só quem entrou numa conta.
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo: não apaga nada.
-- Precisa das partes anteriores já aplicadas. Os programas até a 0.19 continuam enviando só a nota até rodar também o
-- `20261223210000_voice_required.sql`, que é para a hora do Release.

-- ---------------------------------------------------------------- onde ficam os arquivos

-- Nome de cada arquivo: <id da conta>/<código sorteado pelo programa>.mp3 e .curva.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('sessoes', 'sessoes', false, 8388608, array['audio/mpeg', 'application/octet-stream'])
on conflict (id) do update
    set public = false, file_size_limit = excluded.file_size_limit,
        allowed_mime_types = excluded.allowed_mime_types;

create table if not exists public.shared_sessions (
    score_id    bigint primary key references public.scores (id) on delete cascade,
    user_id     uuid not null references public.profiles (id) on delete cascade,
    -- O código dos arquivos.
    voice       text not null unique check (voice ~ '^[0-9a-f]{32}$'),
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

-- Dá para enviar este arquivo? Só na própria pasta, e com no máximo 10 arquivos soltos (enviados e ainda sem nota).
create or replace function public.can_send_session(name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select auth.uid() is not null
        and can_send_session.name ~ '^[0-9a-f-]{36}/[0-9a-f]{32}\.(mp3|curva)$'
        and split_part(can_send_session.name, '/', 1) = auth.uid()::text
        and not public.sessions_full()
        and (select count(*) from storage.objects o
             where o.bucket_id = 'sessoes' and o.name like auth.uid()::text || '/%'
               and not exists (select 1 from public.shared_sessions x
                               where x.voice = split_part(split_part(o.name, '/', 2), '.', 1))) < 10;
$$;

-- Este arquivo é de uma nota que está no placar?
create or replace function public.can_hear_session(name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (
        select 1 from public.shared_sessions x
        join public.scores s on s.id = x.score_id
        where x.voice = split_part(split_part(can_hear_session.name, '/', 2), '.', 1)
          and x.user_id::text = split_part(can_hear_session.name, '/', 1)
          and not s.hidden
    );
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

-- ---------------------------------------------------------------- enviar e retirar

-- O que `submit_score` fazia: confere e guarda a nota. Agora só é chamada por dentro.
create or replace function public.accept_score(
    song_hash text, chart text, summary jsonb,
    artist text default null, title text default null, program text default null)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
    me uuid := auth.uid();
    song public.songs;
    parsed record;
    problem text;
    new_id bigint;
begin
    if me is null then
        raise exception 'precisa de login' using errcode = '42501', hint = 'login';
    end if;
    if not exists (select 1 from public.profiles where profiles.id = me) then
        raise exception 'sem perfil' using hint = 'profile';
    end if;
    -- 20 por hora e 100 por dia: uma noite inteira de karaokê cabe com folga.
    if (select count(*) from public.scores s where s.user_id = me
            and s.created_at > now() - interval '1 hour') >= 20
       or (select count(*) from public.scores s where s.user_id = me
            and s.created_at > now() - interval '1 day') >= 100 then
        raise exception 'envios demais' using hint = 'rate';
    end if;
    select * into song from public.songs where hash = song_hash;
    if not found then
        if length(chart) > 200000 or encode(sha256(convert_to(chart, 'UTF8')), 'hex') <> song_hash then
            raise exception 'música não confere' using hint = 'chart';
        end if;
        select * into parsed from public.parse_chart(chart);
        if parsed.bpm is null then
            raise exception 'música não confere' using hint = 'chart';
        end if;
        insert into public.songs (hash, chart, bpm, starts, lengths, weights, artist, title)
        values (song_hash, chart, parsed.bpm, parsed.starts, parsed.lengths, parsed.weights,
                left(artist, 200), left(title, 200))
        on conflict do nothing;
        select * into song from public.songs where hash = song_hash;
    end if;
    problem := public.check_summary(summary, song);
    if problem is not null then
        raise exception 'resumo não confere: %', problem using hint = problem;
    end if;
    insert into public.scores (user_id, song_hash, points, tone, any_octave, summary, program)
    values (me, song_hash, (summary ->> 'points')::int, (summary ->> 'tone')::smallint,
            coalesce((summary ->> 'any_octave')::boolean, true), summary, left(program, 20))
    returning scores.id into new_id;
    return new_id;
end;
$$;

create or replace function public.submit_score(
    song_hash text, chart text, summary jsonb,
    artist text default null, title text default null, program text default null)
returns bigint
language sql
security definer
set search_path = ''
as $$
    select public.accept_score(song_hash, chart, summary, artist, title, program);
$$;

-- Antes de enviar os arquivos: diz logo se não vai dar. `hint`: login, rate (envios demais), not_best (a pessoa já tem
-- nota igual ou melhor, com a voz) ou full (acabou o espaço).
create or replace function public.session_check(song_hash text, points integer)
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
    if exists (select 1 from public.scores s join public.shared_sessions x on x.score_id = s.id
               where s.user_id = auth.uid() and s.song_hash = session_check.song_hash
                 and not s.hidden and s.points >= session_check.points) then
        raise exception 'já tem nota melhor' using hint = 'not_best';
    end if;
    if (select count(*) from public.scores s where s.user_id = auth.uid()
            and s.created_at > now() - interval '1 hour') >= 20 then
        raise exception 'envios demais' using hint = 'rate';
    end if;
    if public.sessions_full() then
        raise exception 'sem espaço' using hint = 'full';
    end if;
end;
$$;

-- Depois de enviar os dois arquivos: guarda a nota com a voz. As outras notas da pessoa na mesma música saem. Devolve o
-- número da nota, os números das que saíram e os códigos dos arquivos delas, que o programa apaga.
create or replace function public.submit_session(
    song_hash text, chart text, summary jsonb, voice text,
    artist text default null, title text default null, program text default null, usdb integer default null)
returns table (score_id bigint, replaced bigint[], voices text[])
language plpgsql
security definer
set search_path = ''
as $$
declare
    me uuid := auth.uid();
    new_id bigint;
begin
    -- Dois envios da mesma pessoa e música ao mesmo tempo: um espera o outro.
    perform pg_advisory_xact_lock(hashtext(coalesce(me::text, '') || submit_session.song_hash));
    perform public.session_check(submit_session.song_hash, (summary ->> 'points')::integer);
    if submit_session.voice !~ '^[0-9a-f]{32}$'
       or (select count(*) from storage.objects o
           where o.bucket_id = 'sessoes'
             and o.name in (me::text || '/' || submit_session.voice || '.mp3',
                            me::text || '/' || submit_session.voice || '.curva')) <> 2 then
        raise exception 'faltam os arquivos' using hint = 'files';
    end if;
    new_id := public.accept_score(submit_session.song_hash, chart, summary, artist, title, program);
    insert into public.shared_sessions (score_id, user_id, voice, usdb_id)
    values (new_id, me, submit_session.voice, case when usdb > 0 then usdb end);
    return query
        with old as (
            select s.id, x.voice from public.scores s
            left join public.shared_sessions x on x.score_id = s.id
            where s.user_id = me and s.song_hash = submit_session.song_hash and s.id <> new_id and not s.hidden
        ), gone as (
            delete from public.scores s using old where s.id = old.id returning s.id
        )
        select new_id, coalesce(array_agg(old.id), '{}'),
               coalesce(array_agg(old.voice) filter (where old.voice is not null), '{}')
        from old;
end;
$$;

-- Retira do placar uma nota da própria pessoa, com a voz. Devolve o código dos arquivos, que o programa apaga.
create or replace function public.withdraw_score(score bigint)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
    code text;
begin
    if auth.uid() is null then
        raise exception 'precisa de login' using errcode = '42501', hint = 'login';
    end if;
    select x.voice into code from public.shared_sessions x where x.score_id = score and x.user_id = auth.uid();
    delete from public.scores s where s.id = score and s.user_id = auth.uid() and not s.hidden;
    return code;
end;
$$;

-- Os códigos dos arquivos da pessoa que estão em uso: o resto são sobras de envios interrompidos.
create or replace function public.my_voices()
returns setof text
language sql
stable
security definer
set search_path = ''
as $$ select x.voice from public.shared_sessions x where x.user_id = auth.uid(); $$;

-- O que o programa precisa para tocar uma sessão. `chart` são as notas da música (sem letra), para desenhar a curva
-- mesmo sem ter a música. Nenhuma linha = a pessoa retirou.
drop function if exists public.shared_session(bigint);
create function public.shared_session(score bigint)
returns table (owner uuid, voice text, username text, points integer, sung_at timestamptz, song_hash text,
               chart text, artist text, title text, usdb_id integer)
language sql
stable
security definer
set search_path = ''
as $$
    select x.user_id, x.voice, p.username, s.points, s.created_at, s.song_hash, g.chart, g.artist, g.title, x.usdb_id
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
revoke execute on function public.accept_score(text, text, jsonb, text, text, text) from public, anon, authenticated;
revoke execute on function public.submit_score(text, text, jsonb, text, text, text) from public, anon;
revoke execute on function public.can_send_session(text) from public, anon;
revoke execute on function public.can_hear_session(text) from public, anon;
revoke execute on function public.session_check(text, integer) from public, anon;
revoke execute on function public.submit_session(text, text, jsonb, text, text, text, text, integer) from public, anon;
revoke execute on function public.withdraw_score(bigint) from public, anon;
revoke execute on function public.my_voices() from public, anon;
revoke execute on function public.shared_session(bigint) from public, anon;
revoke execute on function public.top(text, integer) from public;
revoke execute on function public.places(text, text[]) from public;
grant execute on function public.submit_score(text, text, jsonb, text, text, text) to authenticated;
grant execute on function public.can_send_session(text) to authenticated;
grant execute on function public.can_hear_session(text) to authenticated;
grant execute on function public.session_check(text, integer) to authenticated;
grant execute on function public.submit_session(text, text, jsonb, text, text, text, text, integer) to authenticated;
grant execute on function public.withdraw_score(bigint) to authenticated;
grant execute on function public.my_voices() to authenticated;
grant execute on function public.shared_session(bigint) to authenticated;
grant execute on function public.top(text, integer) to anon, authenticated;
grant execute on function public.places(text, text[]) to anon, authenticated;
