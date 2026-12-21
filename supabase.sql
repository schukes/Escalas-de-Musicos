-- Escala de Músicos v2.7.4 — cole no SQL Editor do Supabase e clique em Run.
-- Músico NÃO tem login/senha: só visualiza escala APROVADA (leitura pública).
-- Login é só dos admins (papel admin ou super_admin). Pode haver vários admins;
-- super admin cadastra/rebaixa admins e não pode ser excluído por admin comum.
-- SEGURANÇA (v2.7.4): não existe criar admin pelo site. Conta nasce só no
-- painel do Supabase (Authentication > Users), criada pelo dono do projeto;
-- usuário novo entra SEM papel de admin ('musician') e só o super admin
-- promove. Escrita: só admin autenticado (RLS). Leitura pública: só escala
-- aprovada + nomes/instrumentos/ministérios para montar a visualização.
-- NÃO há cadastro de WhatsApp/e-mail de músico (tabela de contatos é removida).
-- v2.5: músico só visualiza (sem confirmar presença/pedir troca: RPCs revogadas),
-- horários de culto (início/fim) e ensaio (início/fim) por evento, domingo Louvor+Orquestra.
-- Rascunho, cancelamentos, confirmações, trocas, presença e indisponibilidades:
-- só admin enxerga. Tabelas de confirmação/troca ficam só como histórico.
-- Rodar de novo não apaga dados de escala; só adiciona/ajusta o que falta.

create extension if not exists pgcrypto;

create table if not exists public.ministries (id text primary key, name text not null, color text default '#2456c9');
create table if not exists public.instruments (id text primary key, name text not null, sort_order int not null default 0, skill text default '');
create table if not exists public.musicians (
  id text primary key, name text not null, category text default 'Membro Local',
  skills jsonb not null default '[]'::jsonb, ministry_ids jsonb not null default '[]'::jsonb,
  availability jsonb not null default '{"sat":[false,false,false,false,false],"sun":[false,false,false,false,false]}'::jsonb,
  notes text default '', schedule_note text default '',
  schedule_rules jsonb not null default '[]'::jsonb,
  birthday text default '' check (birthday = '' or birthday ~ '^(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$')
);
create table if not exists public.events (
  id text primary key, date date not null, time text default '', title text default '',
  ministry_id text references public.ministries(id) on delete set null, notes text default '',
  repertoire text default '', arrival_time text default '',
  end_time text default '', rehearsal_time text default '', rehearsal_end_time text default '',
  assignments jsonb not null default '[]'::jsonb, ignored_alerts jsonb not null default '[]'::jsonb,
  status text not null default 'aprovada' check (status in ('rascunho','aprovada')),
  approval jsonb, auto_info jsonb
);
create table if not exists public.templates (id text primary key, name text not null, ministry_id text references public.ministries(id) on delete set null, slots jsonb not null default '[]'::jsonb);
alter table public.instruments add column if not exists skill text default '';
alter table public.musicians add column if not exists category text default 'Membro Local';
alter table public.musicians add column if not exists skills jsonb not null default '[]'::jsonb;
alter table public.musicians add column if not exists ministry_ids jsonb not null default '[]'::jsonb;
alter table public.musicians add column if not exists availability jsonb not null default '{"sat":[false,false,false,false,false],"sun":[false,false,false,false,false]}'::jsonb;
alter table public.musicians add column if not exists notes text default '';
alter table public.musicians add column if not exists schedule_note text default '';
alter table public.musicians add column if not exists schedule_rules jsonb not null default '[]'::jsonb;
alter table public.musicians add column if not exists birthday text default '';
alter table public.events add column if not exists ignored_alerts jsonb not null default '[]'::jsonb;
alter table public.events add column if not exists status text not null default 'aprovada';
alter table public.events add column if not exists approval jsonb;
alter table public.events add column if not exists auto_info jsonb;
alter table public.events add column if not exists repertoire text default '';
alter table public.events add column if not exists arrival_time text default '';
alter table public.events add column if not exists end_time text default '';
alter table public.events add column if not exists rehearsal_time text default '';
alter table public.events add column if not exists rehearsal_end_time text default '';
update public.events set status='aprovada' where status is null or status not in ('rascunho','aprovada');
create index if not exists events_status_date_idx on public.events (status, date);
-- Remove contato de músico de versões anteriores (não expor dados de ninguém):
alter table public.musicians drop column if exists email;
alter table public.musicians drop column if exists phone;
drop table if exists public.musician_contacts;

-- Papéis dos admins (e-mail é só dos admins, via Auth).
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text default '',
  role text not null default 'musician' check (role in ('super_admin','admin','musician')),
  musician_id text references public.musicians(id) on delete set null,
  created_at timestamptz not null default now()
);
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check check (role in ('super_admin','admin','musician'));
create table if not exists public.invite_log (
  id text primary key,
  event_id text references public.events(id) on delete cascade,
  musician_id text references public.musicians(id) on delete set null,
  email text default '', channel text default '',
  created_at timestamptz not null default now()
);
create table if not exists public.cancellations (
  id text primary key,
  event_id text references public.events(id) on delete set null,
  event_date date, event_title text default '',
  ministry_id text references public.ministries(id) on delete set null,
  instrument_id text references public.instruments(id) on delete set null,
  musician_id text references public.musicians(id) on delete set null,
  musician_name text default '',
  substitute_id text references public.musicians(id) on delete set null,
  substitute_name text default '',
  reason text default '',
  cancelled_at timestamptz, registered_at timestamptz not null default now(),
  registered_by text default ''
);
create table if not exists public.confirmations (
  id text primary key,
  event_id text references public.events(id) on delete cascade,
  musician_id text references public.musicians(id) on delete cascade,
  status text not null check (status in ('confirmado','nao-posso')),
  note text default '',
  event_date date,
  ministry_id text references public.ministries(id) on delete set null,
  instrument_id text references public.instruments(id) on delete set null,
  created_at timestamptz not null default now()
);
create table if not exists public.confirmation_tokens (
  id text primary key,
  event_id text references public.events(id) on delete cascade,
  musician_id text references public.musicians(id) on delete cascade,
  token_hash text not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz,
  unique (event_id, musician_id)
);
create table if not exists public.swap_requests (
  id text primary key,
  event_id text references public.events(id) on delete cascade,
  musician_id text references public.musicians(id) on delete cascade,
  substitute_id text references public.musicians(id) on delete set null,
  instrument_id text references public.instruments(id) on delete set null,
  status text not null default 'pendente' check (status in ('pendente','aprovada','recusada')),
  note text default '',
  event_date date,
  created_at timestamptz not null default now(),
  decided_at timestamptz, decided_by text default ''
);
create table if not exists public.unavailabilities (
  id text primary key,
  musician_id text references public.musicians(id) on delete cascade,
  from_date date not null, to_date date not null,
  reason text default '', registered_by text default '',
  created_at timestamptz not null default now()
);
create table if not exists public.attendance (
  id text primary key,
  event_id text references public.events(id) on delete cascade,
  musician_id text references public.musicians(id) on delete cascade,
  instrument_id text references public.instruments(id) on delete set null,
  status text not null check (status in ('presente','atrasado','faltou')),
  note text default '', event_date date,
  registered_by text default '',
  created_at timestamptz not null default now()
);
create index if not exists confirmations_event_idx on public.confirmations (event_id, musician_id, created_at desc);
create index if not exists cancellations_musician_idx on public.cancellations (musician_id, event_date desc);

create or replace function public.is_admin() returns boolean
language sql security definer set search_path = public stable as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role in ('admin','super_admin'));
$$;
create or replace function public.is_super_admin() returns boolean
language sql security definer set search_path = public stable as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'super_admin');
$$;
-- Usuário novo do Auth nasce SEM acesso de admin. Mesmo que o cadastro
-- público fosse ligado por engano, ninguém vira admin sozinho: promover
-- é só pelo super admin (app) ou pela linha final deste SQL (dono).
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, role) values (new.id, coalesce(new.email,''), 'musician')
  on conflict (id) do update set email = excluded.email;
  return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();
-- Último super admin não pode ser rebaixado nem excluído.
create or replace function public.protect_last_super_admin() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if old.role = 'super_admin'
     and (tg_op = 'DELETE' or new.role <> 'super_admin')
     and (select count(*) from public.profiles where role = 'super_admin') <= 1 then
    raise exception 'O último super admin não pode ser rebaixado nem excluído.';
  end if;
  if tg_op = 'DELETE' then return old; end if;
  return new;
end; $$;
drop trigger if exists protect_last_super_admin on public.profiles;
create trigger protect_last_super_admin before update or delete on public.profiles
  for each row execute function public.protect_last_super_admin();

-- Confirmação/troca sem login, só com código pessoal gerado pelo admin.
create or replace function public.confirm_presence(p_token text, p_status text, p_note text default '')
returns jsonb language plpgsql security definer set search_path = public as $$
declare tok public.confirmation_tokens%rowtype; ev public.events%rowtype; inst text;
begin
  if p_status not in ('confirmado','nao-posso') then raise exception 'status inválido'; end if;
  select * into tok from public.confirmation_tokens
    where token_hash = encode(digest(upper(regexp_replace(coalesce(p_token,''),'[^a-zA-Z0-9]','','g')),'sha256'),'hex')
      and (expires_at is null or expires_at > now())
    limit 1;
  if not found then raise exception 'código inválido ou vencido'; end if;
  select * into ev from public.events where id = tok.event_id and coalesce(status,'aprovada') = 'aprovada';
  if not found then raise exception 'escala não encontrada'; end if;
  select a->>'instrumentId' into inst from jsonb_array_elements(ev.assignments) a
    where a->>'musicianId' = tok.musician_id limit 1;
  if inst is null then raise exception 'músico não está nesta escala'; end if;
  insert into public.confirmations (id,event_id,musician_id,status,note,event_date,ministry_id,instrument_id)
  values ('cfm-' || replace(gen_random_uuid()::text,'-',''), tok.event_id, tok.musician_id,
          p_status, left(coalesce(p_note,''),300), ev.date, ev.ministry_id, inst);
  return jsonb_build_object('ok',true,'event_id',tok.event_id,'musician_id',tok.musician_id);
end; $$;
create or replace function public.request_swap(p_token text, p_substitute_id text default null, p_note text default '')
returns jsonb language plpgsql security definer set search_path = public as $$
declare tok public.confirmation_tokens%rowtype; ev public.events%rowtype; inst text;
begin
  select * into tok from public.confirmation_tokens
    where token_hash = encode(digest(upper(regexp_replace(coalesce(p_token,''),'[^a-zA-Z0-9]','','g')),'sha256'),'hex')
      and (expires_at is null or expires_at > now())
    limit 1;
  if not found then raise exception 'código inválido ou vencido'; end if;
  select * into ev from public.events where id = tok.event_id and coalesce(status,'aprovada') = 'aprovada';
  if not found then raise exception 'escala não encontrada'; end if;
  select a->>'instrumentId' into inst from jsonb_array_elements(ev.assignments) a
    where a->>'musicianId' = tok.musician_id limit 1;
  if inst is null then raise exception 'músico não está nesta escala'; end if;
  if p_substitute_id is not null and not exists (select 1 from public.musicians where id = p_substitute_id) then
    raise exception 'substituto inválido';
  end if;
  delete from public.swap_requests where event_id = tok.event_id and musician_id = tok.musician_id and status = 'pendente';
  insert into public.swap_requests (id,event_id,musician_id,substitute_id,instrument_id,status,note,event_date)
  values ('trc-' || replace(gen_random_uuid()::text,'-',''), tok.event_id, tok.musician_id,
          p_substitute_id, inst, 'pendente', left(coalesce(p_note,''),400), ev.date);
  return jsonb_build_object('ok',true,'event_id',tok.event_id,'musician_id',tok.musician_id);
end; $$;

alter table public.ministries enable row level security;
alter table public.instruments enable row level security;
alter table public.musicians enable row level security;
alter table public.events enable row level security;
alter table public.templates enable row level security;
alter table public.profiles enable row level security;
alter table public.invite_log enable row level security;
alter table public.cancellations enable row level security;
alter table public.confirmations enable row level security;
alter table public.confirmation_tokens enable row level security;
alter table public.swap_requests enable row level security;
alter table public.unavailabilities enable row level security;
alter table public.attendance enable row level security;

do $$
declare t text;
begin
  foreach t in array array['ministries','instruments','musicians'] loop
    execute format('drop policy if exists "leitura publica" on public.%I', t);
    execute format('drop policy if exists "leitura logados" on public.%I', t);
    execute format('drop policy if exists "leitura visualizacao" on public.%I', t);
    execute format('create policy "leitura visualizacao" on public.%I for select to anon, authenticated using (true)', t);
    execute format('drop policy if exists "escrita admin" on public.%I', t);
    execute format('create policy "escrita admin" on public.%I for all to authenticated using (public.is_admin()) with check (public.is_admin())', t);
  end loop;
  foreach t in array array['templates','invite_log','cancellations','confirmation_tokens','unavailabilities','attendance'] loop
    execute format('drop policy if exists "somente admin" on public.%I', t);
    execute format('create policy "somente admin" on public.%I for all to authenticated using (public.is_admin()) with check (public.is_admin())', t);
  end loop;
end $$;
drop policy if exists "leitura publica" on public.events;
drop policy if exists "leitura logados" on public.events;
drop policy if exists "eventos leitura" on public.events;
create policy "eventos leitura" on public.events for select to anon, authenticated
  using (public.is_admin() or coalesce(status,'aprovada') = 'aprovada');
drop policy if exists "escrita admin" on public.events;
create policy "escrita admin" on public.events for all to authenticated using (public.is_admin()) with check (public.is_admin());
-- Perfis: ler o próprio ou admin; alterar/excluir só super admin.
drop policy if exists "perfil proprio ou admin" on public.profiles;
create policy "perfil proprio ou admin" on public.profiles for select to authenticated using (id = auth.uid() or public.is_admin());
drop policy if exists "admin gerencia perfis" on public.profiles;
drop policy if exists "super gerencia perfis" on public.profiles;
create policy "super gerencia perfis" on public.profiles for update to authenticated using (public.is_super_admin()) with check (public.is_super_admin());
drop policy if exists "admin apaga perfis" on public.profiles;
drop policy if exists "super apaga perfis" on public.profiles;
create policy "super apaga perfis" on public.profiles for delete to authenticated using (public.is_super_admin());
-- Confirmações/trocas: sem insert direto; só via RPC com código. Ler/decidir: admin.
drop policy if exists "confirmacoes registro" on public.confirmations;
drop policy if exists "confirmacoes admin" on public.confirmations;
create policy "confirmacoes admin" on public.confirmations for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
drop policy if exists "trocas admin" on public.swap_requests;
create policy "trocas admin" on public.swap_requests for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

revoke all on public.ministries, public.instruments, public.musicians, public.events,
  public.templates, public.profiles, public.invite_log, public.cancellations,
  public.confirmations, public.confirmation_tokens, public.swap_requests,
  public.unavailabilities, public.attendance from anon;
grant select on public.ministries, public.instruments, public.musicians, public.events to anon;
grant select, insert, update, delete on public.ministries, public.instruments, public.musicians,
  public.events, public.templates, public.invite_log, public.cancellations,
  public.confirmations, public.confirmation_tokens, public.swap_requests,
  public.unavailabilities, public.attendance to authenticated;
grant select, update, delete on public.profiles to authenticated;
-- Ninguém insere perfil pela API (só o gatilho do Auth, no servidor):
revoke insert on public.profiles from anon, authenticated;
revoke all on function public.confirm_presence(text,text,text) from public;
revoke all on function public.request_swap(text,text,text) from public;
-- v2.5: músico só visualiza — ninguém confirma presença nem pede troca pelo app.
revoke all on function public.confirm_presence(text,text,text) from anon, authenticated;
revoke all on function public.request_swap(text,text,text) from anon, authenticated;

-- PASSOS FINAIS (uma vez, nesta ordem):
-- 1) Authentication > Users > Add user: crie o SEU usuário (e-mail + senha forte).
--    É assim que nasce o primeiro admin — nunca pelo site público.
-- 2) SQL Editor: rode a linha abaixo trocando SEU-EMAIL pelo seu e-mail
--    (marca você como super_admin no banco):
--    insert into public.profiles (id,email,role) select id,email,'super_admin' from auth.users where email='SEU-EMAIL' on conflict (id) do update set role='super_admin', email=excluded.email;
-- 3) Authentication > Providers > Email: desligue 'Allow new users to sign up',
--    para ninguém criar conta sozinho.
-- 4) Settings > API: copie Project URL + chave publicável (anon public).
--    Cole os dois na linha SUPABASE_PUBLICO do index.html antes de publicar
--    (chave publicável é pública por design; NUNCA a secreta/service_role).
-- 5) No site, toque em Admin e entre com seu e-mail e senha do Supabase.
--    Se o banco estiver vazio, Admin > Backup do banco > Enviar dados.
-- 6) Outro admin: Authentication > Users > Add user (você cria a conta) e,
--    logado como super admin no app, Admin > Cadastro > Acessos: marque o
--    papel Admin/Super admin dele. Admin comum não altera papéis.
