-- Cadastro de fiscais pelo próprio site, com autorização do administrador.
-- Rodar uma vez no SQL Editor (depois do 01_estrutura.sql).

alter table public.fiscais add column if not exists matricula text;
alter table public.fiscais add column if not exists status text not null default 'ativo';
alter table public.fiscais add column if not exists criado_em timestamptz not null default now();
do $$ begin
  alter table public.fiscais add constraint fiscais_status_ok check (status in ('pendente','ativo','recusado'));
exception when duplicate_object then null; end $$;
create unique index if not exists fiscais_matricula_unica on public.fiscais (matricula) where matricula is not null;

-- quem se cadastra no site entra como pendente
create or replace function public.novo_usuario()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.fiscais (user_id, nome, matricula, status)
  values (new.id,
          coalesce(nullif(trim(new.raw_user_meta_data->>'nome'), ''), new.email),
          nullif(trim(new.raw_user_meta_data->>'matricula'), ''),
          'pendente')
  on conflict (user_id) do nothing;
  return new;
end $$;
drop trigger if exists ao_criar_usuario on auth.users;
create trigger ao_criar_usuario after insert on auth.users
  for each row execute function public.novo_usuario();

create or replace function public.eh_fiscal_ativo() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.fiscais where user_id = auth.uid() and status = 'ativo') $$;
create or replace function public.eh_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.fiscais where user_id = auth.uid() and status = 'ativo' and admin) $$;

-- pendente só vê o próprio cadastro; fiscal ativo vê a lista e os registros
drop policy if exists "fiscal le fiscais" on public.fiscais;
drop policy if exists "le fiscais" on public.fiscais;
create policy "le fiscais" on public.fiscais for select to authenticated
  using (user_id = auth.uid() or public.eh_fiscal_ativo());
drop policy if exists "fiscal le registros" on public.registros;
create policy "fiscal le registros" on public.registros for select to authenticated
  using (public.eh_fiscal_ativo());

-- só fiscal ativo registra ou remove
create or replace function public.registrar(
  p_loteamento text, p_quadra text, p_lote text, p_numero text, p_processo text, p_obs text default null)
returns public.registros
language plpgsql security definer set search_path = public as $$
declare f public.fiscais; r public.registros;
begin
  select * into f from public.fiscais where user_id = auth.uid() and status = 'ativo';
  if not found then raise exception 'Usuário sem autorização para registrar'; end if;
  if coalesce(trim(p_numero), '') = '' then raise exception 'Informe o número'; end if;
  if char_length(coalesce(trim(p_processo), '')) < 3 then raise exception 'Informe o número do processo de habite-se'; end if;
  update public.registros set ativo = false, removido_por = f.nome, removido_em = now()
   where loteamento = p_loteamento and quadra = p_quadra and lote = p_lote and ativo;
  insert into public.registros (loteamento, quadra, lote, numero, processo, obs, user_id, fiscal)
  values (p_loteamento, p_quadra, p_lote, trim(p_numero), trim(p_processo), nullif(trim(p_obs), ''), auth.uid(), f.nome)
  returning * into r;
  return r;
end $$;

create or replace function public.remover(p_id bigint)
returns void language plpgsql security definer set search_path = public as $$
declare f public.fiscais; r public.registros;
begin
  select * into f from public.fiscais where user_id = auth.uid() and status = 'ativo';
  if not found then raise exception 'Usuário sem autorização'; end if;
  select * into r from public.registros where id = p_id and ativo;
  if not found then raise exception 'Registro não encontrado'; end if;
  if r.user_id <> auth.uid() and not f.admin then raise exception 'Só quem registrou ou um administrador pode remover'; end if;
  update public.registros set ativo = false, removido_por = f.nome, removido_em = now() where id = p_id;
end $$;

-- autorização feita pelo administrador no site
create or replace function public.definir_status(p_user uuid, p_status text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.eh_admin() then raise exception 'Somente o administrador autoriza fiscais'; end if;
  if p_user = auth.uid() then raise exception 'O administrador não altera o próprio acesso'; end if;
  if p_status not in ('pendente','ativo','recusado') then raise exception 'Situação inválida'; end if;
  update public.fiscais set status = p_status where user_id = p_user;
end $$;
revoke all on function public.definir_status(uuid, text) from public, anon;
grant execute on function public.definir_status(uuid, text) to authenticated;
