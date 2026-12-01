create or replace function private.admin_access_context()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'admin_access',private.has_admin_access(),
    'owner',private.has_owner(),
    'dev_access',private.has_permission('dev_access'),
    'content_edit',private.has_permission('content_edit'),
    'content_publish',private.has_permission('content_publish')
  );
$$;

create or replace function private.owner_set_role(p_target_user_id uuid,p_role text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_actor uuid:=auth.uid(); v_role text:=upper(p_role);
begin
  if v_actor is null or not private.has_owner() then raise exception 'not authorized' using errcode='42501'; end if;
  if p_target_user_id=v_actor or v_role not in ('STUDENT','ADMIN','DEV') then raise exception 'invalid input' using errcode='22023'; end if;
  if exists(select 1 from public.user_roles where user_id=p_target_user_id and role='OWNER') then raise exception 'owner roles are managed outside the panel' using errcode='42501'; end if;
  if not exists(select 1 from auth.users where id=p_target_user_id) then raise exception 'user unavailable' using errcode='P0002'; end if;
  delete from public.user_roles where user_id=p_target_user_id and role in ('ADMIN','DEV','STUDENT');
  insert into public.user_roles(user_id,role) values(p_target_user_id,v_role);
  insert into public.admin_audit_logs(actor_user_id,action,target_user_id,resource_type,resource_id,metadata)
    values(v_actor,'role.changed',p_target_user_id,'user_role',v_role,jsonb_build_object('role',v_role));
end;
$$;
revoke all on function private.admin_access_context(),private.owner_set_role(uuid,text) from public,anon,authenticated;
grant execute on function private.admin_access_context(),private.owner_set_role(uuid,text) to authenticated;
