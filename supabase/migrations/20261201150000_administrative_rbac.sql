-- Administrative authorization foundation. The browser never writes roles or grants.
-- Existing role rows are preserved and normalized before expanding the role set.

alter table public.user_roles drop constraint if exists user_roles_role_check;
update public.user_roles set role = upper(role);
alter table public.user_roles
  add constraint user_roles_role_check check (role in ('STUDENT', 'ADMIN', 'DEV', 'OWNER'));

create or replace function private.create_profile_for_auth_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles(id, display_name)
    values(new.id, coalesce(nullif(new.raw_user_meta_data ->> 'display_name',''), 'Pessoa estudante'))
    on conflict(id) do nothing;
  insert into public.user_settings(user_id) values(new.id) on conflict(user_id) do nothing;
  insert into public.user_roles(user_id, role) values(new.id, 'STUDENT') on conflict do nothing;
  return new;
end;
$$;

create table public.user_permissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  permission_key text not null check (permission_key in ('ai_training', 'module_access', 'content_edit', 'content_publish')),
  module_id text references public.modules(id) on delete cascade,
  granted_by uuid not null references auth.users(id) on delete restrict,
  access_grant_id uuid unique,
  granted_at timestamptz not null default now(),
  expires_at timestamptz,
  revoked_at timestamptz,
  check ((permission_key = 'module_access') = (module_id is not null)),
  check (expires_at is null or expires_at > granted_at)
);
create index user_permissions_active_idx
  on public.user_permissions(user_id, permission_key, module_id, expires_at)
  where revoked_at is null;
alter table public.user_permissions enable row level security;
create policy "permissions read own" on public.user_permissions
  for select to authenticated using ((select auth.uid()) = user_id);
grant select on public.user_permissions to authenticated;
revoke insert, update, delete, truncate, references, trigger on public.user_permissions from anon, authenticated;

create table public.access_grants (
  id uuid primary key default gen_random_uuid(),
  normalized_email text not null check (normalized_email = lower(btrim(normalized_email)) and normalized_email <> ''),
  user_id uuid references auth.users(id) on delete set null,
  permission_type text not null check (permission_type in ('ai_training', 'module_access', 'content_edit', 'content_publish')),
  module_id text references public.modules(id) on delete cascade,
  status text not null check (status in ('pending', 'linked', 'revoked', 'expired')),
  granted_by uuid not null references auth.users(id) on delete restrict,
  granted_at timestamptz not null default now(),
  expires_at timestamptz,
  revoked_at timestamptz,
  check ((permission_type = 'module_access') = (module_id is not null)),
  check ((user_id is null and status in ('pending','expired','revoked')) or (user_id is not null and status in ('linked','revoked','expired'))),
  check ((status = 'revoked') = (revoked_at is not null)),
  check (expires_at is null or expires_at > granted_at)
);
create unique index access_grants_pending_unique
  on public.access_grants(normalized_email, permission_type, coalesce(module_id, ''))
  where status = 'pending';
create index access_grants_user_idx on public.access_grants(user_id, status, granted_at desc);
alter table public.user_permissions add constraint user_permissions_access_grant_fkey
  foreign key (access_grant_id) references public.access_grants(id) on delete set null;
alter table public.access_grants enable row level security;
revoke all on public.access_grants from public, anon, authenticated;

create table public.admin_audit_logs (
  id bigint generated always as identity primary key,
  actor_user_id uuid not null references auth.users(id) on delete restrict,
  action text not null check (action in ('permission.granted', 'permission.revoked', 'role.changed', 'module.access_granted', 'module.access_revoked', 'setting.changed')),
  target_user_id uuid references auth.users(id) on delete set null,
  target_email text,
  resource_type text not null,
  resource_id text,
  metadata jsonb not null default '{}'::jsonb check (jsonb_typeof(metadata) = 'object'),
  created_at timestamptz not null default now()
);
create index admin_audit_logs_created_idx on public.admin_audit_logs(created_at desc);
create index admin_audit_logs_target_idx on public.admin_audit_logs(target_user_id, created_at desc);
alter table public.admin_audit_logs enable row level security;
grant select on public.admin_audit_logs to authenticated;
revoke insert, update, delete, truncate, references, trigger on public.admin_audit_logs from public, anon, authenticated;

-- This table is deliberately limited to non-secret operational settings.
-- Provider credentials belong in Supabase Edge Function secrets.
create table public.admin_settings (
  id uuid primary key default gen_random_uuid(),
  setting_key text not null unique check (setting_key in ('ai.enabled', 'ai.provider', 'ai.model', 'ai.monthly_limit', 'ai.user_daily_limit')),
  setting_value jsonb not null,
  updated_by uuid not null references auth.users(id) on delete restrict,
  updated_at timestamptz not null default now()
);
alter table public.admin_settings enable row level security;
grant select on public.admin_settings to authenticated;
revoke insert, update, delete, truncate, references, trigger on public.admin_settings from public, anon, authenticated;

create or replace function private.has_role(p_role text)
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null and exists (
    select 1 from public.user_roles r where r.user_id = auth.uid() and r.role = upper(p_role)
  );
$$;
revoke all on function private.has_role(text) from public, anon;
grant execute on function private.has_role(text) to authenticated;

create or replace function private.has_owner()
returns boolean language sql stable security definer set search_path = '' as $$
  select private.has_role('OWNER');
$$;
revoke all on function private.has_owner() from public, anon;
grant execute on function private.has_owner() to authenticated;

create or replace function private.has_admin_access()
returns boolean language sql stable security definer set search_path = '' as $$
  select private.has_role('OWNER') or private.has_role('ADMIN');
$$;
revoke all on function private.has_admin_access() from public, anon;
grant execute on function private.has_admin_access() to authenticated;

create policy "administrators read audit" on public.admin_audit_logs
  for select to authenticated using (private.has_admin_access());
create policy "owner and developers read settings" on public.admin_settings
  for select to authenticated using (private.has_owner() or private.has_role('DEV'));

create or replace function private.has_permission(p_permission text, p_module_id text default null)
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null and (
    private.has_role('OWNER')
    or (p_permission = 'admin_access' and private.has_role('ADMIN'))
    or (p_permission = 'dev_access' and private.has_role('DEV'))
    or (p_permission = 'content_edit' and private.has_role('ADMIN'))
    or exists (
      select 1 from public.user_permissions p
      where p.user_id = auth.uid()
        and p.permission_key = p_permission
        and (p_permission <> 'module_access' or p.module_id = p_module_id)
        and p.revoked_at is null
        and (p.expires_at is null or p.expires_at > now())
    )
  );
$$;
revoke all on function private.has_permission(text,text) from public, anon;
grant execute on function private.has_permission(text,text) to authenticated;

create or replace function private.module_unlocked(p_module_id text)
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null and exists (
    select 1 from public.modules current_module
    join public.courses c on c.id = current_module.course_id and c.published
    where current_module.id = p_module_id
      and (
        private.has_permission('module_access', current_module.id)
        or not exists (
          select 1
          from public.modules prior_module
          join public.lessons prior_lesson on prior_lesson.module_id = prior_module.id
          where prior_module.course_id = current_module.course_id
            and prior_module.sort_order < current_module.sort_order
            and not exists (
              select 1 from public.user_lesson_progress progress
              where progress.user_id = auth.uid() and progress.lesson_id = prior_lesson.id
            )
        )
      )
  );
$$;
revoke all on function private.module_unlocked(text) from public, anon;
grant execute on function private.module_unlocked(text) to authenticated;

create or replace function private.lesson_unlocked(p_lesson_id text)
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null and exists (
    select 1 from public.lessons lesson
    where lesson.id = p_lesson_id
      and private.module_unlocked(lesson.module_id)
      and not exists (
        select 1 from public.lessons prior_lesson
        where prior_lesson.module_id = lesson.module_id
          and prior_lesson.sort_order < lesson.sort_order
          and not exists (
            select 1 from public.user_lesson_progress progress
            where progress.user_id = auth.uid() and progress.lesson_id = prior_lesson.id
          )
      )
  );
$$;
revoke all on function private.lesson_unlocked(text) from public, anon;
grant execute on function private.lesson_unlocked(text) to authenticated;

-- Role table remains self-readable but can only be changed by trusted database operations.
revoke insert, update, delete, truncate, references, trigger on public.user_roles from public, anon, authenticated;

create or replace function public.admin_grant_access(
  p_email text,
  p_permission_type text,
  p_module_id text default null,
  p_expires_at timestamptz default null
) returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_actor uuid := auth.uid();
  v_email text := lower(btrim(p_email));
  v_user uuid;
  v_grant uuid;
  v_status text;
begin
  if v_actor is null or not private.has_admin_access() then raise exception 'not authorized' using errcode = '42501'; end if;
  if v_email is null or v_email !~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$' then raise exception 'invalid input' using errcode = '22023'; end if;
  if p_permission_type not in ('ai_training', 'module_access', 'content_edit', 'content_publish') then raise exception 'invalid input' using errcode = '22023'; end if;
  if (p_permission_type = 'module_access') <> (p_module_id is not null) then raise exception 'invalid input' using errcode = '22023'; end if;
  if p_permission_type in ('content_edit', 'content_publish') and not private.has_owner() then raise exception 'not authorized' using errcode = '42501'; end if;
  if p_module_id is not null and not exists(select 1 from public.modules where id = p_module_id) then raise exception 'invalid input' using errcode = '22023'; end if;
  if p_expires_at is not null and p_expires_at <= now() then raise exception 'invalid input' using errcode = '22023'; end if;

  select u.id into v_user from auth.users u
    where lower(btrim(u.email)) = v_email and u.email_confirmed_at is not null limit 1;
  if v_user is null then
    v_status := 'pending';
    insert into public.access_grants(normalized_email, permission_type, module_id, status, granted_by, expires_at)
      values(v_email, p_permission_type, p_module_id, v_status, v_actor, p_expires_at)
      on conflict (normalized_email, permission_type, (coalesce(module_id, ''))) where status = 'pending'
      do update set granted_by = excluded.granted_by, granted_at = now(), expires_at = excluded.expires_at
      returning id into v_grant;
  else
    v_status := 'linked';
    insert into public.access_grants(normalized_email, user_id, permission_type, module_id, status, granted_by, expires_at)
      values(v_email, v_user, p_permission_type, p_module_id, v_status, v_actor, p_expires_at)
      returning id into v_grant;
    insert into public.user_permissions(user_id, permission_key, module_id, granted_by, access_grant_id, expires_at)
      values(v_user, p_permission_type, p_module_id, v_actor, v_grant, p_expires_at);
  end if;
  insert into public.admin_audit_logs(actor_user_id, action, target_user_id, target_email, resource_type, resource_id, metadata)
    values(v_actor, case when p_permission_type='module_access' then 'module.access_granted' else 'permission.granted' end,
      v_user, v_email, case when p_permission_type='module_access' then 'module' else 'permission' end,
      coalesce(p_module_id, p_permission_type), jsonb_build_object('permission_type', p_permission_type, 'status', v_status, 'expires_at', p_expires_at));
  return v_grant;
end;
$$;
revoke all on function public.admin_grant_access(text,text,text,timestamptz) from public, anon;
grant execute on function public.admin_grant_access(text,text,text,timestamptz) to authenticated;

create or replace function public.admin_revoke_access(p_grant_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_actor uuid := auth.uid(); v_grant public.access_grants%rowtype;
begin
  if v_actor is null or not private.has_admin_access() then raise exception 'not authorized' using errcode = '42501'; end if;
  select * into v_grant from public.access_grants where id = p_grant_id for update;
  if not found or v_grant.status in ('revoked', 'expired') then raise exception 'grant unavailable' using errcode = 'P0002'; end if;
  if v_grant.permission_type in ('content_edit', 'content_publish') and not private.has_owner() then raise exception 'not authorized' using errcode = '42501'; end if;
  update public.access_grants set status='revoked', revoked_at=now() where id=p_grant_id;
  update public.user_permissions set revoked_at=now()
    where access_grant_id=p_grant_id and revoked_at is null;
  insert into public.admin_audit_logs(actor_user_id, action, target_user_id, target_email, resource_type, resource_id, metadata)
    values(v_actor, case when v_grant.permission_type='module_access' then 'module.access_revoked' else 'permission.revoked' end,
      v_grant.user_id, v_grant.normalized_email, case when v_grant.permission_type='module_access' then 'module' else 'permission' end,
      coalesce(v_grant.module_id, v_grant.permission_type), jsonb_build_object('permission_type', v_grant.permission_type));
end;
$$;
revoke all on function public.admin_revoke_access(uuid) from public, anon;
grant execute on function public.admin_revoke_access(uuid) to authenticated;

create or replace function public.owner_set_role(p_target_user_id uuid, p_role text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_actor uuid := auth.uid(); v_role text := upper(p_role);
begin
  if v_actor is null or not private.has_owner() then raise exception 'not authorized' using errcode = '42501'; end if;
  if p_target_user_id = v_actor or v_role not in ('STUDENT','ADMIN','DEV') then raise exception 'invalid input' using errcode = '22023'; end if;
  if not exists(select 1 from auth.users where id=p_target_user_id) then raise exception 'user unavailable' using errcode = 'P0002'; end if;
  delete from public.user_roles where user_id=p_target_user_id and role in ('ADMIN','DEV','STUDENT');
  insert into public.user_roles(user_id, role) values(p_target_user_id, v_role);
  insert into public.admin_audit_logs(actor_user_id, action, target_user_id, resource_type, resource_id, metadata)
    values(v_actor, 'role.changed', p_target_user_id, 'user_role', v_role, jsonb_build_object('role', v_role));
end;
$$;
revoke all on function public.owner_set_role(uuid,text) from public, anon;
grant execute on function public.owner_set_role(uuid,text) to authenticated;

create or replace function public.dev_set_admin_setting(p_key text, p_value jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare v_actor uuid := auth.uid();
begin
  if v_actor is null or not (private.has_owner() or private.has_role('DEV')) then raise exception 'not authorized' using errcode = '42501'; end if;
  if p_key not in ('ai.enabled','ai.provider','ai.model','ai.monthly_limit','ai.user_daily_limit') or p_value is null then raise exception 'invalid input' using errcode = '22023'; end if;
  if p_key = 'ai.enabled' and jsonb_typeof(p_value) <> 'boolean' then raise exception 'invalid input' using errcode = '22023'; end if;
  if p_key in ('ai.monthly_limit','ai.user_daily_limit') and (jsonb_typeof(p_value) <> 'number' or (p_value #>> '{}')::numeric < 0) then raise exception 'invalid input' using errcode = '22023'; end if;
  if p_key in ('ai.provider','ai.model') and jsonb_typeof(p_value) <> 'string' then raise exception 'invalid input' using errcode = '22023'; end if;
  insert into public.admin_settings(setting_key,setting_value,updated_by,updated_at)
    values(p_key,p_value,v_actor,now())
    on conflict(setting_key) do update set setting_value=excluded.setting_value,updated_by=excluded.updated_by,updated_at=now();
  insert into public.admin_audit_logs(actor_user_id, action, resource_type, resource_id, metadata)
    values(v_actor,'setting.changed','admin_setting',p_key,jsonb_build_object('setting_key',p_key));
end;
$$;
revoke all on function public.dev_set_admin_setting(text,jsonb) from public, anon;
grant execute on function public.dev_set_admin_setting(text,jsonb) to authenticated;

create or replace function private.attach_pending_access_grants()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_email text := lower(btrim(new.email)); v_grant record;
begin
  if new.email_confirmed_at is null or v_email is null then return new; end if;
  for v_grant in
    select g.id, g.permission_type, g.module_id, g.granted_by, g.expires_at
    from public.access_grants g
    where g.normalized_email=v_email and g.status='pending'
    for update
  loop
    if v_grant.expires_at is not null and v_grant.expires_at <= now() then
      update public.access_grants set status='expired' where id=v_grant.id;
    else
      update public.access_grants set user_id=new.id, status='linked' where id=v_grant.id;
      insert into public.user_permissions(user_id,permission_key,module_id,granted_by,access_grant_id,expires_at)
        values(new.id,v_grant.permission_type,v_grant.module_id,v_grant.granted_by,v_grant.id,v_grant.expires_at)
        on conflict(access_grant_id) do nothing;
    end if;
  end loop;
  return new;
end;
$$;
revoke all on function private.attach_pending_access_grants() from public, anon, authenticated;
drop trigger if exists on_auth_user_confirmed_attach_grants on auth.users;
create trigger on_auth_user_confirmed_attach_grants
  after insert or update of email, email_confirmed_at on auth.users
  for each row execute function private.attach_pending_access_grants();

-- The sequential curriculum remains intact; a module grant only overrides prior-module completion.
drop policy if exists "lesson content read unlocked" on private.lesson_content;
create policy "lesson content read unlocked" on private.lesson_content
  for select to authenticated using (private.lesson_unlocked(lesson_content.lesson_id));
drop policy if exists "exercise content read unlocked" on private.exercise_content;
create policy "exercise content read unlocked" on private.exercise_content
  for select to authenticated using (private.lesson_unlocked(exercise_content.lesson_id));

create or replace function public.get_lesson_content(p_lesson_id text)
returns jsonb language plpgsql stable security invoker set search_path = '' as $$
declare v_result jsonb;
begin
  if auth.uid() is null then raise exception 'authentication required' using errcode = '42501'; end if;
  if not private.lesson_unlocked(p_lesson_id) then raise exception 'lesson prerequisite incomplete' using errcode = '42501'; end if;
  select jsonb_build_object(
    'id', l.id, 'title', l.title, 'explain', lc.explanation, 'example', lc.example,
    'workUse', coalesce(nullif(lc.work_use, ''), m.goal), 'sourceIds', to_jsonb(lc.source_ids),
    'questions', coalesce((select jsonb_agg(jsonb_build_object(
      'id', ec.exercise_id, 'prompt', ec.prompt, 'choices', ec.choices,
      'answer', ec.correct_index, 'why', ec.explanation) order by ec.sort_order)
      from private.exercise_content ec where ec.lesson_id=l.id), '[]'::jsonb)
  ) into v_result
  from public.lessons l join public.modules m on m.id=l.module_id
  join private.lesson_content lc on lc.lesson_id=l.id where l.id=p_lesson_id;
  if v_result is null then raise exception 'lesson unavailable' using errcode = 'P0002'; end if;
  return v_result;
end;
$$;
revoke all on function public.get_lesson_content(text) from public, anon, authenticated;
grant execute on function public.get_lesson_content(text) to authenticated;

-- The existing XP trigger still requires every prior module unless this exact module
-- has an active, explicit administrator grant. Lesson order inside the module remains required.
create or replace function private.award_lesson_xp()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_module text; v_previous text; v_total integer; v_answered integer;
begin
  if new.user_id is distinct from auth.uid() then raise exception 'user mismatch'; end if;
  select module_id into v_module from public.lessons where id = new.lesson_id;
  if v_module is null then raise exception 'unknown lesson'; end if;
  if not private.has_permission('module_access', v_module) then
    select id into v_previous
    from public.modules
    where course_id = (select course_id from public.modules where id=v_module)
      and sort_order = (select sort_order-1 from public.modules where id=v_module);
    if v_previous is not null and exists(
      select 1 from public.lessons l where l.module_id=v_previous
        and not exists(select 1 from public.user_lesson_progress p where p.user_id=new.user_id and p.lesson_id=l.id)
    ) then raise exception 'previous unit is incomplete'; end if;
  end if;
  if exists(
    select 1 from public.lessons prior
    join public.lessons current on current.module_id=prior.module_id
    where current.id=new.lesson_id and prior.sort_order < current.sort_order
      and not exists(select 1 from public.user_lesson_progress p where p.user_id=new.user_id and p.lesson_id=prior.id)
  ) then raise exception 'previous lesson is incomplete'; end if;
  select count(*) into v_total from public.exercises where lesson_id=new.lesson_id;
  select count(*) into v_answered from public.exercise_attempts a join public.exercises e on e.id=a.exercise_id
    where a.user_id=new.user_id and e.lesson_id=new.lesson_id;
  if v_total=0 or v_answered<v_total then raise exception 'answer all lesson exercises first'; end if;
  insert into public.xp_events(user_id,lesson_id,amount,reason) values(new.user_id,new.lesson_id,25,'lesson_complete') on conflict do nothing;
  insert into public.daily_activity(user_id,activity_date,lessons_completed,xp_earned)
    values(new.user_id,(now() at time zone 'America/Sao_Paulo')::date,1,25)
    on conflict(user_id,activity_date) do update set lessons_completed=public.daily_activity.lessons_completed+1,xp_earned=public.daily_activity.xp_earned+25;
  return new;
end;
$$;

comment on table public.user_permissions is 'Individual active/revoked permissions; changed only by validated database RPCs.';
comment on table public.access_grants is 'Email-based grants, linked only to a verified Supabase Auth identity.';
comment on table public.admin_settings is 'Non-secret feature configuration only. Store credentials in Supabase Edge Function secrets.';
comment on function public.owner_set_role(uuid,text) is 'The public API cannot grant OWNER. Bootstrap the first OWNER using the documented trusted SQL Editor procedure.';

