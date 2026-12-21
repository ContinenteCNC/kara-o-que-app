-- Placar online, parte 3 (programa 0.12.1): só vale a nota no tom e no andamento originais.
--
-- Decisão do dono: cantar mais grave, mais agudo, mais lento ou mais rápido fica só no histórico do
-- programa. O programa já não envia essas notas; aqui o servidor esconde as que já chegaram em outro tom
-- e passa a recusar as próximas. Esconder não apaga: `hidden` some do placar (`top`, `places`, `board`) e
-- a nota continua na tabela.
--
-- Aplicar: painel do Supabase > SQL Editor > colar este arquivo inteiro > Run. Pode rodar de novo. Precisa
-- das partes 1 e 2 já aplicadas.

update public.scores set hidden = true where tone <> 0 and not hidden;

alter table public.scores drop constraint if exists scores_original_tone;
alter table public.scores add constraint scores_original_tone check (tone = 0 or hidden);
