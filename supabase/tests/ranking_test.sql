-- Testes do ranking num Postgres comum: `supabase/tests/run.sh`.
-- Música e resumos sintéticos, feitos pelo programa: `koq song s.txt --chart` e
-- `koq score s.txt --voice v.wav --summary` (com e sem `--tone 2`). As linhas "deve falhar" mostram ERROR.
\set h 'd68efbad5a8150f26600dea6f8e25f6be8c9cb32d0727a121f7c3a46ceccfcfa'
select E'koq-song 1\nbpm 120\nN 0 4 0\nN 4 4 2\nG 8 8 4\nN 16 4 5\nN 20 4 7\nN 24 8 4\n' as chart \gset
\set good '{"v":1,"song":"d68efbad5a8150f26600dea6f8e25f6be8c9cb32d0727a121f7c3a46ceccfcfa","points":8500,"precision":0.85,"coverage":1.0,"golden":[1,1],"tone":0,"any_octave":true,"tolerance":0.5,"elapsed_s":5.8,"notes":[[0.933,0.004],[0.933,-0.131],[0.95,-0.072],[0.933,-0.07],[0.933,0.129],[0.483,0.111]]}'
\set low '{"v":1,"song":"d68efbad5a8150f26600dea6f8e25f6be8c9cb32d0727a121f7c3a46ceccfcfa","points":0,"precision":0.0,"coverage":1.0,"golden":[0,1],"tone":2,"any_octave":true,"tolerance":0.5,"elapsed_s":5.8,"notes":[[0.0,-1.996],[0.0,-2.131],[0.0,-2.072],[0.0,-2.07],[0.0,-1.871],[0.0,-1.889]]}'
insert into auth.users (id, raw_user_meta_data) values
 ('00000000-0000-0000-0000-00000000000a', '{"username":"Bia","country":"br"}'),
 ('00000000-0000-0000-0000-00000000000b', '{"username":"Zeca_2"}');
\echo '--- nome repetido (deve falhar)'
\set ON_ERROR_STOP 0
insert into auth.users (raw_user_meta_data) values ('{"username":"bia"}');
insert into auth.users (raw_user_meta_data) values ('{"username":"a b"}');
set role anon;
select public.username_available('BIA') as bia_livre, public.username_available('Nova') as nova_livre, public.ping();
\echo '--- anon tenta ler tabelas e enviar (devem falhar)'
select * from public.scores;
select * from public.profiles;
select * from public.songs;
select public.submit_score(:'h', :'chart', :'good'::jsonb);
reset role;
set role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000a', false) \g /dev/null
\echo '--- envio bom'
select public.submit_score(:'h', :'chart', :'good'::jsonb, 'Teste', 'Sintética', '0.11.0');
\echo '--- forjados (devem falhar com hint)'
select public.submit_score(:'h', :'chart', jsonb_set(:'good'::jsonb, '{points}', '10000'));
select public.submit_score(:'h', :'chart', jsonb_set(:'good'::jsonb, '{elapsed_s}', '1'));
select public.submit_score(:'h', :'chart', jsonb_set(:'good'::jsonb, '{tolerance}', '1.0'));
select public.submit_score(:'h', :'chart', jsonb_set(:'good'::jsonb, '{coverage}', '0.5'));
select public.submit_score(:'h', :'chart', jsonb_set(:'good'::jsonb, '{notes,0,0}', '1.5'));
select public.submit_score(repeat('0',64), :'chart', jsonb_set(:'good'::jsonb, '{song}', to_jsonb(repeat('0',64))));
select public.submit_score(:'h', :'chart', (:'good'::jsonb) - 'v');
\echo '--- tentativa de gravar direto (deve falhar)'
insert into public.scores (user_id, song_hash, points, tone, any_octave, summary) values ('00000000-0000-0000-0000-00000000000a', :'h', 10000, 0, true, '{}');
update public.scores set points = 10000;
\echo '--- Zeca canta 2 tons abaixo (deve falhar: só vale o tom original), depois no original'
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000b', false) \g /dev/null
select public.submit_score(:'h', 'qualquer coisa', :'low'::jsonb);
select public.submit_score(:'h', 'qualquer coisa', jsonb_set(:'low'::jsonb, '{tone}', '0'));
select count(*) as zeca_ve_so_as_dele from public.scores;
select id, username from public.profiles;
\echo '--- país: Zeca escolhe; código estranho (deve falhar)'
select public.set_country('PT');
select public.set_country('Portugal');
reset role;
set role anon;
select public.set_country('BR');
reset role;
set role anon;
\echo '--- placar'
select * from public.top(:'h');
\echo '--- com país: Bia BR (do cadastro), Zeca PT'
select username, country from public.top(:'h');
\echo '--- geral e posições (anônimo também lê)'
select song_hash = :'h' as same, singers, leader, points, leader_country from public.board();
select username, place, points, country from public.places(:'h', array['BIA', 'ninguem']);
reset role;
\echo '--- limite de envios'
set role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000a', false) \g /dev/null
select count(public.submit_score(:'h', '', :'good'::jsonb)) from generate_series(1, 25);
reset role;
select user_id, count(*) from public.scores group by 1;
\echo '--- nome de usuário: anônimo não troca, nome em uso e inválido (devem falhar), depois Bia vira Bia_2'
set role anon;
select public.set_username('Qualquer');
select public.delete_account();
reset role;
set role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000a', false) \g /dev/null
select public.set_username('zeca_2');
select public.set_username('a b');
select public.set_username('bia');
select public.set_username('Bia_2');
reset role;
select username from public.top(:'h');
\echo '--- Bia exclui a própria conta: perfil e notas somem'
set role authenticated;
select public.delete_account();
reset role;
select count(*) as perfis_da_bia from public.profiles where id = '00000000-0000-0000-0000-00000000000a';
select count(*) as notas_da_bia from public.scores where user_id = '00000000-0000-0000-0000-00000000000a';
\echo '--- apagar a conta leva as notas'
delete from auth.users where id = '00000000-0000-0000-0000-00000000000b';
select count(*) from public.scores where user_id = '00000000-0000-0000-0000-00000000000b';
