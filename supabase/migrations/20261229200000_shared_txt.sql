-- Quem criou uma música no programa pode compartilhar o .txt dela (notas e letra), para quem ouvir uma sessão dela no
-- placar mundial montar a música (pedido do dono, 2026-12-28).
--
-- Só com a permissão de quem criou, uma música por vez, e só as criadas no programa com um vídeo do YouTube (é de lá
-- que quem ouve tira o som). O áudio nunca vai. Tirar do ar vale na hora. Retirar a sessão ou excluir a conta leva o
-- .txt junto.
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo: não apaga nada.
-- Precisa das partes anteriores já aplicadas. Os programas até a 0.36 continuam funcionando igual.

create table if not exists public.shared_txts (
    song_hash   text not null references public.songs (hash) on delete cascade,
    user_id     uuid not null references public.profiles (id) on delete cascade,
    txt         text not null check (length(txt) <= 100000),
    -- Para quem cuida do placar tirar do ar um texto que não devia estar lá.
    hidden      boolean not null default false,
    created_at  timestamptz not null default now(),
    primary key (song_hash, user_id)
);
create index if not exists shared_txts_user on public.shared_txts (user_id, created_at);
alter table public.shared_txts enable row level security;
-- Só pelas funções abaixo.
revoke all on public.shared_txts from anon, authenticated;

-- O texto é um .txt com estas notas, um vídeo do YouTube e nada além do que o programa manda?
create or replace function public.txt_matches(txt text, chart text)
returns boolean
language sql
immutable
set search_path = ''
as $$
    with lines as (
        select l, n from unnest(string_to_array(rtrim(txt_matches.txt, E'\n'), E'\n')) with ordinality u(l, n)
    ), notes as (
        select n, regexp_match(l, '^([:*]) (-?[0-9]{1,9}) ([0-9]{1,9}) (-?[0-9]{1,4}) ') as p
        from lines where l ~ '^[:*]'
    ), counted as (
        select n, case p[1] when '*' then 'G' else 'N' end as kind,
               p[2]::bigint - first_value(p[2]::bigint) over (order by n) as at, p[3]::bigint as beats, p[4]::int as pitch
        from notes
    )
    select (select bool_and(
                l ~ '^[:*FRG] -?[0-9]{1,9} [0-9]{1,9} -?[0-9]{1,4} .*$'
                or l ~ '^- -?[0-9]{1,9}( -?[0-9]{1,9})?$'
                or l = 'E'
                or l ~ '^#(TITLE|ARTIST|LANGUAGE|CREATOR|BPM|GAP):.{1,300}$'
                or l ~ '^#VIDEO:v=[A-Za-z0-9_-]{11}$') from lines)
        and (select count(*) = 1 from lines where l ~ '^#VIDEO:')
        and coalesce((select string_agg(kind || ' ' || at || ' ' || beats || ' ' || pitch || E'\n', '' order by n)
                      from counted), '')
            -- Sem as duas primeiras linhas: a versão e o BPM.
            = regexp_replace(txt_matches.chart, '^[^\n]*\n[^\n]*\n', '');
$$;

-- Compartilha, ou troca o que a pessoa já compartilhou. `hint`: login, rate, no_score (só de uma música em que a pessoa
-- está no placar), txt (não é um .txt desta música).
create or replace function public.share_txt(song_hash text, txt text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
    me uuid := auth.uid();
    song public.songs;
begin
    if me is null then
        raise exception 'precisa de login' using errcode = '42501', hint = 'login';
    end if;
    if not exists (select 1 from public.scores s join public.shared_sessions x on x.score_id = s.id
                   where s.user_id = me and s.song_hash = share_txt.song_hash and not s.hidden) then
        raise exception 'sem nota nesta música' using hint = 'no_score';
    end if;
    if (select count(*) from public.shared_txts t where t.user_id = me
            and t.created_at > now() - interval '1 day') >= 50 then
        raise exception 'envios demais' using hint = 'rate';
    end if;
    select * into song from public.songs g where g.hash = share_txt.song_hash;
    if length(share_txt.txt) > 100000 or not coalesce(public.txt_matches(share_txt.txt, song.chart), false) then
        raise exception 'o texto não confere' using hint = 'txt';
    end if;
    insert into public.shared_txts as t (song_hash, user_id, txt)
    values (share_txt.song_hash, me, share_txt.txt)
    on conflict on constraint shared_txts_pkey do update set txt = excluded.txt, created_at = now();
end;
$$;

-- Tira do ar. O que alguém já baixou continua com a pessoa.
create or replace function public.unshare_txt(song_hash text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null then
        raise exception 'precisa de login' using errcode = '42501', hint = 'login';
    end if;
    -- O que foi escondido fica: apagar e mandar de novo o traria de volta.
    delete from public.shared_txts t
    where t.song_hash = unshare_txt.song_hash and t.user_id = auth.uid() and not t.hidden;
end;
$$;

-- As músicas de que a pessoa compartilha o .txt.
create or replace function public.my_txts()
returns setof text
language sql
stable
security definer
set search_path = ''
as $$ select t.song_hash from public.shared_txts t where t.user_id = auth.uid() and not t.hidden; $$;

-- O .txt de uma música, para quem ouve uma sessão dela; nenhuma linha = ninguém compartilha. Só com conta.
create or replace function public.song_txt(song_hash text)
returns table (txt text, username text)
language sql
stable
security definer
set search_path = ''
as $$
    select t.txt, p.username
    from public.shared_txts t
    join public.profiles p on p.id = t.user_id
    where t.song_hash = song_txt.song_hash and not t.hidden and auth.uid() is not null
    order by t.created_at
    limit 1;
$$;

-- Como antes; agora o .txt que a pessoa compartilhava sai junto.
create or replace function public.withdraw_score(score bigint)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
    code text;
    song text;
begin
    if auth.uid() is null then
        raise exception 'precisa de login' using errcode = '42501', hint = 'login';
    end if;
    select x.voice into code from public.shared_sessions x where x.score_id = score and x.user_id = auth.uid();
    delete from public.scores s where s.id = score and s.user_id = auth.uid() and not s.hidden
        returning s.song_hash into song;
    if song is not null then
        perform public.unshare_txt(song);
    end if;
    return code;
end;
$$;

revoke execute on function public.txt_matches(text, text) from public, anon, authenticated;
revoke execute on function public.share_txt(text, text) from public, anon;
revoke execute on function public.unshare_txt(text) from public, anon;
revoke execute on function public.my_txts() from public, anon;
revoke execute on function public.song_txt(text) from public, anon;
revoke execute on function public.withdraw_score(bigint) from public, anon;
grant execute on function public.share_txt(text, text) to authenticated;
grant execute on function public.unshare_txt(text) to authenticated;
grant execute on function public.my_txts() to authenticated;
grant execute on function public.song_txt(text) to authenticated;
grant execute on function public.withdraw_score(bigint) to authenticated;
