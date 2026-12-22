-- Editar a conta pelo programa (pedido do dono, 2026-12-22): trocar o nome de usuário e excluir a conta.
-- Senha e email trocam pela própria autenticação do Supabase (não precisam de SQL); veja os modelos de email
-- em supabase/email (reset-password.html e change-email.html) e supabase/EMAIL.md.
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo: não
-- apaga nada. Precisa das partes anteriores já aplicadas.

-- Troca o nome de usuário da própria conta. As notas já enviadas passam a mostrar o nome novo.
create or replace function public.set_username(name text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null then
        raise exception 'login' using hint = 'login';
    end if;
    if name is null or name !~ '^[A-Za-z0-9_.-]{3,20}$' then
        raise exception 'nome inválido' using hint = 'username_invalid';
    end if;
    if exists (select 1 from public.profiles p
               where lower(p.username) = lower(name) and p.id <> auth.uid()) then
        raise exception 'nome em uso' using hint = 'username_taken';
    end if;
    update public.profiles set username = name where id = auth.uid();
end;
$$;

-- Exclui a própria conta: o login, o perfil e todas as notas enviadas (cascade). Não tem volta.
create or replace function public.delete_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null then
        raise exception 'login' using hint = 'login';
    end if;
    delete from auth.users where id = auth.uid();
end;
$$;

revoke execute on function public.set_username(text) from public, anon;
revoke execute on function public.delete_account() from public, anon;
grant execute on function public.set_username(text) to authenticated;
grant execute on function public.delete_account() to authenticated;
