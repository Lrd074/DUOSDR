-- Keep the public lesson RPC at invoker privileges and apply unlock rules
-- directly to the private content rows as defense in depth.
alter table private.exercise_content add column if not exists lesson_id text;
alter table private.exercise_content add column if not exists sort_order smallint;
update private.exercise_content ec
set lesson_id = e.lesson_id, sort_order = e.sort_order
from public.exercises e
where e.id = ec.exercise_id and (ec.lesson_id is null or ec.sort_order is null);
alter table private.exercise_content alter column lesson_id set not null;
alter table private.exercise_content alter column sort_order set not null;
do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'exercise_content_lesson_id_fkey'
      and conrelid = 'private.exercise_content'::regclass
  ) then
    alter table private.exercise_content
      add constraint exercise_content_lesson_id_fkey
      foreign key (lesson_id) references public.lessons(id) on delete cascade;
  end if;
end;
$$;

grant usage on schema private to authenticated;
grant select on private.lesson_content, private.exercise_content to authenticated;

drop policy if exists "lesson content read unlocked" on private.lesson_content;
create policy "lesson content read unlocked" on private.lesson_content
for select to authenticated
using (
  exists (
    select 1
    from public.lessons current_lesson
    join public.modules current_module on current_module.id = current_lesson.module_id
    join public.courses c on c.id = current_module.course_id
    where current_lesson.id = lesson_content.lesson_id
      and c.published
      and not exists (
        select 1
        from public.modules prior_module
        join public.lessons prior_lesson on prior_lesson.module_id = prior_module.id
        where prior_module.course_id = current_module.course_id
          and prior_module.sort_order < current_module.sort_order
          and not exists (
            select 1 from public.user_lesson_progress p
            where p.user_id = auth.uid() and p.lesson_id = prior_lesson.id
          )
      )
      and not exists (
        select 1 from public.lessons prior_lesson
        where prior_lesson.module_id = current_module.id
          and prior_lesson.sort_order < current_lesson.sort_order
          and not exists (
            select 1 from public.user_lesson_progress p
            where p.user_id = auth.uid() and p.lesson_id = prior_lesson.id
          )
      )
  )
);

drop policy if exists "exercise content read unlocked" on private.exercise_content;
create policy "exercise content read unlocked" on private.exercise_content
for select to authenticated
using (
  exists (
    select 1
    from public.lessons current_lesson
    join public.modules current_module on current_module.id = current_lesson.module_id
    join public.courses c on c.id = current_module.course_id
    where current_lesson.id = exercise_content.lesson_id
      and c.published
      and not exists (
        select 1
        from public.modules prior_module
        join public.lessons prior_lesson on prior_lesson.module_id = prior_module.id
        where prior_module.course_id = current_module.course_id
          and prior_module.sort_order < current_module.sort_order
          and not exists (
            select 1 from public.user_lesson_progress p
            where p.user_id = auth.uid() and p.lesson_id = prior_lesson.id
          )
      )
      and not exists (
        select 1 from public.lessons prior_lesson
        where prior_lesson.module_id = current_module.id
          and prior_lesson.sort_order < current_lesson.sort_order
          and not exists (
            select 1 from public.user_lesson_progress p
            where p.user_id = auth.uid() and p.lesson_id = prior_lesson.id
          )
      )
  )
);

drop policy if exists "exercise content denied" on public.exercises;
create policy "exercise content denied" on public.exercises
for select to anon, authenticated using (false);

create or replace function public.get_lesson_content(p_lesson_id text)
returns jsonb
language plpgsql
stable
security invoker
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_course_id text;
  v_module_id text;
  v_module_order smallint;
  v_lesson_order smallint;
  v_result jsonb;
begin
  if v_user is null then
    raise exception 'authentication required' using errcode = '42501';
  end if;

  select m.course_id, m.id, m.sort_order, l.sort_order
    into v_course_id, v_module_id, v_module_order, v_lesson_order
  from public.lessons l
  join public.modules m on m.id = l.module_id
  join public.courses c on c.id = m.course_id
  where l.id = p_lesson_id and c.published;

  if not found then
    raise exception 'lesson unavailable' using errcode = 'P0002';
  end if;

  if exists (
    select 1
    from public.modules prior_module
    join public.lessons prior_lesson on prior_lesson.module_id = prior_module.id
    where prior_module.course_id = v_course_id
      and prior_module.sort_order < v_module_order
      and not exists (
        select 1 from public.user_lesson_progress p
        where p.user_id = v_user and p.lesson_id = prior_lesson.id
      )
  ) or exists (
    select 1 from public.lessons prior_lesson
    where prior_lesson.module_id = v_module_id
      and prior_lesson.sort_order < v_lesson_order
      and not exists (
        select 1 from public.user_lesson_progress p
        where p.user_id = v_user and p.lesson_id = prior_lesson.id
      )
  ) then
    raise exception 'lesson prerequisite incomplete' using errcode = '42501';
  end if;

  select jsonb_build_object(
    'id', l.id,
    'title', l.title,
    'explain', lc.explanation,
    'example', lc.example,
    'workUse', coalesce(nullif(lc.work_use, ''), m.goal),
    'sourceIds', to_jsonb(lc.source_ids),
    'questions', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', ec.exercise_id,
        'prompt', ec.prompt,
        'choices', ec.choices,
        'answer', ec.correct_index,
        'why', ec.explanation
      ) order by ec.sort_order)
      from private.exercise_content ec
      where ec.lesson_id = l.id
    ), '[]'::jsonb)
  ) into v_result
  from public.lessons l
  join public.modules m on m.id = l.module_id
  join private.lesson_content lc on lc.lesson_id = l.id
  where l.id = p_lesson_id;

  if v_result is null then
    raise exception 'lesson prerequisite incomplete' using errcode = '42501';
  end if;
  return v_result;
end;
$$;

revoke all on function public.get_lesson_content(text) from public, anon, authenticated;
grant execute on function public.get_lesson_content(text) to authenticated;

