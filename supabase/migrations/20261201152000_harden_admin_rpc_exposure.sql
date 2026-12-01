-- Keep privileged implementations outside the PostgREST-exposed public schema.
alter function public.admin_grant_access(text,text,text,timestamptz) set schema private;
alter function public.admin_revoke_access(uuid) set schema private;
alter function public.owner_set_role(uuid,text) set schema private;
alter function public.dev_set_admin_setting(text,jsonb) set schema private;

revoke all on function private.admin_grant_access(text,text,text,timestamptz) from public, anon, authenticated;
revoke all on function private.admin_revoke_access(uuid) from public, anon, authenticated;
revoke all on function private.owner_set_role(uuid,text) from public, anon, authenticated;
revoke all on function private.dev_set_admin_setting(text,jsonb) from public, anon, authenticated;
grant execute on function private.admin_grant_access(text,text,text,timestamptz) to authenticated;
grant execute on function private.admin_revoke_access(uuid) to authenticated;
grant execute on function private.owner_set_role(uuid,text) to authenticated;
grant execute on function private.dev_set_admin_setting(text,jsonb) to authenticated;

-- Public PostgREST RPCs are invoker wrappers; the private implementations validate auth.uid().
create function public.admin_grant_access(p_email text, p_permission_type text, p_module_id text default null, p_expires_at timestamptz default null)
returns uuid language sql security invoker set search_path = '' as $$
  select private.admin_grant_access(p_email,p_permission_type,p_module_id,p_expires_at);
$$;
create function public.admin_revoke_access(p_grant_id uuid)
returns void language sql security invoker set search_path = '' as $$
  select private.admin_revoke_access(p_grant_id);
$$;
create function public.owner_set_role(p_target_user_id uuid,p_role text)
returns void language sql security invoker set search_path = '' as $$
  select private.owner_set_role(p_target_user_id,p_role);
$$;
create function public.dev_set_admin_setting(p_key text,p_value jsonb)
returns void language sql security invoker set search_path = '' as $$
  select private.dev_set_admin_setting(p_key,p_value);
$$;
revoke all on function public.admin_grant_access(text,text,text,timestamptz) from public, anon, authenticated;
revoke all on function public.admin_revoke_access(uuid) from public, anon, authenticated;
revoke all on function public.owner_set_role(uuid,text) from public, anon, authenticated;
revoke all on function public.dev_set_admin_setting(text,jsonb) from public, anon, authenticated;
grant execute on function public.admin_grant_access(text,text,text,timestamptz) to authenticated;
grant execute on function public.admin_revoke_access(uuid) to authenticated;
grant execute on function public.owner_set_role(uuid,text) to authenticated;
grant execute on function public.dev_set_admin_setting(text,jsonb) to authenticated;

-- Admins can review user roles and permission grants; STUDENT remains limited to self rows.
create policy "administrators read roles" on public.user_roles
  for select to authenticated using (private.has_admin_access());
create policy "administrators read permissions" on public.user_permissions
  for select to authenticated using (private.has_admin_access());
create policy "administrators read access grants" on public.access_grants
  for select to authenticated using (private.has_admin_access());
grant select on public.access_grants to authenticated;

