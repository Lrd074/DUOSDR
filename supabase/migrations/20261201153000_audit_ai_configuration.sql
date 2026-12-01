-- Record the actual AI setting key, never the potentially sensitive setting value.
create or replace function private.dev_set_admin_setting(p_key text, p_value jsonb)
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
    values(v_actor,'ai.config_changed','admin_setting',p_key,jsonb_build_object('setting_key',p_key));
end;
$$;

