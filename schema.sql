-- Prumo GHT v2: estrutura do banco de dados (Supabase / PostgreSQL)
-- Como usar: Supabase > SQL Editor > New query > cole este arquivo inteiro > Run.
-- É seguro rodar mais de uma vez. Se você já rodou a versão 1 sem dados reais,
-- apague a tabela antes:  drop table if exists public.auditorias cascade;

-- 1) Tabela principal: uma linha por auditoria enviada ----------------------
create table if not exists public.auditorias (
  id                text primary key,              -- ex.: 2026-12-11_s5_k3f9a1b2
  criado_em         timestamptz not null default now(),
  schema_version    int  not null default 2,
  formulario        text not null,                 -- ex.: Piloto ORG & 5S + S v0.3
  unidade           text not null,                 -- filial, ex.: CDSP
  setor_id          int  not null,                 -- nº da equipe na grade (1 a 13)
  setor             text not null,                 -- ex.: Estoque G1
  ruas_atuacao      text not null,                 -- ex.: 70 e 71
  rua_locacao       text not null,                 -- rua escolhida na seção Auditoria de Locação / Porta-pallet
  responsaveis      text not null,                 -- quem corrige, vindo da grade
  auditor           text not null,                 -- quem auditou
  auditor_designado text,                          -- auditor previsto na grade para o setor
  inicio            timestamptz not null,
  fim               timestamptz not null,
  data              date not null,                 -- data local do término
  desvios           int  not null,                 -- itens diferentes de "conforme"
  pct_conforme      numeric(5,1) not null,
  feedback          text,
  respostas         jsonb not null,                -- {"S1A":{"resposta":"conforme","justificativa":"","fotos":[]}, "S1D":{"resposta":"nao_conforme","justificativa":"...","locacoes":["70A01"],"fotos":[]}, ...}
  resumo            jsonb not null,
  constraint ck_periodo   check (fim >= inicio),
  constraint ck_respostas check (jsonb_typeof(respostas) = 'object'),
  constraint ck_resumo    check (jsonb_typeof(resumo) = 'object'),
  constraint ck_auditor   check (char_length(auditor) between 3 and 120),
  constraint ck_setor     check (setor_id between 1 and 99),
  constraint ck_pct       check (pct_conforme between 0 and 100)
);
create index if not exists ix_auditorias_setor_fim on public.auditorias (setor_id, fim desc);

-- 2) Quem é gestor ---------------------------------------------------------------
-- Só e-mails desta tabela enxergam indicadores e fotos.
create table if not exists public.gestores (email text primary key);
alter table public.gestores enable row level security;   -- sem policy = ninguém lê pela API

create or replace function public.eh_gestor() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.gestores g
                 where lower(g.email) = lower(coalesce(auth.jwt() ->> 'email','')));
$$;
revoke all on function public.eh_gestor() from public;
grant execute on function public.eh_gestor() to anon, authenticated;

-- 3) Segurança (RLS) --------------------------------------------------------------
-- Qualquer pessoa com o link do site (chave pública) só consegue INSERIR.
-- Só gestor autenticado consegue LER.
alter table public.auditorias enable row level security;

drop policy if exists "enviar auditoria" on public.auditorias;
create policy "enviar auditoria" on public.auditorias
  for insert to anon, authenticated with check (true);

drop policy if exists "gestor le auditorias" on public.auditorias;
create policy "gestor le auditorias" on public.auditorias
  for select to authenticated using (public.eh_gestor());

grant insert on public.auditorias to anon, authenticated;
grant select on public.auditorias to authenticated;

-- 4) Fotos de evidência (Storage privado) -----------------------------------------
insert into storage.buckets (id, name, public)
values ('evidencias', 'evidencias', false)
on conflict (id) do nothing;

drop policy if exists "enviar evidencia" on storage.objects;
create policy "enviar evidencia" on storage.objects
  for insert to anon, authenticated with check (bucket_id = 'evidencias');

drop policy if exists "gestor le evidencia" on storage.objects;
create policy "gestor le evidencia" on storage.objects
  for select to authenticated using (bucket_id = 'evidencias' and public.eh_gestor());

-- 5) Visão para Excel / Power BI: uma linha por resposta (só gestor) ----------------
create or replace view public.respostas_flat
with (security_invoker = true) as
select a.id as auditoria_id, a.data, a.inicio, a.fim, a.unidade,
       a.setor_id, a.setor, a.ruas_atuacao, a.rua_locacao, a.responsaveis,
       a.auditor, a.auditor_designado,
       r.key as item,
       r.value->>'resposta'      as resposta,
       r.value->>'justificativa' as justificativa,
       array_to_string(array(select jsonb_array_elements_text(coalesce(r.value->'locacoes','[]'::jsonb))), ', ') as locacoes,
       jsonb_array_length(coalesce(r.value->'fotos','[]'::jsonb)) as qtd_fotos
from public.auditorias a
cross join lateral jsonb_each(a.respostas) r;
revoke all on public.respostas_flat from anon;
grant select on public.respostas_flat to authenticated;

-- 6) Depois de rodar este arquivo -----------------------------------------------------
--  a) Authentication > Providers > Email: DESLIGUE "Allow new users to sign up".
--  b) Authentication > Users > Add user: crie o usuário gestor (e-mail + senha).
--  c) Cadastre o e-mail do gestor (troque pelo seu):
--       insert into public.gestores(email) values ('seu.email@empresa.com.br') on conflict do nothing;
