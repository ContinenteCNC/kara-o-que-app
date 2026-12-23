-- Depois do Release da 0.20: sem notas sem voz, e o envio antigo fechado. Rodado por `run.sh`, por último.
do $$
declare h text;
begin
    assert (select count(*) from public.scores) = 0;
    begin
        perform public.submit_score('', '', '{}');
        assert false, 'aceitou a nota sem a voz';
    exception when raise_exception then
        get stacked diagnostics h = pg_exception_hint;
        assert h = 'version';
    end;
end $$;
\echo '--- só com a voz: tudo certo'
