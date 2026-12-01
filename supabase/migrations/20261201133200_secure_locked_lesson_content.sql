-- Keep curriculum previews public while protecting complete lessons and exercises.
-- The original content is copied before it is cleared from API-readable columns.
create table if not exists private.lesson_content (
  lesson_id text primary key references public.lessons(id) on delete cascade,
  explanation text not null,
  example text not null,
  work_use text not null default '',
  source_ids text[] not null default '{}'
);

insert into private.lesson_content (lesson_id, explanation, example)
select id, explanation, example from public.lessons
on conflict (lesson_id) do update
set explanation = excluded.explanation, example = excluded.example;

update private.lesson_content as lc
set source_ids = meta.source_ids
from (values
  ('u00-l00', ARRAY['cmu-spaced']::text[]),
  ('u00-l01', ARRAY['cmu-spaced']::text[]),
  ('u00-l02', ARRAY['cmu-retrieval']::text[]),
  ('u01-l00', ARRAY['rd-presales']::text[]),
  ('u01-l01', ARRAY['rd-qualification', 'sales-pipeline']::text[]),
  ('u01-l02', ARRAY['rd-presales', 'sales-pipeline']::text[]),
  ('u02-l00', ARRAY['everest-home']::text[]),
  ('u02-l01', ARRAY['everest-solutions']::text[]),
  ('u02-l02', ARRAY['everest-health', 'everest-law', 'everest-construction', 'everest-mei']::text[]),
  ('u03-l00', ARRAY['cnpj-service', 'ibge-cnae']::text[]),
  ('u03-l01', ARRAY['cfc-pme', 'sebrae-cashflow']::text[]),
  ('u03-l02', ARRAY['simples-faq', 'simples-option', 'nfe-faq']::text[]),
  ('u04-l00', ARRAY['ibge-cnae', 'cnpj-service']::text[]),
  ('u04-l01', ARRAY['cnpj-service', 'ibge-cnae']::text[]),
  ('u04-l02', ARRAY['anpd-interest', 'lgpd-law']::text[]),
  ('u05-l00', ARRAY['rd-qualification', 'salesforce-bant']::text[]),
  ('u05-l01', ARRAY['rd-qualification']::text[]),
  ('u05-l02', ARRAY['rd-qualification', 'sales-pipeline']::text[]),
  ('u06-l00', ARRAY['rd-approach']::text[]),
  ('u06-l01', ARRAY['rd-approach', 'spin-huthwaite']::text[]),
  ('u06-l02', ARRAY['rd-approach', 'rd-objections']::text[]),
  ('u07-l00', ARRAY['spin-huthwaite']::text[]),
  ('u07-l01', ARRAY['spin-huthwaite']::text[]),
  ('u07-l02', ARRAY['salesforce-bant', 'rd-qualification']::text[]),
  ('u08-l00', ARRAY['rd-objections', 'hubspot-objections']::text[]),
  ('u08-l01', ARRAY['rd-objections', 'salesforce-bant']::text[]),
  ('u08-l02', ARRAY['rd-objections', 'hubspot-objections']::text[]),
  ('u09-l00', ARRAY['everest-health']::text[]),
  ('u09-l01', ARRAY['everest-law', 'everest-construction']::text[]),
  ('u09-l02', ARRAY['everest-mei', 'everest-solutions']::text[]),
  ('u10-l00', ARRAY['lgpd-law', 'anpd-interest']::text[]),
  ('u10-l01', ARRAY['anpd-rights', 'lgpd-law']::text[]),
  ('u10-l02', ARRAY['lgpd-law', 'anpd-interest']::text[]),
  ('u11-l00', ARRAY['sales-pipeline', 'rd-approach']::text[]),
  ('u11-l01', ARRAY['sales-pipeline']::text[]),
  ('u11-l02', ARRAY['salesforce-metrics', 'sales-pipeline']::text[]),
  ('u12-l00', ARRAY['cnpj-service', 'ibge-cnae']::text[]),
  ('u12-l01', ARRAY['spin-huthwaite', 'salesforce-bant']::text[]),
  ('u12-l02', ARRAY['rd-objections', 'hubspot-objections', 'sales-pipeline']::text[])
) as meta(lesson_id, source_ids)
where lc.lesson_id = meta.lesson_id;

create table if not exists private.exercise_content (
  exercise_id text primary key references public.exercises(id) on delete cascade,
  prompt text not null,
  choices jsonb not null,
  explanation text not null,
  correct_index smallint not null check (correct_index >= 0)
);

insert into private.exercise_content (exercise_id, prompt, choices, explanation, correct_index)
select e.id, e.prompt, e.choices, e.explanation, k.correct_index
from public.exercises e
join private.exercise_answer_keys k on k.exercise_id = e.id
on conflict (exercise_id) do update
set prompt = excluded.prompt, choices = excluded.choices,
    explanation = excluded.explanation, correct_index = excluded.correct_index;

alter table private.lesson_content enable row level security;
alter table private.exercise_content enable row level security;
revoke all on private.lesson_content, private.exercise_content from public, anon, authenticated;

-- Module and lesson headings remain queryable for previews. Full lesson fields
-- are removed from public rows; exercises have no direct Data API read access.
revoke all on table public.lessons from public, anon, authenticated;
grant select (id, module_id, sort_order, title) on public.lessons to anon, authenticated;
revoke all on table public.exercises from public, anon, authenticated;
drop policy if exists "exercise read" on public.exercises;
update public.lessons set explanation = '', example = '';

create or replace function public.get_lesson_content(p_lesson_id text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_course_id text;
  v_module_id text;
  v_module_order smallint;
  v_lesson_order smallint;
  v_lesson_title text;
  v_result jsonb;
begin
  if v_user is null then
    raise exception 'authentication required' using errcode = '42501';
  end if;

  select m.course_id, m.id, m.sort_order, l.sort_order, l.title
    into v_course_id, v_module_id, v_module_order, v_lesson_order, v_lesson_title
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
      ) order by e.sort_order)
      from public.exercises e
      join private.exercise_content ec on ec.exercise_id = e.id
      where e.lesson_id = l.id
    ), '[]'::jsonb)
  ) into v_result
  from public.lessons l
  join public.modules m on m.id = l.module_id
  join private.lesson_content lc on lc.lesson_id = l.id
  where l.id = p_lesson_id;

  return v_result;
end;
$$;

revoke all on function public.get_lesson_content(text) from public, anon, authenticated;
grant execute on function public.get_lesson_content(text) to authenticated;

create or replace function private.validate_exercise_attempt()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_correct smallint;
  v_choice_count integer;
  v_course_id text;
  v_module_id text;
  v_module_order smallint;
  v_lesson_order smallint;
begin
  if new.user_id is distinct from auth.uid() then
    raise exception 'user mismatch' using errcode = '42501';
  end if;

  select k.correct_index, jsonb_array_length(k.choices),
         m.course_id, m.id, m.sort_order, l.sort_order
    into v_correct, v_choice_count, v_course_id, v_module_id, v_module_order, v_lesson_order
  from private.exercise_content k
  join public.exercises e on e.id = k.exercise_id
  join public.lessons l on l.id = e.lesson_id
  join public.modules m on m.id = l.module_id
  join public.courses c on c.id = m.course_id
  where k.exercise_id = new.exercise_id and c.published;

  if v_correct is null or new.selected_index < 0 or new.selected_index >= v_choice_count then
    raise exception 'invalid answer' using errcode = '22023';
  end if;

  if exists (
    select 1
    from public.modules prior_module
    join public.lessons prior_lesson on prior_lesson.module_id = prior_module.id
    where prior_module.course_id = v_course_id
      and prior_module.sort_order < v_module_order
      and not exists (
        select 1 from public.user_lesson_progress p
        where p.user_id = new.user_id and p.lesson_id = prior_lesson.id
      )
  ) then
    raise exception 'lesson prerequisite incomplete' using errcode = '42501';
  end if;

  select l.module_id, l.sort_order into v_module_id, v_lesson_order
  from public.exercises e join public.lessons l on l.id = e.lesson_id
  where e.id = new.exercise_id;

  if exists (
    select 1 from public.lessons current_lesson
    join public.lessons prior_lesson on prior_lesson.module_id = current_lesson.module_id
    where current_lesson.module_id = v_module_id
      and current_lesson.sort_order = v_lesson_order
      and prior_lesson.sort_order < current_lesson.sort_order
      and not exists (
        select 1 from public.user_lesson_progress p
        where p.user_id = new.user_id and p.lesson_id = prior_lesson.id
      )
  ) then
    raise exception 'lesson prerequisite incomplete' using errcode = '42501';
  end if;

  new.is_correct := (new.selected_index = v_correct);
  new.attempted_at := now();
  return new;
end;
$$;

revoke all on function private.validate_exercise_attempt() from public, anon, authenticated;

