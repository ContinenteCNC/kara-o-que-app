-- A nota com a voz: quem pode enviar, ouvir e retirar. Cada regra é um assert; tudo é desfeito no fim (rollback). A
-- música e o resumo são os sintéticos de `ranking_test.sql`. Rodado por `run.sh`.
begin;
insert into auth.users (id, raw_user_meta_data) values
 ('00000000-0000-0000-0000-0000000000a1', '{"username":"Ana"}'),
 ('00000000-0000-0000-0000-0000000000b2', '{"username":"Beto"}');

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
        return coalesce(nullif(h, ''), sqlerrm);
end $$;
create function pg_temp.h() returns text language sql as
    $$ select 'd68efbad5a8150f26600dea6f8e25f6be8c9cb32d0727a121f7c3a46ceccfcfa' $$;
create function pg_temp.am(who text) returns void language sql as $$
    select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000' || who, true);
$$;
-- Código de arquivo de teste, e o arquivo com ele na pasta de `who`.
create function pg_temp.c(x text) returns text language sql as $$ select repeat(x, 32) $$;
create function pg_temp.put(who text, file text) returns text language sql as $$
    select pg_temp.try(format('insert into storage.objects (bucket_id, name, metadata) values (%L, %L, %L)', 'sessoes',
                              '00000000-0000-0000-0000-0000000000' || who || '/' || file, '{"size": 1000}'));
$$;
create function pg_temp.both(who text, x text) returns void language plpgsql as $$ begin
    assert pg_temp.put(who, pg_temp.c(x) || '.mp3') = 'ok' and pg_temp.put(who, pg_temp.c(x) || '.curva') = 'ok';
end $$;
create function pg_temp.send(x text, points int default 8500) returns text language sql as $$
    select format('select * from public.submit_session(%L, %L, %L, %L, %L, %L, %L, 77)', pg_temp.h(),
        E'koq-song 1\nbpm 120\nN 0 4 0\nN 4 4 2\nG 8 8 4\nN 16 4 5\nN 20 4 7\nN 24 8 4\n',
        jsonb_set('{"v":1,"song":"d68efbad5a8150f26600dea6f8e25f6be8c9cb32d0727a121f7c3a46ceccfcfa","points":8500,"precision":0.85,"coverage":1.0,"golden":[1,1],"tone":0,"any_octave":true,"tolerance":0.5,"elapsed_s":5.8,"notes":[[0.933,0.004],[0.933,-0.131],[0.95,-0.072],[0.933,-0.07],[0.933,0.129],[0.483,0.111]]}'::jsonb,
                  '{points}', to_jsonb(points)), pg_temp.c(x), 'Banda', 'Teste', '0.20.0');
$$;

set local role anon;
do $$ begin
    assert pg_temp.put('a1', pg_temp.c('1') || '.mp3') = 'rls', 'sem conta não envia';
    assert pg_temp.try(pg_temp.send('1')) = 'rls';
    assert pg_temp.try('select * from public.shared_session(1)') = 'rls', 'sem conta não ouve';
    assert pg_temp.try('select * from public.shared_sessions') = 'rls', 'a tabela é fechada';
end $$;

set local role authenticated;
do $$
declare first bigint; r record;
begin
    perform pg_temp.am('b2');
    assert pg_temp.put('a1', pg_temp.c('1') || '.mp3') = 'rls', 'na pasta de outra pessoa não';
    assert pg_temp.try('select * from public.shared_sessions') = 'rls', 'a tabela é fechada';
    assert pg_temp.try('select public.accept_score('''', '''', ''{}'')') = 'rls', 'só por dentro';

    perform pg_temp.am('a1');
    assert pg_temp.put('a1', 'x.exe') = 'rls', 'só os dois arquivos';
    assert pg_temp.try(pg_temp.send('1')) = 'files', 'sem a voz a nota não vai';
    assert pg_temp.put('a1', pg_temp.c('1') || '.mp3') = 'ok';
    assert pg_temp.try(pg_temp.send('1')) = 'files', 'falta a curva';
    assert pg_temp.put('a1', pg_temp.c('1') || '.curva') = 'ok';
    assert (select count(*) from public.top(pg_temp.h())) = 0;
    perform pg_temp.am('b2');
    assert (select count(*) from storage.objects) = 0, 'enviado mas sem nota: ninguém ouve';
    assert pg_temp.try(pg_temp.send('1')) = 'files', 'a voz de outra pessoa não serve';

    perform pg_temp.am('a1');
    assert pg_temp.try(pg_temp.send('1', 9999)) not in ('ok', 'files'), 'nota forjada';
    assert (select count(*) from public.my_voices()) = 0;
    execute pg_temp.send('1') into r;
    first := r.score_id;
    assert r.replaced = '{}' and r.voices = '{}';
    assert (select array_agg(v) from public.my_voices() v) = array[pg_temp.c('1')];
    assert pg_temp.try(format('select public.session_check(%L, 8500)', pg_temp.h())) = 'not_best', 'igual não troca';
    assert pg_temp.try(format('select public.session_check(%L, 8501)', pg_temp.h())) = 'ok';
    perform pg_temp.both('a1', '2');
    assert pg_temp.try(pg_temp.send('2')) = 'not_best';

    perform pg_temp.am('b2');
    assert (select count(*) from storage.objects) = 2, 'com a nota no placar, outra conta ouve';
    assert (select shared and score_id = first from public.top(pg_temp.h()) where username = 'Ana');
    assert (select shared from public.places(pg_temp.h(), array['ANA']));
    assert (select username = 'Ana' and points = 8500 and usdb_id = 77 and title = 'Teste' and voice = pg_temp.c('1')
            from public.shared_session(first));
    delete from storage.objects;
    assert public.withdraw_score(first) is null;
    assert (select count(*) from storage.objects) = 2, 'outra pessoa não apaga nem retira';
    assert (select count(*) from public.top(pg_temp.h())) = 1;
    perform set_config('koq.first', first::text, true);
end $$;

-- Sem conta o placar mostra que existe, mas não os arquivos.
set local role anon;
do $$ begin
    perform set_config('request.jwt.claim.sub', '', true);
    assert (select shared from public.top(pg_temp.h()) where username = 'Ana');
    assert (select count(*) from storage.objects) = 0;
end $$;

-- Recorde novo: as notas antigas da pessoa saem, com e sem voz, e a resposta diz que arquivos apagar.
reset role;
update public.scores set points = 5000 where id = current_setting('koq.first')::bigint;
insert into public.scores (id, user_id, song_hash, points, tone, any_octave, summary) overriding system value
values (-5, '00000000-0000-0000-0000-0000000000a1', pg_temp.h(), 9000, 0, true, '{}');
set local role authenticated;
do $$
declare r record; first bigint := current_setting('koq.first')::bigint;
begin
    perform pg_temp.am('a1');
    execute pg_temp.send('2') into r;
    assert (select array_agg(x order by x) from unnest(r.replaced) x) = array[-5, first];
    assert r.voices = array[pg_temp.c('1')];
    assert (select count(*) = 1 and bool_and(points = 8500 and shared) from public.top(pg_temp.h()));
    -- Retirar vale na hora, antes de os arquivos sumirem, e a nota sai junto.
    assert public.withdraw_score(r.score_id) = pg_temp.c('2');
    assert (select count(*) from public.top(pg_temp.h())) = 0;
    perform pg_temp.am('b2');
    assert (select count(*) from storage.objects) = 0;
    assert (select count(*) from public.shared_session(r.score_id)) = 0;
    perform pg_temp.am('a1');
    delete from storage.objects;
    assert (select count(*) from storage.objects) = 0;
    -- No máximo 10 arquivos soltos.
    for i in 1..5 loop perform pg_temp.both('a1', i::text); end loop;
    assert pg_temp.put('a1', pg_temp.c('6') || '.mp3') = 'rls';
    execute pg_temp.send('3') into r;
    assert pg_temp.put('a1', pg_temp.c('6') || '.mp3') = 'ok';
end $$;

-- Nota escondida por quem cuida do placar: não toca mais, e a pessoa não a apaga.
reset role;
update public.scores set hidden = true;
set local role authenticated;
do $$ begin
    perform pg_temp.am('b2');
    assert (select count(*) from storage.objects) = 0;
end $$;

-- Espaço cheio.
reset role;
insert into storage.objects (bucket_id, name, metadata) values ('sessoes', 'cheio', '{"size": 900000000}');
set local role authenticated;
do $$ begin
    perform pg_temp.am('b2');
    assert pg_temp.try(format('select public.session_check(%L, 8500)', pg_temp.h())) = 'full';
    assert pg_temp.put('b2', pg_temp.c('9') || '.mp3') = 'rls';
end $$;

-- Excluir a conta leva o que ela enviou.
reset role;
delete from auth.users where id = '00000000-0000-0000-0000-0000000000a1';
do $$ begin assert (select count(*) from public.shared_sessions) = 0; end $$;
rollback;
\echo '--- nota com a voz: tudo certo'
