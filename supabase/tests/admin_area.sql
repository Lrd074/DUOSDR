-- Integration checks for Prompt 5B. Uses only temporary Auth fixtures and rolls back.
begin;

insert into auth.users(id,aud,role,email,encrypted_password,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at)
values
  ('f0000000-0000-4000-8000-000000000006','authenticated','authenticated','sdr-admin-area-student@example.invalid','',now(),'{}','{}',now(),now()),
  ('f0000000-0000-4000-8000-000000000007','authenticated','authenticated','sdr-admin-area-admin@example.invalid','',now(),'{}','{}',now(),now())
on conflict(id) do nothing;
insert into public.user_roles(user_id,role) values ('f0000000-0000-4000-8000-000000000007','ADMIN') on conflict do nothing;

create temporary table admin_area_test_identity as
select coalesce((select user_id from public.user_roles where role='OWNER' limit 1),'f0000000-0000-4000-8000-000000000008'::uuid) as owner_id;
insert into auth.users(id,aud,role,email,encrypted_password,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at)
select owner_id,'authenticated','authenticated','sdr-admin-area-owner@example.invalid','',now(),'{}','{}',now(),now()
from admin_area_test_identity
where not exists(select 1 from public.user_roles where role='OWNER');
insert into public.user_roles(user_id,role)
select owner_id,'OWNER' from admin_area_test_identity
where not exists(select 1 from public.user_roles where role='OWNER')
on conflict do nothing;

set local role authenticated;
select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000006","role":"authenticated"}',true);
do $$ begin
  if (public.admin_access_context()->>'admin_access')::boolean then raise exception 'STUDENT entered the ADM area'; end if;
  begin
    perform public.admin_dashboard_summary();
    raise exception 'STUDENT read the ADM dashboard';
  exception when insufficient_privilege then null; end;
end $$;

select set_config('request.jwt.claims','{"sub":"f0000000-0000-4000-8000-000000000007","role":"authenticated"}',true);
do $$ declare v_result jsonb; begin
  if not (public.admin_access_context()->>'admin_access')::boolean then raise exception 'ADMIN could not enter the ADM area'; end if;
  if (public.admin_access_context()->>'owner')::boolean then raise exception 'ADMIN was treated as OWNER'; end if;
  v_result:=public.admin_dashboard_summary();
  if not (v_result ? 'total_users' and v_result ? 'active_users_30d' and v_result ? 'published_modules' and v_result ? 'recent_activity') then raise exception 'dashboard metrics are incomplete'; end if;
  if (public.admin_list_users('', 'all', 10, 0)->>'total')::integer < 2 then raise exception 'ADMIN user search did not include Auth users'; end if;
  perform public.admin_list_modules();
  begin
    perform public.owner_set_role('f0000000-0000-4000-8000-000000000006','DEV');
    raise exception 'ADMIN changed a role';
  exception when insufficient_privilege then null; end;
  begin
    perform public.admin_get_content_editor('lesson','does-not-exist');
    raise exception 'content editor returned a missing lesson';
  exception when no_data_found then null; end;
end $$;

reset role;
select set_config('request.jwt.claims',jsonb_build_object('sub',(select owner_id::text from admin_area_test_identity),'role','authenticated')::text,true);
set local role authenticated;
do $$ declare v_context jsonb; begin
  v_context:=public.admin_access_context();
  if not (v_context->>'owner')::boolean or not (v_context->>'admin_access')::boolean then raise exception 'OWNER area access was not recognized'; end if;
  perform public.owner_set_role('f0000000-0000-4000-8000-000000000007','DEV');
  if not exists(select 1 from public.user_roles where user_id='f0000000-0000-4000-8000-000000000007' and role='DEV') then raise exception 'OWNER could not assign DEV'; end if;
  perform public.owner_set_role('f0000000-0000-4000-8000-000000000007','ADMIN');
  begin
    perform public.owner_set_role('f0000000-0000-4000-8000-000000000006','OWNER');
    raise exception 'Panel promoted a user to OWNER';
  exception when invalid_parameter_value then null; end;
end $$;

reset role;
rollback;
