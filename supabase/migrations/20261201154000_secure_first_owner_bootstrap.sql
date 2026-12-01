-- Enforce a single OWNER in the database, even if two local bootstrap runs race.
create unique index user_roles_only_one_owner_idx
  on public.user_roles ((true)) where role = 'OWNER';

-- System bootstrap has no authenticated user actor; represent it explicitly in audit history.
alter table public.admin_audit_logs alter column actor_user_id drop not null;
alter table public.admin_audit_logs add column actor_type text not null default 'user'
  check (actor_type in ('user','system'));
alter table public.admin_audit_logs add column actor_identifier text;
alter table public.admin_audit_logs add constraint admin_audit_logs_actor_check check (
  (actor_type = 'user' and actor_user_id is not null and actor_identifier is null)
  or (actor_type = 'system' and actor_user_id is null and actor_identifier is not null)
);

create or replace function private.audit_first_owner_bootstrap()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_email text;
begin
  if new.role <> 'OWNER' then return new; end if;
  select lower(email) into v_email from auth.users where id = new.user_id;
  insert into public.admin_audit_logs(
    actor_user_id, actor_type, actor_identifier, action, target_user_id,
    target_email, resource_type, resource_id, metadata
  ) values (
    null, 'system', 'trusted_local_bootstrap', 'role.changed', new.user_id,
    v_email, 'user_role', 'OWNER', jsonb_build_object('source','bootstrap_first_owner','method','local_admin_auth_api')
  );
  return new;
end;
$$;
revoke all on function private.audit_first_owner_bootstrap() from public, anon, authenticated;
drop trigger if exists audit_first_owner_bootstrap on public.user_roles;
create trigger audit_first_owner_bootstrap
  after insert on public.user_roles
  for each row when (new.role = 'OWNER')
  execute function private.audit_first_owner_bootstrap();

-- The local secret-key script uses only the existing role table; no bootstrap RPC is exposed.
grant select, insert on public.user_roles to service_role;

