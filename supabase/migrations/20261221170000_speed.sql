-- Placar online, parte 3: o andamento (programa 0.12). Vale como o tom: a nota entra no placar e o
-- andamento aparece ao lado dela.
--
-- O resumo 1 (sem `speed`) é sempre no andamento original e continua aceito. O resumo 2 traz `speed`
-- (50 a 150, de 5 em 5): as notas duram 100/speed vezes o que o arquivo diz, e o limite "cantou mais
-- depressa que a música" leva isso em conta. Antes desta parte o servidor recusa o resumo 2 ('version'),
-- então nenhuma nota com andamento mudado entra como se fosse no original.
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo: não
-- apaga nenhuma nota. Precisa das partes 1 e 2 já aplicadas.

alter table public.scores add column if not exists speed smallint not null default 100
    check (speed between 50 and 150 and speed % 5 = 0);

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
    speed int;
    beat_s double precision;
    hit double precision;
    offset_ jsonb;
    w double precision;
    i int;
begin
    if (s ->> 'v') = '1' and not s ? 'speed' then
        speed := 100;
    elsif (s ->> 'v') = '2' and jsonb_typeof(s -> 'speed') = 'number' then
        speed := (s ->> 'speed')::int;
        if (s ->> 'speed')::numeric <> speed or speed not between 50 and 150 or speed % 5 <> 0 then
            return 'notes';
        end if;
    else
        return 'version';
    end if;
    -- Um beat dura 15/BPM segundos no arquivo e 100/speed vezes isso cantando.
    beat_s := 15.0 / song.bpm * 100.0 / speed;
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

-- Igual à parte 1, guardando também o andamento.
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
    insert into public.scores (user_id, song_hash, points, tone, speed, any_octave, summary, program)
    values (me, song_hash, (summary ->> 'points')::int, (summary ->> 'tone')::smallint,
            coalesce((summary ->> 'speed')::smallint, 100),
            coalesce((summary ->> 'any_octave')::boolean, true), summary, left(program, 20))
    returning scores.id into new_id;
    return new_id;
end;
$$;

-- `top` e `places` ganham a coluna `speed`: mudar as colunas de uma função exige apagá-la antes.
drop function if exists public.top(text, integer);
create function public.top(song_hash text, n integer default 20)
returns table (username text, points integer, tone smallint, sung_at timestamptz, speed smallint)
language sql
stable
security definer
set search_path = ''
as $$
    select p.username, b.points, b.tone, b.created_at, b.speed
    from (
        select distinct on (s.user_id) s.user_id, s.points, s.tone, s.speed, s.created_at
        from public.scores s
        where s.song_hash = top.song_hash and not s.hidden
        order by s.user_id, s.points desc, s.created_at
    ) b
    join public.profiles p on p.id = b.user_id
    order by b.points desc, b.created_at
    limit least(greatest(n, 1), 100);
$$;

drop function if exists public.places(text, text[]);
create function public.places(song_hash text, names text[])
returns table (username text, place integer, points integer, tone smallint, sung_at timestamptz,
               speed smallint)
language sql
stable
security definer
set search_path = ''
as $$
    select r.username, r.place, r.points, r.tone, r.created_at, r.speed
    from (
        select p.username, b.points, b.tone, b.speed, b.created_at,
               (rank() over (order by b.points desc, b.created_at))::integer as place
        from (
            select distinct on (s.user_id) s.user_id, s.points, s.tone, s.speed, s.created_at
            from public.scores s
            where s.song_hash = places.song_hash and not s.hidden
            order by s.user_id, s.points desc, s.created_at
        ) b
        join public.profiles p on p.id = b.user_id
    ) r
    where lower(r.username) = any (select lower(x) from unnest(places.names) x);
$$;

revoke execute on function public.check_summary(jsonb, public.songs) from public, anon, authenticated;
revoke execute on function public.submit_score(text, text, jsonb, text, text, text) from public, anon;
grant execute on function public.submit_score(text, text, jsonb, text, text, text) to authenticated;
revoke execute on function public.top(text, integer) from public;
revoke execute on function public.places(text, text[]) from public;
grant execute on function public.top(text, integer) to anon, authenticated;
grant execute on function public.places(text, text[]) to anon, authenticated;
