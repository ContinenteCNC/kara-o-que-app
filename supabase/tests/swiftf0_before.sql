-- Notas no placar antes do Release da 0.32: do YIN, sem versão e de um teste da 0.32. Rodado por `run.sh`.
insert into auth.users (id, raw_user_meta_data)
values ('00000000-0000-0000-0000-0000000000f0', '{"username": "Ef0"}');
insert into public.songs (hash, chart, bpm, starts, lengths, weights)
values (repeat('f', 64), 'x', 100, '{0}', '{1}', '{1}')
on conflict do nothing;
insert into public.scores (user_id, song_hash, points, tone, any_octave, summary, program)
select '00000000-0000-0000-0000-0000000000f0', repeat('f', 64), 5000, 0, true, '{}', v
from unnest(array['0.28.2', '0.31.1', null, '0.32.0']) v;
do $$ begin assert (select count(*) from public.scores) = 4; end $$;
