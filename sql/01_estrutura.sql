-- Numeração predial: estrutura do banco (Supabase)
-- Rodar uma vez em SQL Editor > New query > Run.

-- Fiscais autorizados a registrar (vinculados aos usuários do Auth)
create table if not exists public.fiscais (
  user_id uuid primary key references auth.users on delete cascade,
  nome    text not null,
  admin   boolean not null default false
);

-- Registros de número por lote. Correções não apagam: o registro anterior fica inativo (histórico).
create table if not exists public.registros (
  id           bigint generated always as identity primary key,
  loteamento   text not null,
  quadra       text not null,
  lote         text not null,
  numero       text not null check (char_length(numero) between 1 and 12),
  processo     text not null check (char_length(processo) between 3 and 40),   -- nº do processo de habite-se
  obs          text check (char_length(obs) <= 300),
  user_id      uuid not null references auth.users,
  fiscal       text not null,
  criado_em    timestamptz not null default now(),
  ativo        boolean not null default true,
  removido_por text,
  removido_em  timestamptz
);
create unique index if not exists registros_um_ativo
  on public.registros (loteamento, quadra, lote) where ativo;
create index if not exists registros_lote
  on public.registros (loteamento, quadra, lote);

-- leitura pela API (o RLS abaixo decide o que cada um vê)
grant select on public.fiscais, public.registros to authenticated;
revoke all on public.fiscais, public.registros from anon;

alter table public.fiscais   enable row level security;
alter table public.registros enable row level security;

-- Fiscal logado lê a lista de fiscais e todos os registros (inclusive histórico)
drop policy if exists "fiscal le fiscais" on public.fiscais;
create policy "fiscal le fiscais" on public.fiscais
  for select to authenticated using (true);

drop policy if exists "fiscal le registros" on public.registros;
create policy "fiscal le registros" on public.registros
  for select to authenticated
  using (exists (select 1 from public.fiscais f where f.user_id = auth.uid()));

-- Visitante sem login vê só o número vigente, sem nome do fiscal
create or replace view public.registros_publicos as
  select loteamento, quadra, lote, numero, criado_em
  from public.registros where ativo;
grant select on public.registros_publicos to anon, authenticated;

-- Escrita somente por estas funções (ninguém grava direto na tabela)
drop function if exists public.registrar(text, text, text, text, text);
create or replace function public.registrar(
  p_loteamento text, p_quadra text, p_lote text, p_numero text, p_processo text, p_obs text default null)
returns public.registros
language plpgsql security definer set search_path = public as $$
declare f public.fiscais; r public.registros;
begin
  select * into f from public.fiscais where user_id = auth.uid();
  if not found then raise exception 'Usuário sem permissão para registrar'; end if;
  if coalesce(trim(p_numero), '') = '' then raise exception 'Informe o número'; end if;
  if char_length(coalesce(trim(p_processo), '')) < 3 then raise exception 'Informe o número do processo de habite-se'; end if;
  update public.registros
     set ativo = false, removido_por = f.nome, removido_em = now()
   where loteamento = p_loteamento and quadra = p_quadra and lote = p_lote and ativo;
  insert into public.registros (loteamento, quadra, lote, numero, processo, obs, user_id, fiscal)
  values (p_loteamento, p_quadra, p_lote, trim(p_numero), trim(p_processo), nullif(trim(p_obs), ''), auth.uid(), f.nome)
  returning * into r;
  return r;
end $$;

create or replace function public.remover(p_id bigint)
returns void
language plpgsql security definer set search_path = public as $$
declare f public.fiscais; r public.registros;
begin
  select * into f from public.fiscais where user_id = auth.uid();
  if not found then raise exception 'Usuário sem permissão'; end if;
  select * into r from public.registros where id = p_id and ativo;
  if not found then raise exception 'Registro não encontrado'; end if;
  if r.user_id <> auth.uid() and not f.admin then
    raise exception 'Só quem registrou ou um administrador pode remover';
  end if;
  update public.registros set ativo = false, removido_por = f.nome, removido_em = now() where id = p_id;
end $$;

revoke all on function public.registrar(text, text, text, text, text, text) from public, anon;
revoke all on function public.remover(bigint) from public, anon;
grant execute on function public.registrar(text, text, text, text, text, text) to authenticated;
grant execute on function public.remover(bigint) to authenticated;

-- Atualização ao vivo no mapa dos colegas
do $$ begin
  alter publication supabase_realtime add table public.registros;
exception when duplicate_object then null; end $$;
