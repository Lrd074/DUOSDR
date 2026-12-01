-- Integration checks using fictional Auth identities. The final rollback removes all fixtures.
begin;

insert into auth.users(id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
values
 ('f0000000-0000-4000-8000-000000000001','authenticated','authenticated','sdr-rbac-student@example.invalid','',now(),'{}','{}',now(),now()),
 ('f0000000-0000-4000-8000-000000000002','authenticated','authenticated','sdr-rbac-admin@example.invalid','',now(),'{}','{}',now(),now()),
 ('f0000000-0000-4000-8000-000000000003','authenticated','authenticated','sdr-rbac-dev@example.invalid','',now(),'{}','{}',now(),now()),
 ('f0000000-0000-4000-8000-000000000004','authenticated','authenticated','sdr-rbac-pending@example.invalid','',null,'{}','{}',now(),now()),
 ('f0000000-0000-4000-8000-000000000005','authenticated','authenticated','sdr-rbac-owner@example.invalid','',now(),'{}','{}',now(),now());
insert into public.user_roles(user_id,role) values
 ('f0000000-0000-4000-8000-000000000002','ADMIN'),
 ('f0000000-0000-4000-8000-000000000003','DEV'),
 ('f0000000-0000-4000-8000-000000000005','OWNER');
do $$ begin
  begin
    insert into public.user_roles(user_id,role) values ('f0000000-0000-4000-8000-000000000001','OWNER');
    raise exception 'database allowed a second OWNER';
  exception when unique_violation then null; end;
  if not exists(select 1 from public.admin_audit_logs where actor_type='system' and actor_identifier='trusted_local_bootstrap' and target_user_id='f0000000-0000-4000-8000-000000000005' and action='role.changed') then raise exception 'first OWNER was not audited'; end if;
end $$;
insert into public.user_permissions(user_id,permission_key,granted_by,granted_at,expires_at)
values ('f0000000-0000-4000-8000-000000000003','ai_training','f0000000-0000-4000-8000-000000000002',now()-interval '2 days',now()-interval '1 day');

-- Student cannot self-promote, access either protected area, or change a role row.
set local role authenticated;
select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000001","role":"authenticated"}',true);
do $$ begin
  if private.has_admin_access() or private.has_role('DEV') then raise exception 'student gained privileged role'; end if;
  if has_table_privilege(current_user,'public.user_roles','UPDATE') or has_table_privilege(current_user,'public.user_roles','INSERT') then raise exception 'role table writable by student'; end if;
  if exists(select 1 from public.user_permissions where user_id <> auth.uid()) then raise exception 'student read another user permission'; end if;
  begin
    perform public.owner_set_role(auth.uid(),'OWNER');
    raise exception 'student promoted self to OWNER';
  exception when insufficient_privilege then null; end;
  if private.has_permission('dev_access') then raise exception 'student gained DEV area access'; end if;
  if private.module_unlocked((select id from public.modules order by sort_order offset 1 limit 1)) then raise exception 'later module opened without prerequisite'; end if;
end $$;

-- ADMIN has no secret setting access, but can grant AI and one module exception.
select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000002","role":"authenticated"}',true);
do $$ declare v_module text; begin
  if not private.has_admin_access() then raise exception 'ADMIN could not access ADM area'; end if;
  if exists(select 1 from public.admin_settings) then raise exception 'admin read developer settings'; end if;
  if private.has_permission('dev_access') then raise exception 'admin gained DEV area access'; end if;
  select id into v_module from public.modules order by sort_order offset 1 limit 1;
  perform public.admin_grant_access('SDR-RBAC-STUDENT@example.invalid','ai_training',null,null);
  perform public.admin_grant_access('sdr-rbac-student@example.invalid','module_access',v_module,null);
  perform public.admin_grant_access('sdr-rbac-pending@example.invalid','ai_training',null,null);
  begin
    perform public.owner_set_role('f0000000-0000-4000-8000-000000000001','DEV');
    raise exception 'admin promoted a user to DEV';
  exception when insufficient_privilege then null; end;
end $$;

-- Pending grants attach only after Auth marks the matching email verified.
reset role;
update auth.users set email_confirmed_at=now() where id='f0000000-0000-4000-8000-000000000004';
set local role authenticated;
select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000004","role":"authenticated"}',true);
do $$ begin
  if not private.has_permission('ai_training') then raise exception 'verified pending grant did not attach'; end if;
  if not exists(select 1 from public.user_permissions where user_id=auth.uid() and permission_key='ai_training' and revoked_at is null) then raise exception 'pending grant has no verified identity'; end if;
end $$;

-- The module grant is independent of prior XP/progress; inner lesson sequencing remains.
select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000001","role":"authenticated"}',true);
do $$ declare v_module text; v_first text; v_second text; begin
  select id into v_module from public.modules order by sort_order offset 1 limit 1;
  select id into v_first from public.lessons where module_id=v_module order by sort_order limit 1;
  select id into v_second from public.lessons where module_id=v_module order by sort_order offset 1 limit 1;
  if not private.has_permission('ai_training') then raise exception 'AI permission not available'; end if;
  if not private.module_unlocked(v_module) or not private.lesson_unlocked(v_first) then raise exception 'module exception did not open lesson'; end if;
  if private.lesson_unlocked(v_second) then raise exception 'module exception skipped lesson order'; end if;
  if exists(select 1 from public.user_lesson_progress where user_id=auth.uid()) then raise exception 'module grant fabricated progress'; end if;
end $$;

-- DEV cannot promote an account to OWNER; expired or revoked grants do not authorize.
select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000003","role":"authenticated"}',true);
do $$ begin
  begin
    perform public.owner_set_role('f0000000-0000-4000-8000-000000000001','OWNER');
    raise exception 'developer promoted a user to OWNER';
  exception when insufficient_privilege then null; end;
  if private.has_permission('ai_training') then raise exception 'expired permission still authorizes'; end if;
  if private.has_admin_access() then raise exception 'DEV gained ADM area access'; end if;
  if not private.has_permission('dev_access') then raise exception 'DEV could not access DEV area'; end if;
  perform public.dev_set_admin_setting('ai.enabled','false'::jsonb);
end $$;

select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000002","role":"authenticated"}',true);
do $$ declare v_grant uuid; begin
  v_grant := public.admin_grant_access('sdr-rbac-dev@example.invalid','ai_training',null,null);
  perform public.admin_revoke_access(v_grant);
end $$;
select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000003","role":"authenticated"}',true);
do $$ begin
  if private.has_permission('ai_training') then raise exception 'revoked grant still authorizes'; end if;
end $$;
-- A fresh token containing only the stable identity still receives permissions from the live role table.
select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000005","role":"authenticated"}',true);
do $$ begin
  if not private.has_admin_access() or not private.has_permission('dev_access') then raise exception 'OWNER role did not persist for a fresh login'; end if;
  perform public.owner_set_role('f0000000-0000-4000-8000-000000000004','ADMIN');
  if not exists(select 1 from public.user_roles where user_id='f0000000-0000-4000-8000-000000000004' and role='ADMIN') then raise exception 'OWNER could not assign ADMIN'; end if;
end $$;
reset role;
do $$ begin
  if not exists(select 1 from public.admin_audit_logs where actor_user_id='f0000000-0000-4000-8000-000000000003' and action='ai.config_changed' and resource_id='ai.enabled') then raise exception 'AI setting change missing sanitized audit'; end if;
end $$;

rollback;

