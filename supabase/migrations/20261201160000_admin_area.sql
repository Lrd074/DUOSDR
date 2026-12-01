-- Admin-only operational surface. All mutations are private SECURITY DEFINER routines
-- reached through invoker RPC wrappers; each routine rechecks the live role tables.
alter table public.access_grants add column admin_note text check (admin_note is null or char_length(admin_note) <= 500);
alter table public.modules add column published boolean not null default true;
alter table public.modules add column archived_at timestamptz;
alter table public.lessons add column published boolean not null default true;
alter table public.lessons add column archived_at timestamptz;

drop policy if exists "module read" on public.modules;
create policy "module read" on public.modules for select to anon, authenticated
  using (published and archived_at is null and exists(select 1 from public.courses c where c.id=course_id and c.published));
drop policy if exists "lesson read" on public.lessons;
create policy "lesson read" on public.lessons for select to anon, authenticated
  using (published and archived_at is null and exists(select 1 from public.modules m join public.courses c on c.id=m.course_id where m.id=module_id and m.published and m.archived_at is null and c.published));
grant select (published, archived_at) on public.modules to anon, authenticated;
grant select (published, archived_at) on public.lessons to anon, authenticated;

create table public.content_revisions (
  id uuid primary key default gen_random_uuid(),
  resource_type text not null check (resource_type in ('module','lesson')),
  resource_id text not null,
  version integer not null check (version > 0),
  status text not null check (status in ('draft','review','published','archived')),
  payload jsonb not null check (jsonb_typeof(payload)='object'),
  change_note text not null default '' check (char_length(change_note) <= 500),
  source_reviewed boolean not null default false,
  source_review_note text check (source_review_note is null or char_length(source_review_note) <= 1000),
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  published_by uuid references auth.users(id) on delete set null,
  published_at timestamptz,
  unique(resource_type, resource_id, version)
);
create index content_revisions_resource_idx on public.content_revisions(resource_type,resource_id,version desc);
create index content_revisions_status_idx on public.content_revisions(status,created_at desc);
alter table public.content_revisions enable row level security;
create policy "administrators read content revisions" on public.content_revisions
  for select to authenticated using (private.has_admin_access());
grant select on public.content_revisions to authenticated;
revoke insert,update,delete,truncate,references,trigger on public.content_revisions from public,anon,authenticated;
alter table public.modules add column current_revision_id uuid references public.content_revisions(id) on delete restrict;
alter table public.lessons add column current_revision_id uuid references public.content_revisions(id) on delete restrict;

alter table public.admin_audit_logs drop constraint if exists admin_audit_logs_action_check;
alter table public.admin_audit_logs add constraint admin_audit_logs_action_check check (action in (
  'permission.granted','permission.updated','permission.revoked','role.changed',
  'module.access_granted','module.access_revoked','module.archived','lesson.archived',
  'setting.changed','content.edited','content.reviewed','content.published','ai.config_changed'
));

create or replace function private.admin_require_access()
returns void language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is null or not private.has_admin_access() then raise exception 'not authorized' using errcode='42501'; end if;
end;
$$;
revoke all on function private.admin_require_access() from public,anon,authenticated;
grant execute on function private.admin_require_access() to authenticated;

create or replace function private.admin_access_context()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'admin_access',private.has_admin_access(),
    'dev_access',private.has_permission('dev_access'),
    'content_edit',private.has_permission('content_edit'),
    'content_publish',private.has_permission('content_publish')
  );
$$;
revoke all on function private.admin_access_context() from public,anon,authenticated;
grant execute on function private.admin_access_context() to authenticated;

create or replace function private.admin_dashboard_summary()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v jsonb;
begin
  perform private.admin_require_access();
  select jsonb_build_object(
    'total_users',(select count(*) from auth.users),
    'active_users_30d',(select count(*) from auth.users where last_sign_in_at >= now()-interval '30 days'),
    'users_with_ai',(select count(distinct p.user_id) from public.user_permissions p where p.permission_key='ai_training' and p.revoked_at is null and (p.expires_at is null or p.expires_at>now())),
    'pending_grants',(select count(*) from public.access_grants g where g.status='pending' and (g.expires_at is null or g.expires_at>now())),
    'published_modules',(select count(*) from public.modules m join public.courses c on c.id=m.course_id where m.published and m.archived_at is null and c.published),
    'draft_modules',(select count(distinct resource_id) from public.content_revisions where resource_type='module' and status in ('draft','review'))+(select count(*) from public.modules m where not published and archived_at is null and not exists(select 1 from public.content_revisions r where r.resource_type='module' and r.resource_id=m.id and r.status in ('draft','review'))),
    'ai_enabled',coalesce((select setting_value from public.admin_settings where setting_key='ai.enabled'),'false'::jsonb),
    'recent_activity',coalesce((select jsonb_agg(to_jsonb(a) order by a.created_at desc) from (select id,actor_user_id,actor_type,actor_identifier,action,target_user_id,target_email,resource_type,resource_id,metadata,created_at from public.admin_audit_logs order by created_at desc limit 8) a),'[]'::jsonb)
  ) into v;
  return v;
end;
$$;
revoke all on function private.admin_dashboard_summary() from public,anon,authenticated;
grant execute on function private.admin_dashboard_summary() to authenticated;

create or replace function private.admin_list_users(p_search text default '',p_filter text default 'all',p_limit integer default 50,p_offset integer default 0)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_items jsonb; v_total bigint; v_search text:=coalesce(p_search,''); v_filter text:=coalesce(p_filter,'all');
begin
  perform private.admin_require_access();
  if v_filter not in ('all','STUDENT','ADMIN','DEV','ai','no_ai','pending') then raise exception 'invalid filter' using errcode='22023'; end if;
  if v_filter='pending' then
    select count(*) into v_total from public.access_grants g where g.status='pending' and (g.expires_at is null or g.expires_at>now()) and (v_search='' or g.normalized_email ilike '%'||v_search||'%');
    select coalesce(jsonb_agg(jsonb_build_object('id',g.id,'email',g.normalized_email,'name',null,'created_at',g.granted_at,'role','PENDENTE','confirmed',false,'ai_access',g.permission_type='ai_training','early_modules',case when g.permission_type='module_access' then 1 else 0 end,'last_sign_in_at',null,'pending',true,'permission_type',g.permission_type,'module_id',g.module_id,'expires_at',g.expires_at) order by g.granted_at desc),'[]'::jsonb)
      into v_items from (select * from public.access_grants g where g.status='pending' and (g.expires_at is null or g.expires_at>now()) and (v_search='' or g.normalized_email ilike '%'||v_search||'%') order by granted_at desc limit least(greatest(coalesce(p_limit,50),1),100) offset greatest(coalesce(p_offset,0),0)) g;
  else
    select count(*) into v_total from auth.users u left join public.profiles p on p.id=u.id
    where (v_search='' or u.email ilike '%'||v_search||'%' or p.display_name ilike '%'||v_search||'%')
      and (v_filter='all' or (v_filter in ('STUDENT','ADMIN','DEV') and (select r.role from public.user_roles r where r.user_id=u.id order by case r.role when 'OWNER' then 0 when 'ADMIN' then 1 when 'DEV' then 2 else 3 end limit 1)=v_filter)
        or (v_filter='ai' and exists(select 1 from public.user_permissions q where q.user_id=u.id and q.permission_key='ai_training' and q.revoked_at is null and (q.expires_at is null or q.expires_at>now())))
        or (v_filter='no_ai' and not exists(select 1 from public.user_permissions q where q.user_id=u.id and q.permission_key='ai_training' and q.revoked_at is null and (q.expires_at is null or q.expires_at>now()))));
    select coalesce(jsonb_agg(x.row_data order by x.created_at desc),'[]'::jsonb) into v_items from (
      select u.created_at,jsonb_build_object('id',u.id,'email',u.email,'name',coalesce(p.display_name,''),'created_at',u.created_at,'role',coalesce((select r.role from public.user_roles r where r.user_id=u.id order by case r.role when 'OWNER' then 0 when 'ADMIN' then 1 when 'DEV' then 2 else 3 end limit 1),'STUDENT'),'confirmed',u.email_confirmed_at is not null,
        'ai_access',exists(select 1 from public.user_permissions q where q.user_id=u.id and q.permission_key='ai_training' and q.revoked_at is null and (q.expires_at is null or q.expires_at>now())),
        'early_modules',(select count(*) from public.user_permissions q where q.user_id=u.id and q.permission_key='module_access' and q.revoked_at is null and (q.expires_at is null or q.expires_at>now())),
        'last_sign_in_at',u.last_sign_in_at,'pending',false) as row_data
      from auth.users u left join public.profiles p on p.id=u.id
      where (v_search='' or u.email ilike '%'||v_search||'%' or p.display_name ilike '%'||v_search||'%')
        and (v_filter='all' or (v_filter in ('STUDENT','ADMIN','DEV') and (select r.role from public.user_roles r where r.user_id=u.id order by case r.role when 'OWNER' then 0 when 'ADMIN' then 1 when 'DEV' then 2 else 3 end limit 1)=v_filter)
          or (v_filter='ai' and exists(select 1 from public.user_permissions q where q.user_id=u.id and q.permission_key='ai_training' and q.revoked_at is null and (q.expires_at is null or q.expires_at>now())))
          or (v_filter='no_ai' and not exists(select 1 from public.user_permissions q where q.user_id=u.id and q.permission_key='ai_training' and q.revoked_at is null and (q.expires_at is null or q.expires_at>now()))))
      order by u.created_at desc limit least(greatest(coalesce(p_limit,50),1),100) offset greatest(coalesce(p_offset,0),0)
    ) x;
  end if;
  return jsonb_build_object('items',coalesce(v_items,'[]'::jsonb),'total',v_total);
end;
$$;
revoke all on function private.admin_list_users(text,text,integer,integer) from public,anon,authenticated;
grant execute on function private.admin_list_users(text,text,integer,integer) to authenticated;

create or replace function private.module_unlocked(p_module_id text)
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null and exists (
    select 1 from public.modules current_module
    join public.courses c on c.id=current_module.course_id and c.published
    where current_module.id=p_module_id and current_module.published and current_module.archived_at is null
      and (private.has_permission('module_access',current_module.id) or not exists (
        select 1 from public.modules prior_module join public.lessons prior_lesson on prior_lesson.module_id=prior_module.id
        where prior_module.course_id=current_module.course_id and prior_module.sort_order<current_module.sort_order
          and prior_module.published and prior_module.archived_at is null and prior_lesson.published and prior_lesson.archived_at is null
          and not exists(select 1 from public.user_lesson_progress p where p.user_id=auth.uid() and p.lesson_id=prior_lesson.id)
      ))
  );
$$;
create or replace function private.lesson_unlocked(p_lesson_id text)
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null and exists(select 1 from public.lessons l where l.id=p_lesson_id and l.published and l.archived_at is null
    and private.module_unlocked(l.module_id) and not exists(
      select 1 from public.lessons prior where prior.module_id=l.module_id and prior.sort_order<l.sort_order
        and prior.published and prior.archived_at is null
        and not exists(select 1 from public.user_lesson_progress p where p.user_id=auth.uid() and p.lesson_id=prior.id)
    ));
$$;
revoke all on function private.module_unlocked(text),private.lesson_unlocked(text) from public,anon,authenticated;
grant execute on function private.module_unlocked(text),private.lesson_unlocked(text) to authenticated;

create or replace function private.admin_list_modules()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v jsonb;
begin
  perform private.admin_require_access();
  select coalesce(jsonb_agg(jsonb_build_object('id',m.id,'course_id',m.course_id,'sort_order',m.sort_order,'title',m.title,'goal',m.goal,'published',m.published,'archived_at',m.archived_at,'lessons',coalesce((select jsonb_agg(jsonb_build_object('id',l.id,'sort_order',l.sort_order,'title',l.title,'published',l.published,'archived_at',l.archived_at) order by l.sort_order) from public.lessons l where l.module_id=m.id),'[]'::jsonb)) order by m.sort_order),'[]'::jsonb)
    into v from public.modules m;
  return v;
end;
$$;
revoke all on function private.admin_list_modules() from public,anon,authenticated;
grant execute on function private.admin_list_modules() to authenticated;

create or replace function private.admin_user_modules(p_user_id uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v jsonb;
begin
  perform private.admin_require_access();
  if not exists(select 1 from auth.users where id=p_user_id) then raise exception 'user unavailable' using errcode='P0002'; end if;
  select coalesce(jsonb_agg(jsonb_build_object('id',m.id,'title',m.title,'sort_order',m.sort_order,'published',m.published,'completed',coalesce(done.n,0)=coalesce(total.n,0) and coalesce(total.n,0)>0,'completed_lessons',coalesce(done.n,0),'total_lessons',coalesce(total.n,0),'normally_unlocked',coalesce(prior.missing,0)=0,'grant_id',g.id,'grant_expires_at',g.expires_at,'grant_status',case when g.id is null then null when g.revoked_at is not null then 'revoked' when g.expires_at is not null and g.expires_at<=now() then 'expired' else 'active' end) order by m.sort_order),'[]'::jsonb)
    into v from public.modules m
      left join lateral (select count(*) n from public.lessons l where l.module_id=m.id) total on true
      left join lateral (select count(*) n from public.lessons l join public.user_lesson_progress p on p.lesson_id=l.id and p.user_id=p_user_id where l.module_id=m.id) done on true
      left join lateral (select count(*) missing from public.modules pm join public.lessons pl on pl.module_id=pm.id where pm.course_id=m.course_id and pm.sort_order<m.sort_order and not exists(select 1 from public.user_lesson_progress p where p.user_id=p_user_id and p.lesson_id=pl.id)) prior on true
      left join lateral (select p.access_grant_id id,p.expires_at,p.revoked_at from public.user_permissions p where p.user_id=p_user_id and p.permission_key='module_access' and p.module_id=m.id order by p.granted_at desc limit 1) g on true;
  return v;
end;
$$;
revoke all on function private.admin_user_modules(uuid) from public,anon,authenticated;
grant execute on function private.admin_user_modules(uuid) to authenticated;

create or replace function private.admin_get_content_editor(p_resource_type text,p_resource_id text)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v jsonb; r public.content_revisions%rowtype;
begin
  perform private.admin_require_access();
  if not private.has_permission('content_edit') then raise exception 'not authorized' using errcode='42501'; end if;
  select * into r from public.content_revisions where resource_type=p_resource_type and resource_id=p_resource_id and status in ('draft','review') order by version desc limit 1;
  if found then return jsonb_build_object('revision_id',r.id,'version',r.version,'status',r.status,'payload',r.payload,'change_note',r.change_note,'source_reviewed',r.source_reviewed,'source_review_note',r.source_review_note); end if;
  if p_resource_type='module' then
    select jsonb_build_object('id',m.id,'course_id',m.course_id,'sort_order',m.sort_order,'title',m.title,'goal',m.goal) into v from public.modules m where m.id=p_resource_id;
  elsif p_resource_type='lesson' then
    select jsonb_build_object('id',l.id,'module_id',l.module_id,'sort_order',l.sort_order,'title',l.title,'explanation',lc.explanation,'example',lc.example,'work_use',lc.work_use,'source_ids',to_jsonb(lc.source_ids),'exercises',coalesce((select jsonb_agg(jsonb_build_object('id',ec.exercise_id,'sort_order',ec.sort_order,'prompt',ec.prompt,'choices',ec.choices,'correct_index',ec.correct_index,'explanation',ec.explanation) order by ec.sort_order) from private.exercise_content ec where ec.lesson_id=l.id),'[]'::jsonb))
    into v from public.lessons l join private.lesson_content lc on lc.lesson_id=l.id where l.id=p_resource_id;
  else raise exception 'invalid content type' using errcode='22023'; end if;
  if v is null then raise exception 'content unavailable' using errcode='P0002'; end if;
  return jsonb_build_object('revision_id',null,'version',null,'status','published','payload',v,'change_note','','source_reviewed',false,'source_review_note',null);
end;
$$;
revoke all on function private.admin_get_content_editor(text,text) from public,anon,authenticated;
grant execute on function private.admin_get_content_editor(text,text) to authenticated;

create or replace function private.admin_save_content_draft(p_resource_type text,p_resource_id text,p_payload jsonb,p_change_note text default '',p_source_reviewed boolean default false,p_source_review_note text default null)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_actor uuid:=auth.uid(); v_id text:=p_resource_id; v_version integer; v_revision uuid; v_latest public.content_revisions%rowtype; v_exercise jsonb; v_count integer;
begin
  perform private.admin_require_access();
  if not private.has_permission('content_edit') then raise exception 'not authorized' using errcode='42501'; end if;
  if p_resource_type not in ('module','lesson') or jsonb_typeof(p_payload)<>'object' then raise exception 'invalid content' using errcode='22023'; end if;
  if p_change_note is not null and char_length(p_change_note)>500 then raise exception 'invalid change note' using errcode='22023'; end if;
  if v_id is null then v_id:=case when p_resource_type='module' then 'module-' else 'lesson-' end||replace(gen_random_uuid()::text,'-',''); end if;
  if v_id !~ '^[A-Za-z0-9_-]{1,100}$' then raise exception 'invalid content id' using errcode='22023'; end if;
  if length(btrim(coalesce(p_payload->>'title','')))<2 or length(btrim(coalesce(p_payload->>'title','')))>160 then raise exception 'invalid title' using errcode='22023'; end if;
  if p_resource_type='module' then
    if not exists(select 1 from public.courses where id=p_payload->>'course_id') or length(btrim(coalesce(p_payload->>'goal','')))<5 or coalesce((p_payload->>'sort_order')::integer,0)<0 then raise exception 'invalid module data' using errcode='22023'; end if;
    if not exists(select 1 from public.modules where id=v_id) then
      insert into public.modules(id,course_id,sort_order,title,goal,published) values(v_id,p_payload->>'course_id',(p_payload->>'sort_order')::smallint,p_payload->>'title',p_payload->>'goal',false);
    elsif exists(select 1 from public.modules where id=v_id and not published and archived_at is null and current_revision_id is null) then
      update public.modules set course_id=p_payload->>'course_id',sort_order=(p_payload->>'sort_order')::smallint,title=p_payload->>'title',goal=p_payload->>'goal' where id=v_id;
    end if;
  else
    if not exists(select 1 from public.modules where id=p_payload->>'module_id' and archived_at is null) or coalesce((p_payload->>'sort_order')::integer,-1)<0 or not (p_payload ? 'exercises') or jsonb_typeof(p_payload->'exercises')<>'array' or jsonb_array_length(p_payload->'exercises')=0 then raise exception 'invalid lesson data' using errcode='22023'; end if;
    v_count:=jsonb_array_length(p_payload->'exercises');
    for v_exercise in select value from jsonb_array_elements(p_payload->'exercises') loop
      if coalesce(v_exercise->>'id','') !~ '^[A-Za-z0-9_-]{1,100}$' or length(btrim(coalesce(v_exercise->>'prompt','')))<4 or jsonb_typeof(v_exercise->'choices')<>'array' or jsonb_array_length(v_exercise->'choices')<2 or coalesce((v_exercise->>'correct_index')::integer,-1)<0 or (v_exercise->>'correct_index')::integer>=jsonb_array_length(v_exercise->'choices') then raise exception 'invalid exercise data' using errcode='22023'; end if;
      if exists(select 1 from public.exercises e where e.id=v_exercise->>'id' and e.lesson_id<>v_id) then raise exception 'exercise ids cannot move between lessons' using errcode='22023'; end if;
    end loop;
    if not exists(select 1 from public.lessons where id=v_id) then
      insert into public.lessons(id,module_id,sort_order,title,published) values(v_id,p_payload->>'module_id',(p_payload->>'sort_order')::smallint,p_payload->>'title',false);
    elsif exists(select 1 from public.lessons where id=v_id and not published and archived_at is null and current_revision_id is null) then
      update public.lessons set module_id=p_payload->>'module_id',sort_order=(p_payload->>'sort_order')::smallint,title=p_payload->>'title' where id=v_id;
    end if;
  end if;
  select * into v_latest from public.content_revisions where resource_type=p_resource_type and resource_id=v_id order by version desc limit 1;
  if found and v_latest.status='draft' then
    update public.content_revisions set payload=p_payload,change_note=coalesce(p_change_note,''),source_reviewed=coalesce(p_source_reviewed,false),source_review_note=p_source_review_note where id=v_latest.id returning id,version into v_revision,v_version;
  else
    select coalesce(max(version),0)+1 into v_version from public.content_revisions where resource_type=p_resource_type and resource_id=v_id;
    insert into public.content_revisions(resource_type,resource_id,version,status,payload,change_note,source_reviewed,source_review_note,created_by)
      values(p_resource_type,v_id,v_version,'draft',p_payload,coalesce(p_change_note,''),coalesce(p_source_reviewed,false),p_source_review_note,v_actor) returning id into v_revision;
  end if;
  insert into public.admin_audit_logs(actor_user_id,action,target_email,resource_type,resource_id,metadata)
    values(v_actor,'content.edited',(select email from auth.users where id=v_actor),p_resource_type,v_id,jsonb_build_object('version',v_version,'status','draft'));
  return jsonb_build_object('id',v_revision,'resource_id',v_id,'version',v_version,'status','draft');
end;
$$;
revoke all on function private.admin_save_content_draft(text,text,jsonb,text,boolean,text) from public,anon,authenticated;
grant execute on function private.admin_save_content_draft(text,text,jsonb,text,boolean,text) to authenticated;

create or replace function private.admin_submit_content_review(p_revision_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare r public.content_revisions%rowtype; v_actor uuid:=auth.uid();
begin
  perform private.admin_require_access();
  if not private.has_permission('content_edit') then raise exception 'not authorized' using errcode='42501'; end if;
  select * into r from public.content_revisions where id=p_revision_id for update;
  if not found or r.status<>'draft' then raise exception 'draft unavailable' using errcode='P0002'; end if;
  if r.resource_type='lesson' and exists(select 1 from jsonb_array_elements_text(coalesce(r.payload->'source_ids','[]'::jsonb)) s(id) join public.knowledge_sources k on k.id=s.id where k.url ilike 'https://everestcontabilidade.com/%') and (not r.source_reviewed or length(btrim(coalesce(r.source_review_note,'')))<10) then raise exception 'institutional source review required' using errcode='22023'; end if;
  update public.content_revisions set status='review',reviewed_by=v_actor,reviewed_at=now() where id=p_revision_id;
  insert into public.admin_audit_logs(actor_user_id,action,resource_type,resource_id,metadata) values(v_actor,'content.reviewed',r.resource_type,r.resource_id,jsonb_build_object('version',r.version));
end;
$$;
revoke all on function private.admin_submit_content_review(uuid) from public,anon,authenticated;
grant execute on function private.admin_submit_content_review(uuid) to authenticated;

create or replace function private.admin_publish_content(p_revision_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare r public.content_revisions%rowtype; x jsonb; v_actor uuid:=auth.uid(); v_sources text[];
begin
  perform private.admin_require_access();
  if not private.has_permission('content_publish') then raise exception 'not authorized' using errcode='42501'; end if;
  select * into r from public.content_revisions where id=p_revision_id for update;
  if not found or r.status<>'review' then raise exception 'reviewed content unavailable' using errcode='P0002'; end if;
  if r.resource_type='module' then
    update public.modules set course_id=r.payload->>'course_id',sort_order=(r.payload->>'sort_order')::smallint,title=r.payload->>'title',goal=r.payload->>'goal',published=true,archived_at=null,current_revision_id=r.id where id=r.resource_id;
  else
    if not exists(select 1 from public.modules where id=r.payload->>'module_id' and published and archived_at is null) then raise exception 'publish parent module first' using errcode='22023'; end if;
    if exists(select 1 from public.exercises e where e.lesson_id=r.resource_id and not exists(select 1 from jsonb_array_elements(r.payload->'exercises') j where j.value->>'id'=e.id)) then raise exception 'existing exercises cannot be removed; archive the lesson to preserve history' using errcode='22023'; end if;
    v_sources:=array(select jsonb_array_elements_text(coalesce(r.payload->'source_ids','[]'::jsonb)));
    if exists(select 1 from unnest(v_sources) s(id) left join public.knowledge_sources k on k.id=s.id where k.id is null) then raise exception 'unknown knowledge source' using errcode='22023'; end if;
    update public.lessons set module_id=r.payload->>'module_id',sort_order=(r.payload->>'sort_order')::smallint,title=r.payload->>'title',published=true,archived_at=null,current_revision_id=r.id where id=r.resource_id;
    insert into private.lesson_content(lesson_id,explanation,example,work_use,source_ids)
      values(r.resource_id,coalesce(r.payload->>'explanation',''),coalesce(r.payload->>'example',''),coalesce(r.payload->>'work_use',''),v_sources)
      on conflict(lesson_id) do update set explanation=excluded.explanation,example=excluded.example,work_use=excluded.work_use,source_ids=excluded.source_ids;
    for x in select value from jsonb_array_elements(r.payload->'exercises') loop
      insert into public.exercises(id,lesson_id,sort_order,prompt,choices,explanation)
        values(x->>'id',r.resource_id,(x->>'sort_order')::smallint,x->>'prompt',x->'choices',coalesce(x->>'explanation',''))
        on conflict(id) do update set sort_order=excluded.sort_order,prompt=excluded.prompt,choices=excluded.choices,explanation=excluded.explanation;
      insert into private.exercise_content(exercise_id,prompt,choices,correct_index,explanation,lesson_id,sort_order)
        values(x->>'id',x->>'prompt',x->'choices',(x->>'correct_index')::smallint,coalesce(x->>'explanation',''),r.resource_id,(x->>'sort_order')::smallint)
        on conflict(exercise_id) do update set prompt=excluded.prompt,choices=excluded.choices,correct_index=excluded.correct_index,explanation=excluded.explanation,lesson_id=excluded.lesson_id,sort_order=excluded.sort_order;
    end loop;
  end if;
  update public.content_revisions set status='archived' where resource_type=r.resource_type and resource_id=r.resource_id and status='published';
  update public.content_revisions set status='published',published_by=v_actor,published_at=now() where id=r.id;
  insert into public.admin_audit_logs(actor_user_id,action,target_email,resource_type,resource_id,metadata)
    values(v_actor,'content.published',(select email from auth.users where id=v_actor),r.resource_type,r.resource_id,jsonb_build_object('version',r.version));
end;
$$;
revoke all on function private.admin_publish_content(uuid) from public,anon,authenticated;
grant execute on function private.admin_publish_content(uuid) to authenticated;

create or replace function private.admin_archive_content(p_resource_type text,p_resource_id text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_actor uuid:=auth.uid();
begin
  perform private.admin_require_access();
  if not private.has_permission('content_edit') then raise exception 'not authorized' using errcode='42501'; end if;
  if p_resource_type='module' then
    update public.modules set published=false,archived_at=now() where id=p_resource_id and archived_at is null;
    if not found then raise exception 'module unavailable' using errcode='P0002'; end if;
    insert into public.admin_audit_logs(actor_user_id,action,resource_type,resource_id,metadata) values(v_actor,'module.archived','module',p_resource_id,'{}'::jsonb);
  elsif p_resource_type='lesson' then
    update public.lessons set published=false,archived_at=now() where id=p_resource_id and archived_at is null;
    if not found then raise exception 'lesson unavailable' using errcode='P0002'; end if;
    insert into public.admin_audit_logs(actor_user_id,action,resource_type,resource_id,metadata) values(v_actor,'lesson.archived','lesson',p_resource_id,'{}'::jsonb);
  else raise exception 'invalid content type' using errcode='22023'; end if;
end;
$$;
revoke all on function private.admin_archive_content(text,text) from public,anon,authenticated;
grant execute on function private.admin_archive_content(text,text) to authenticated;

create or replace function private.admin_grant_access_with_note(p_email text,p_permission_type text,p_module_id text default null,p_expires_at timestamptz default null,p_note text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_id uuid;
begin
  if p_note is not null and char_length(p_note)>500 then raise exception 'invalid note' using errcode='22023'; end if;
  v_id:=private.admin_grant_access(p_email,p_permission_type,p_module_id,p_expires_at);
  update public.access_grants set admin_note=nullif(btrim(p_note),'') where id=v_id;
  return v_id;
end;
$$;
revoke all on function private.admin_grant_access_with_note(text,text,text,timestamptz,text) from public,anon,authenticated;
grant execute on function private.admin_grant_access_with_note(text,text,text,timestamptz,text) to authenticated;

create or replace function private.admin_update_access_expiration(p_grant_id uuid,p_expires_at timestamptz,p_note text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare g public.access_grants%rowtype; v_actor uuid:=auth.uid();
begin
  perform private.admin_require_access();
  select * into g from public.access_grants where id=p_grant_id for update;
  if not found or g.status in ('revoked','expired') then raise exception 'grant unavailable' using errcode='P0002'; end if;
  if g.permission_type in ('content_edit','content_publish') and not private.has_owner() then raise exception 'not authorized' using errcode='42501'; end if;
  if p_expires_at is not null and p_expires_at<=now() then raise exception 'expiration must be in the future or null' using errcode='22023'; end if;
  if p_note is not null and char_length(p_note)>500 then raise exception 'invalid note' using errcode='22023'; end if;
  update public.access_grants set expires_at=p_expires_at,admin_note=coalesce(nullif(btrim(p_note),''),admin_note) where id=p_grant_id;
  update public.user_permissions set expires_at=p_expires_at where access_grant_id=p_grant_id and revoked_at is null;
  insert into public.admin_audit_logs(actor_user_id,action,target_user_id,target_email,resource_type,resource_id,metadata) values(v_actor,'permission.updated',g.user_id,g.normalized_email,'permission',g.permission_type,jsonb_build_object('expires_at',p_expires_at));
end;
$$;
revoke all on function private.admin_update_access_expiration(uuid,timestamptz,text) from public,anon,authenticated;
grant execute on function private.admin_update_access_expiration(uuid,timestamptz,text) to authenticated;

create or replace function private.user_can_use_ai_training()
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null
    and coalesce((select (setting_value #>> '{}')::boolean from public.admin_settings where setting_key='ai.enabled'),false)
    and private.has_permission('ai_training');
$$;
revoke all on function private.user_can_use_ai_training() from public,anon,authenticated;
grant execute on function private.user_can_use_ai_training() to authenticated;

-- Public wrappers intentionally run as invoker; all privileged work is in private schema.
create function public.admin_access_context() returns jsonb language sql stable security invoker set search_path = '' as $$ select private.admin_access_context(); $$;
create function public.admin_dashboard_summary() returns jsonb language sql stable security invoker set search_path = '' as $$ select private.admin_dashboard_summary(); $$;
create function public.admin_list_users(p_search text default '',p_filter text default 'all',p_limit integer default 50,p_offset integer default 0) returns jsonb language sql stable security invoker set search_path = '' as $$ select private.admin_list_users(p_search,p_filter,p_limit,p_offset); $$;
create function public.admin_list_modules() returns jsonb language sql stable security invoker set search_path = '' as $$ select private.admin_list_modules(); $$;
create function public.admin_user_modules(p_user_id uuid) returns jsonb language sql stable security invoker set search_path = '' as $$ select private.admin_user_modules(p_user_id); $$;
create function public.admin_get_content_editor(p_resource_type text,p_resource_id text) returns jsonb language sql stable security invoker set search_path = '' as $$ select private.admin_get_content_editor(p_resource_type,p_resource_id); $$;
create function public.admin_save_content_draft(p_resource_type text,p_resource_id text,p_payload jsonb,p_change_note text default '',p_source_reviewed boolean default false,p_source_review_note text default null) returns jsonb language sql security invoker set search_path = '' as $$ select private.admin_save_content_draft(p_resource_type,p_resource_id,p_payload,p_change_note,p_source_reviewed,p_source_review_note); $$;
create function public.admin_submit_content_review(p_revision_id uuid) returns void language sql security invoker set search_path = '' as $$ select private.admin_submit_content_review(p_revision_id); $$;
create function public.admin_publish_content(p_revision_id uuid) returns void language sql security invoker set search_path = '' as $$ select private.admin_publish_content(p_revision_id); $$;
create function public.admin_archive_content(p_resource_type text,p_resource_id text) returns void language sql security invoker set search_path = '' as $$ select private.admin_archive_content(p_resource_type,p_resource_id); $$;
create function public.admin_grant_access_with_note(p_email text,p_permission_type text,p_module_id text default null,p_expires_at timestamptz default null,p_note text default null) returns uuid language sql security invoker set search_path = '' as $$ select private.admin_grant_access_with_note(p_email,p_permission_type,p_module_id,p_expires_at,p_note); $$;
create function public.admin_update_access_expiration(p_grant_id uuid,p_expires_at timestamptz,p_note text default null) returns void language sql security invoker set search_path = '' as $$ select private.admin_update_access_expiration(p_grant_id,p_expires_at,p_note); $$;
create function public.user_can_use_ai_training() returns boolean language sql stable security invoker set search_path = '' as $$ select private.user_can_use_ai_training(); $$;

do $$ declare f record; begin
  for f in select p.oid::regprocedure signature from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname in ('admin_access_context','admin_dashboard_summary','admin_list_users','admin_list_modules','admin_user_modules','admin_get_content_editor','admin_save_content_draft','admin_submit_content_review','admin_publish_content','admin_archive_content','admin_grant_access_with_note','admin_update_access_expiration','user_can_use_ai_training') loop
    execute format('revoke all on function %s from public, anon, authenticated',f.signature);
    execute format('grant execute on function %s to authenticated',f.signature);
  end loop;
end; $$;
