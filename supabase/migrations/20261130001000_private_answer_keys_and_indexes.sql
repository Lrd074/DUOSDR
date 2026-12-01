-- Move answer keys out of the API-exposed public schema.
create table if not exists private.exercise_answer_keys (
  exercise_id text primary key references public.exercises(id) on delete cascade,
  correct_index smallint not null check (correct_index >= 0)
);
revoke all on private.exercise_answer_keys from public, anon, authenticated;
insert into private.exercise_answer_keys(exercise_id,correct_index)
select id,correct_index from public.exercises
on conflict(exercise_id) do update set correct_index=excluded.correct_index;
alter table public.exercises drop column correct_index;

create or replace function private.validate_exercise_attempt()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_correct smallint; v_choice_count integer;
begin
  if new.user_id is distinct from auth.uid() then raise exception 'user mismatch'; end if;
  select k.correct_index, jsonb_array_length(e.choices) into v_correct, v_choice_count
    from private.exercise_answer_keys k join public.exercises e on e.id=k.exercise_id where k.exercise_id = new.exercise_id;
  if v_correct is null or new.selected_index >= v_choice_count then raise exception 'invalid answer'; end if;
  new.is_correct := (new.selected_index = v_correct);
  new.attempted_at := now();
  return new;
end;
$$;
revoke all on function private.validate_exercise_attempt() from public, anon, authenticated;

create index if not exists company_services_source_idx on public.company_services(source_id);
create index if not exists exercise_attempts_exercise_idx on public.exercise_attempts(exercise_id);
create index if not exists lesson_sources_source_idx on public.lesson_sources(source_id);
create index if not exists review_items_exercise_idx on public.review_items(exercise_id);
create index if not exists simulation_evaluations_user_idx on public.simulation_evaluations(user_id);
create index if not exists simulation_sessions_scenario_idx on public.simulation_sessions(scenario_id);
create index if not exists user_achievements_achievement_idx on public.user_achievements(achievement_id);
create index if not exists user_progress_lesson_idx on public.user_lesson_progress(lesson_id);
create index if not exists xp_events_lesson_idx on public.xp_events(lesson_id);
