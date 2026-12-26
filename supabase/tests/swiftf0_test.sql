-- Depois do Release da 0.30: só ficam notas medidas pelo SwiftF0, e as de programas antigos são recusadas.
do $$
declare
    h text;
    v text;
begin
    assert (select array_agg(program) from public.scores) = array['0.30.0'];
    foreach v in array array['0.29.2', '0.9.0', 'x', null] loop
        begin
            insert into public.scores (user_id, song_hash, points, tone, any_octave, summary, program)
            select user_id, song_hash, 6000, 0, true, '{}', v from public.scores limit 1;
            assert false, 'aceitou ' || coalesce(v, 'nada');
        exception when raise_exception then
            get stacked diagnostics h = pg_exception_hint;
            assert h = 'version';
        end;
    end loop;
    foreach v in array array['0.30.0', '0.31.4', '1.0.0'] loop
        insert into public.scores (user_id, song_hash, points, tone, any_octave, summary, program)
        select user_id, song_hash, 6000, 0, true, '{}', v from public.scores limit 1;
    end loop;
end $$;
\echo '--- SwiftF0: tudo certo'
