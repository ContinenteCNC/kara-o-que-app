-- Ouvir a sessão de outra pessoa: quem pode enviar, liberar, ouvir e tirar. Cada regra é um assert; tudo é desfeito no
-- fim (rollback). Rodado por `run.sh`.
begin;
insert into auth.users (id, raw_user_meta_data) values
 ('00000000-0000-0000-0000-0000000000a1', '{"username":"Ana"}'),
 ('00000000-0000-0000-0000-0000000000b2', '{"username":"Beto"}');
insert into public.songs (hash, chart, bpm, starts, lengths, weights, artist, title)
values (repeat('a', 64), 'notas', 120, '{0}', '{4}', '{1}', 'Banda', 'Teste');
insert into public.scores (id, user_id, song_hash, points, tone, any_octave, summary)
overriding system value values
 (101, '00000000-0000-0000-0000-0000000000a1', repeat('a', 64), 5000, 0, true, '{}'),
 (102, '00000000-0000-0000-0000-0000000000a1', repeat('a', 64), 4000, 0, true, '{}'),
 (201, '00000000-0000-0000-0000-0000000000b2', repeat('a', 64), 6000, 0, true, '{}');

-- Roda `q` e diz o `hint` do erro ('ok' = passou, 'rls' = barrado pela política ou sem permissão).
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
        return h;
end $$;
create function pg_temp.put(name text) returns text language sql as $$
    select pg_temp.try(format('insert into storage.objects (bucket_id, name, metadata) values (%L, %L, %L)',
                              'sessoes', name, '{"size": 1000}'));
$$;
create function pg_temp.am(who text) returns void language sql as $$
    select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000' || who, true);
$$;

set local role anon;
do $$ begin
    assert pg_temp.put('00000000-0000-0000-0000-0000000000a1/101.mp3') = 'rls', 'sem conta não envia';
    assert pg_temp.try('select public.share_check(101)') = 'rls', 'sem conta não libera';
    assert pg_temp.try('select * from public.shared_session(101)') = 'rls', 'sem conta não ouve';
    assert pg_temp.try('select * from public.shared_sessions') = 'rls', 'a tabela é fechada';
end $$;

set local role authenticated;
do $$
declare a text := '00000000-0000-0000-0000-0000000000a1/';
begin
    perform pg_temp.am('b2');
    assert pg_temp.put(a || '101.mp3') = 'rls', 'na pasta de outra pessoa não';
    assert pg_temp.put('00000000-0000-0000-0000-0000000000b2/101.mp3') = 'rls', 'nota de outra pessoa não';
    assert pg_temp.try('select public.share_check(101)') = 'not_best';
    assert pg_temp.try('select * from public.shared_sessions') = 'rls', 'a tabela é fechada';

    perform pg_temp.am('a1');
    assert pg_temp.try('select public.share_check(101)') = 'ok';
    assert pg_temp.try('select public.share_check(102)') = 'not_best', 'só a melhor';
    assert pg_temp.put(a || '102.mp3') = 'rls', 'só a melhor';
    assert pg_temp.put(a || 'x.exe') = 'rls', 'só os dois arquivos';
    assert pg_temp.put(a || '101.mp3') = 'ok';
    assert pg_temp.try('select public.share_session(101)') = 'files', 'falta a curva';
    assert pg_temp.put(a || '101.curva') = 'ok';
    assert (select count(*) from storage.objects) = 2, 'vê os seus';
    perform pg_temp.am('b2');
    assert (select count(*) from storage.objects) = 0, 'enviado mas não liberado: ninguém ouve';
    assert not (select shared from public.top(repeat('a', 64)) where username = 'Ana');

    perform pg_temp.am('a1');
    perform public.share_session(101, 77);
    perform pg_temp.am('b2');
    assert (select count(*) from storage.objects) = 2, 'liberado: outra conta ouve';
    assert (select shared and score_id = 101 from public.top(repeat('a', 64)) where username = 'Ana');
    assert (select shared from public.places(repeat('a', 64), array['ANA']));
    assert not (select shared from public.top(repeat('a', 64)) where username = 'Beto');
    assert (select username = 'Ana' and points = 5000 and usdb_id = 77 and title = 'Teste'
            from public.shared_session(101));
    delete from storage.objects;
    perform public.unshare_session(101);
    assert (select count(*) from storage.objects) = 2, 'outra pessoa não apaga nem tira';
end $$;

-- Sem conta o placar mostra que existe, mas não os arquivos.
set local role anon;
do $$ begin
    perform set_config('request.jwt.claim.sub', '', true);
    assert (select shared from public.top(repeat('a', 64)) where username = 'Ana');
    assert (select count(*) from storage.objects) = 0;
end $$;

-- Nota nova melhor: a antiga deixa o placar, e liberar a nova devolve a antiga para apagar.
reset role;
insert into public.scores (id, user_id, song_hash, points, tone, any_octave, summary) overriding system value
values (103, '00000000-0000-0000-0000-0000000000a1', repeat('a', 64), 7000, 0, true, '{}');
set local role authenticated;
do $$
declare a text := '00000000-0000-0000-0000-0000000000a1/';
begin
    perform pg_temp.am('a1');
    assert not (select shared from public.top(repeat('a', 64)) where username = 'Ana');
    assert pg_temp.put(a || '103.mp3') = 'ok';
    assert pg_temp.put(a || '103.curva') = 'ok';
    assert (select array_agg(x) from public.share_session(103) x) = array[101::bigint];
    delete from storage.objects where name like a || '101.%';
    assert (select count(*) from storage.objects) = 2;
    -- Tirar vale na hora, antes de os arquivos sumirem.
    perform public.unshare_session(103);
    perform pg_temp.am('b2');
    assert (select count(*) from storage.objects) = 0;
    assert (select count(*) from public.shared_session(103)) = 0;
    perform pg_temp.am('a1');
    perform public.share_session(103);
end $$;

-- Nota escondida por quem cuida do placar: não toca mais.
reset role;
update public.scores set hidden = true where id = 103;
set local role authenticated;
do $$ begin
    perform pg_temp.am('b2');
    assert (select count(*) from storage.objects) = 0;
    assert (select count(*) from public.shared_session(103)) = 0;
end $$;

-- Espaço cheio.
reset role;
insert into storage.objects (bucket_id, name, metadata) values ('sessoes', 'cheio', '{"size": 900000000}');
set local role authenticated;
do $$ begin
    perform pg_temp.am('b2');
    assert pg_temp.try('select public.share_check(201)') = 'full';
    assert pg_temp.put('00000000-0000-0000-0000-0000000000b2/201.mp3') = 'rls';
end $$;

-- Excluir a conta leva o que ela liberou.
reset role;
delete from auth.users where id = '00000000-0000-0000-0000-0000000000a1';
do $$ begin assert (select count(*) from public.shared_sessions) = 0; end $$;
rollback;
\echo '--- sessões liberadas: tudo certo'
