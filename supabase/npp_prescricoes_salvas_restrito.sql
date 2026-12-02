-- supabase/npp_prescricoes_salvas_restrito.sql
-- LGPD (dez/2026): só as contas pessoais do Felipe gravam/leem prescrições no
-- servidor. Todas as outras contas guardam as prescrições apenas no aparelho
-- (localStorage, ver app-web/index.html → CONTAS_SALVAM_NO_SERVIDOR), então
-- dado de paciente de cliente não chega à PED PRONTO.
-- Esta regra é a trava de verdade: mesmo que alguém altere o site, o banco
-- recusa leitura/gravação de qualquer outra conta.
-- Rodar uma vez no SQL Editor do Supabase (mesmo projeto do app-web).

drop policy if exists "usuario_so_ve_e_edita_as_proprias_prescricoes_salvas"
  on npp_prescricoes_salvas;

create policy "so_contas_pessoais_do_felipe_salvam_no_servidor"
  on npp_prescricoes_salvas
  for all
  using (
    auth.uid() = user_id
    and lower(auth.jwt() ->> 'email') in ('felipebarbosamd@gmail.com', 'utiphemoam@gmail.com')
  )
  with check (
    auth.uid() = user_id
    and lower(auth.jwt() ->> 'email') in ('felipebarbosamd@gmail.com', 'utiphemoam@gmail.com')
  );

-- Conferência (só leitura): quantas prescrições existem por conta.
-- select u.email, count(*) from npp_prescricoes_salvas p
--   join auth.users u on u.id = p.user_id group by u.email order by 2 desc;
