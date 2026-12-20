-- Ranking online do Kara-o-que (etapa 3).
--
-- Quem lê: qualquer um, só pelo placar (`top`), que mostra o nome de usuário e nunca o email.
-- Quem grava: só pela função `submit_score`, com login, que confere o resumo da sessão com as mesmas
-- contas de `koq_core::summary::Summary::check`. Nenhuma tabela aceita insert, update ou delete direto.
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo: não
-- apaga nada.

-- ---------------------------------------------------------------- perfis

create table if not exists public.profiles (
    id          uuid primary key references auth.users (id) on delete cascade,
    username    text not null,
    created_at  timestamptz not null default now(),
    constraint username_format check (username ~ '^[A-Za-z0-9_.-]{3,20}$')
);
-- "Bia" e "bia" são a mesma.
create unique index if not exists profiles_username on public.profiles (lower(username));
alter table public.profiles enable row level security;

drop policy if exists "own profile" on public.profiles;
create policy "own profile" on public.profiles
    for select to authenticated using (id = (select auth.uid()));

-- O nome vem nos metadados do cadastro (`signUp(..., data: {username: ...})`). Nome ruim ou repetido
-- faz o cadastro falhar: o app confere antes com `username_available`.
create or replace function public.create_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    insert into public.profiles (id, username)
    values (new.id, new.raw_user_meta_data ->> 'username');
    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
    after insert on auth.users
    for each row execute function public.create_profile();

create or replace function public.username_available(name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select name ~ '^[A-Za-z0-9_.-]{3,20}$'
       and not exists (select 1 from public.profiles p where lower(p.username) = lower(name));
$$;

-- ---------------------------------------------------------------- músicas

-- Uma música = o hash das notas. `chart` é o texto de `koq_core::summary::chart`; o servidor confere
-- que o hash é dele e tira daí a duração e o peso de cada nota.
create table if not exists public.songs (
    hash        text primary key check (hash ~ '^[0-9a-f]{64}$'),
    chart       text not null check (length(chart) <= 200000),
    bpm         double precision not null check (bpm > 0),
    -- Por nota que pontua: começo e duração (beats) e peso (1 normal, 2 dourada).
    starts      integer[] not null,
    lengths     integer[] not null,
    weights     smallint[] not null,
    -- Do primeiro envio; só para mostrar.
    artist      text check (length(artist) <= 200),
    title       text check (length(title) <= 200),
    created_at  timestamptz not null default now()
);
alter table public.songs enable row level security;

-- ---------------------------------------------------------------- notas

create table if not exists public.scores (
    id          bigint generated always as identity primary key,
    user_id     uuid not null references public.profiles (id) on delete cascade,
    song_hash   text not null references public.songs (hash),
    points      integer not null check (points between 0 and 10000),
    tone        smallint not null check (tone between -6 and 6),
    any_octave  boolean not null,
    summary     jsonb not null,
    program     text check (length(program) <= 20),
    hidden      boolean not null default false,
    created_at  timestamptz not null default now()
);
create index if not exists scores_song on public.scores (song_hash, points desc) where not hidden;
create index if not exists scores_user on public.scores (user_id, created_at);
alter table public.scores enable row level security;

drop policy if exists "own scores" on public.scores;
create policy "own scores" on public.scores
    for select to authenticated using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------- acesso pela API

-- Tabelas novas não ficam expostas sozinhas (opção do projeto). Só o necessário:
grant select on public.profiles to authenticated;
grant select on public.scores to authenticated;
revoke all on public.songs from anon, authenticated;

-- ---------------------------------------------------------------- conferência

-- Lê o texto da música. Devolve NULL se ele não tem o formato de `chart` versão 1.
create or replace function public.parse_chart(chart text,
    out bpm double precision, out starts integer[], out lengths integer[], out weights smallint[])
language plpgsql
immutable
set search_path = ''
as $$
declare
    lines text[] := string_to_array(chart, E'\n');
    parts text[];
    i int;
begin
    if lines[1] is distinct from 'koq-song 1' or lines[array_length(lines, 1)] <> ''
       or lines[2] !~ '^bpm [0-9]+(\.[0-9]+)?(e[0-9]+)?$' then
        bpm := null;
        return;
    end if;
    bpm := substr(lines[2], 5)::double precision;
    starts := '{}'; lengths := '{}'; weights := '{}';
    for i in 3 .. array_length(lines, 1) - 1 loop
        if lines[i] !~ '^[NG] -?[0-9]{1,9} -?[0-9]{1,9} -?[0-9]{1,4}$' then
            bpm := null;
            return;
        end if;
        parts := string_to_array(lines[i], ' ');
        starts := starts || parts[2]::int;
        lengths := lengths || parts[3]::int;
        weights := weights || (case parts[1] when 'G' then 2 else 1 end)::smallint;
    end loop;
    if array_length(starts, 1) is null or bpm <= 0 then
        bpm := null;
    end if;
end;
$$;

-- Os mesmos limites de `Summary::check`.
create or replace function public.check_summary(s jsonb, song public.songs)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
    n int := array_length(song.starts, 1);
    total double precision := 0;
    got double precision := 0;
    recount int;
    first_sung int;
    last_sung int;
    beat_s double precision := 15.0 / song.bpm;
    hit double precision;
    offset_ jsonb;
    w double precision;
    i int;
begin
    if (s ->> 'v') is distinct from '1' then return 'version'; end if;
    if (s ->> 'song') is distinct from song.hash then return 'song'; end if;
    if (s ->> 'tolerance')::double precision is distinct from 0.5 then return 'rules'; end if;
    if jsonb_typeof(s -> 'notes') <> 'array' or jsonb_array_length(s -> 'notes') <> n then
        return 'notes';
    end if;
    if (s ->> 'points')::int not between 0 and 10000
       or (s ->> 'precision')::double precision not between 0 and 1
       or (s ->> 'coverage')::double precision not between 0 and 1
       or (s ->> 'elapsed_s')::double precision < 0 then
        return 'notes';
    end if;
    -- Cantou só um trecho: é treino, não entra no placar (o mesmo limite do programa).
    if (s ->> 'coverage')::double precision < 0.8 then return 'practice'; end if;
    for i in 1 .. n loop
        hit := (s -> 'notes' -> (i - 1) ->> 0)::double precision;
        offset_ := s -> 'notes' -> (i - 1) -> 1;
        if hit is null or hit not between 0 and 1 then return 'notes'; end if;
        w := song.lengths[i] * song.weights[i];
        total := total + w;
        got := got + w * hit;
        if hit > 0 or jsonb_typeof(offset_) = 'number' then
            first_sung := coalesce(first_sung, i);
            last_sung := i;
        end if;
    end loop;
    recount := round(10000 * least(1, case when total > 0 then got / total else 0 end));
    if abs(recount - (s ->> 'points')::int) > 10 then return 'points'; end if;
    if first_sung is not null and (s ->> 'elapsed_s')::double precision + 1 <
       (song.starts[last_sung] + song.lengths[last_sung] - song.starts[first_sung]) * beat_s then
        return 'too_fast';
    end if;
    return null;
end;
$$;

-- ---------------------------------------------------------------- envio

-- Uma nota do app. Devolve o número dela; erro com código em `hint` se não passar:
-- login, profile, rate (limite de envios), chart (texto da música), version, song, rules, notes,
-- practice, points, too_fast.
create or replace function public.submit_score(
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

-- ---------------------------------------------------------------- leitura

-- A melhor nota de cada pessoa na música, da maior para a menor. Só o nome de usuário.
create or replace function public.top(song_hash text, n integer default 20)
returns table (username text, points integer, tone smallint, sung_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
    select p.username, b.points, b.tone, b.created_at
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

-- Leitura mínima do agendamento diário que impede o projeto de pausar.
create or replace function public.ping()
returns integer
language sql
stable
set search_path = ''
as $$ select 1 $$;

revoke execute on function public.create_profile() from public, anon, authenticated;
revoke execute on function public.parse_chart(text) from public, anon, authenticated;
revoke execute on function public.check_summary(jsonb, public.songs) from public, anon, authenticated;
revoke execute on function public.submit_score(text, text, jsonb, text, text, text) from public, anon;
grant execute on function public.submit_score(text, text, jsonb, text, text, text) to authenticated;
grant execute on function public.username_available(text) to anon, authenticated;
grant execute on function public.top(text, integer) to anon, authenticated;
grant execute on function public.ping() to anon, authenticated;
