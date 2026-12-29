-- O .txt de quem criou a música: quem compartilha, quem baixa e como sai do ar. Tudo é desfeito no fim (rollback).
-- Rodado por `run.sh`.
begin;
insert into auth.users (id, raw_user_meta_data) values
 ('00000000-0000-0000-0000-0000000000a1', '{"username":"Ana"}'),
 ('00000000-0000-0000-0000-0000000000b2', '{"username":"Beto"}');
create function pg_temp.try(q text) returns text language plpgsql as $$
declare h text;
begin
    execute q;
    return 'ok';
exception
    when insufficient_privilege then
        get stacked diagnostics h = pg_exception_hint;
        return coalesce(nullif(h, ''), 'rls');
    when others then
        get stacked diagnostics h = pg_exception_hint;
        return coalesce(nullif(h, ''), sqlerrm);
end $$;
create function pg_temp.am(who text) returns void language sql as $$
    select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000' || who, true);
$$;
create function pg_temp.h() returns text language sql as $$ select repeat('a', 64) $$;
create function pg_temp.txt() returns text language sql as $$
    select E'#TITLE:Lua\n#ARTIST:Banda\n#BPM:120\n#GAP:1500\n#VIDEO:v=abcDEF_-123\n: 3 4 0 Lu\n: 7 4 -2 a \n- 12\n'
        || E'F 13 2 0 oi \n* 15 8 4 cheia \nE\n' $$;
create function pg_temp.share(t text) returns text language sql as $$
    select pg_temp.try(format('select public.share_txt(%L, %L)', pg_temp.h(), t)) $$;
insert into public.songs (hash, chart, bpm, starts, lengths, weights) values
 (pg_temp.h(), E'koq-song 1\nbpm 120\nN 0 4 0\nN 4 4 -2\nG 12 8 4\n', 120, '{0,4,12}', '{4,4,8}', '{1,1,2}');
insert into public.scores (id, user_id, song_hash, points, tone, any_octave, summary, program) overriding system value values
 (-1, '00000000-0000-0000-0000-0000000000a1', pg_temp.h(), 8000, 0, true, '{}', '0.37.0');
insert into public.shared_sessions (score_id, user_id, voice) values
 (-1, '00000000-0000-0000-0000-0000000000a1', repeat('1', 32));

set local role anon;
do $$ begin
    assert pg_temp.share(pg_temp.txt()) = 'rls', 'sem conta não compartilha';
    assert pg_temp.try(format('select * from public.song_txt(%L)', pg_temp.h())) = 'rls', 'sem conta não baixa';
end $$;

set local role authenticated;
do $$ begin
    perform pg_temp.am('b2');
    assert pg_temp.try('select * from public.shared_txts') = 'rls', 'a tabela é fechada';
    assert pg_temp.share(pg_temp.txt()) = 'no_score', 'só quem está no placar da música';
    perform pg_temp.am('a1');
    assert (select count(*) from public.song_txt(pg_temp.h())) = 0, 'nada vai sem permissão';
    assert pg_temp.share(replace(pg_temp.txt(), ': 7 4 -2', ': 7 4 -1')) = 'txt',
        'outra altura: ' || pg_temp.share(replace(pg_temp.txt(), ': 7 4 -2', ': 7 4 -1'));
    assert pg_temp.share(replace(pg_temp.txt(), '* 15', ': 15')) = 'txt', 'dourada virou normal';
    assert pg_temp.share(replace(pg_temp.txt(), E'#VIDEO:v=abcDEF_-123\n', '')) = 'txt', 'sem vídeo';
    assert pg_temp.share(replace(pg_temp.txt(), 'v=abc', 'v=../')) = 'txt', 'vídeo inválido';
    assert pg_temp.share(E'#MP3:C:\\pasta\\a.mp3\n' || pg_temp.txt()) = 'txt', 'nenhum caminho do PC';
    assert pg_temp.share('qualquer texto') = 'txt';
    assert pg_temp.share('') = 'txt';
    assert pg_temp.share(pg_temp.txt()) = 'ok';
    assert pg_temp.share(replace(pg_temp.txt(), 'cheia', 'nova')) = 'ok', 'trocar a letra';
    assert (select array_agg(t) from public.my_txts() t) = array[pg_temp.h()];
    perform pg_temp.am('b2');
    assert (select txt like '%nova%' and username = 'Ana' from public.song_txt(pg_temp.h()));
    assert pg_temp.try(format('select public.unshare_txt(%L)', pg_temp.h())) = 'ok';
    assert (select count(*) from public.song_txt(pg_temp.h())) = 1, 'outra pessoa não tira do ar';
    assert (select count(*) from public.my_txts()) = 0;
    perform pg_temp.am('a1');
    perform public.unshare_txt(pg_temp.h());
    assert (select count(*) from public.song_txt(pg_temp.h())) = 0, 'fora do ar na hora';
    assert (select count(*) from public.top(pg_temp.h())) = 1, 'a nota continua';
    assert pg_temp.share(pg_temp.txt()) = 'ok';
end $$;

-- Escondido por quem cuida do placar: some, e a pessoa não o traz de volta.
reset role;
update public.shared_txts set hidden = true;
set local role authenticated;
do $$ begin
    perform public.unshare_txt(pg_temp.h());
    perform pg_temp.share(pg_temp.txt());
    assert (select count(*) from public.song_txt(pg_temp.h())) = 0;
end $$;
reset role;
update public.shared_txts set hidden = false;
set local role authenticated;
do $$ begin
    assert (select count(*) from public.song_txt(pg_temp.h())) = 1;
    assert public.withdraw_score(-1) = repeat('1', 32);
    assert (select count(*) from public.song_txt(pg_temp.h())) = 0, 'retirar a sessão leva o .txt';
end $$;

-- Excluir a conta também.
reset role;
insert into public.shared_txts (song_hash, user_id, txt) values
 (pg_temp.h(), '00000000-0000-0000-0000-0000000000a1', 'x');
delete from auth.users where id = '00000000-0000-0000-0000-0000000000a1';
do $$ begin assert (select count(*) from public.shared_txts) = 0; end $$;
rollback;
\echo '--- .txt compartilhado: tudo certo'
