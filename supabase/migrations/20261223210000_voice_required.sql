-- PARA A HORA DO RELEASE da 0.20, não para o teste. APAGA, sem volta, as notas do placar mundial que não têm a voz
-- (decisão do dono, 2026-12-23: começar do zero). O histórico e o placar local de cada computador não mudam.
--
-- Depois disto, os programas até a 0.19 não enviam mais notas: elas aparecem como "não aceita". Continuam vendo o placar.
--
-- Precisa do `20261223200000_shared_sessions.sql` já aplicado. Se aquele for rodado de novo, rodar este outra vez.

begin;

create or replace function public.submit_score(
    song_hash text, chart text, summary jsonb,
    artist text default null, title text default null, program text default null)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
begin
    raise exception 'a nota precisa ir com a voz: atualize o programa' using hint = 'version';
end;
$$;

delete from public.scores s
where not exists (select 1 from public.shared_sessions x where x.score_id = s.id);

commit;
