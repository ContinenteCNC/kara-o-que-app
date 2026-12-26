-- PARA A HORA DO RELEASE da 0.30, não para o teste. APAGA, sem volta, as notas do placar mundial feitas até a 0.29, com a
-- voz medida pelo YIN: a partir da 0.30 quem mede é o SwiftF0, e as notas não se comparam (decisão do dono, 2026-12-26:
-- recomeçar do zero). Contas, gravações e histórico de cada computador não mudam. As notas já enviadas pela 0.30 ficam.
--
-- Depois disto, os programas até a 0.29 não enviam mais notas: elas aparecem como "não aceita". Continuam vendo o placar.
-- Os arquivos das vozes apagadas saem do Storage no próximo envio de cada pessoa.
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo.

begin;

-- A versão que mandou a nota já mede a voz com o SwiftF0?
create or replace function public.measured_by_swiftf0(program text)
returns boolean
language sql
immutable
set search_path = ''
as $$
    select coalesce(string_to_array(substring(program from '^\d{1,4}\.\d{1,4}'), '.')::int[] >= array[0, 30], false);
$$;

create or replace function public.refuse_old_program()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    if not public.measured_by_swiftf0(new.program) then
        raise exception 'a nota é de uma versão antiga: atualize o programa' using hint = 'version';
    end if;
    return new;
end;
$$;

drop trigger if exists scores_new_program on public.scores;
create trigger scores_new_program before insert on public.scores
    for each row execute function public.refuse_old_program();

revoke execute on function public.measured_by_swiftf0(text) from public, anon, authenticated;
revoke execute on function public.refuse_old_program() from public, anon, authenticated;
-- Quem insere é `accept_score`, que roda como o dono do banco.

delete from public.scores s where not public.measured_by_swiftf0(s.program);

commit;
