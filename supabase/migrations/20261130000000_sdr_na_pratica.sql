-- SDR na Prática — schema inicial para ambiente de desenvolvimento.
-- Nenhum dado de cliente é utilizado nos seeds.
create extension if not exists pgcrypto;
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Pessoa estudante' check (char_length(display_name) <= 80),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('student','admin')),
  primary key (user_id, role)
);
create table public.user_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  daily_goal smallint not null default 1 check (daily_goal between 1 and 10),
  leaderboard_opt_in boolean not null default false,
  nickname text check (nickname is null or char_length(nickname) <= 32),
  updated_at timestamptz not null default now()
);
create table public.courses (
  id text primary key,
  title text not null,
  description text not null default '',
  published boolean not null default true,
  created_at timestamptz not null default now()
);
create table public.modules (
  id text primary key,
  course_id text not null references public.courses(id) on delete cascade,
  sort_order smallint not null,
  title text not null,
  goal text not null,
  unique(course_id, sort_order)
);
create table public.lessons (
  id text primary key,
  module_id text not null references public.modules(id) on delete cascade,
  sort_order smallint not null,
  title text not null,
  explanation text not null,
  example text not null,
  unique(module_id, sort_order)
);
create table public.exercises (
  id text primary key,
  lesson_id text not null references public.lessons(id) on delete cascade,
  sort_order smallint not null,
  prompt text not null,
  choices jsonb not null check (jsonb_typeof(choices) = 'array'),
  correct_index smallint not null check (correct_index >= 0),
  explanation text not null,
  unique(lesson_id, sort_order)
);
create table public.knowledge_sources (
  id text primary key,
  title text not null,
  url text not null,
  checked_on date not null,
  topics text not null
);
create table public.company_services (
  id text primary key,
  name text not null,
  purpose text not null,
  discovery_question text not null,
  do_not_promise text not null,
  source_id text not null references public.knowledge_sources(id)
);
create table public.lesson_sources (
  lesson_id text not null references public.lessons(id) on delete cascade,
  source_id text not null references public.knowledge_sources(id),
  primary key(lesson_id, source_id)
);
create table public.user_lesson_progress (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  lesson_id text not null references public.lessons(id),
  completed_at timestamptz not null default now(),
  score smallint not null check (score between 0 and 100),
  primary key(user_id, lesson_id)
);
create table public.exercise_attempts (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  exercise_id text not null references public.exercises(id),
  selected_index smallint not null check (selected_index >= 0),
  is_correct boolean not null default false,
  attempted_at timestamptz not null default now(),
  primary key(user_id, exercise_id)
);
create table public.review_items (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  exercise_id text not null references public.exercises(id),
  due_at timestamptz not null default now(),
  interval_days smallint not null default 1,
  last_result boolean,
  primary key(user_id, exercise_id)
);
create table public.daily_activity (
  user_id uuid not null references auth.users(id) on delete cascade,
  activity_date date not null,
  lessons_completed smallint not null default 0,
  xp_earned integer not null default 0,
  primary key(user_id, activity_date)
);
create table public.xp_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  lesson_id text not null references public.lessons(id),
  amount integer not null check (amount > 0),
  reason text not null,
  created_at timestamptz not null default now(),
  unique(user_id, lesson_id, reason)
);
create table public.achievements (
  id text primary key,
  title text not null,
  description text not null,
  threshold integer not null default 1
);
create table public.user_achievements (
  user_id uuid not null references auth.users(id) on delete cascade,
  achievement_id text not null references public.achievements(id),
  unlocked_at timestamptz not null default now(),
  primary key(user_id, achievement_id)
);
create table public.leaderboard_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  opted_in boolean not null default false,
  nickname text check (nickname is null or char_length(nickname) <= 32),
  updated_at timestamptz not null default now()
);
create table public.simulation_scenarios (
  id text primary key,
  title text not null,
  temperature text not null check (temperature in ('frio','morno','quente')),
  segment text not null,
  context text not null,
  enabled boolean not null default true
);
create table public.simulation_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  scenario_id text not null references public.simulation_scenarios(id),
  mode text not null check (mode in ('frio','morno','quente')),
  transcript jsonb not null default '[]'::jsonb check (jsonb_typeof(transcript) = 'array'),
  evaluation jsonb check (evaluation is null or jsonb_typeof(evaluation) = 'object'),
  score smallint check (score is null or score between 0 and 100),
  created_at timestamptz not null default now()
);
create table public.simulation_evaluations (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null unique references public.simulation_sessions(id) on delete cascade,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  score smallint not null check (score between 0 and 100),
  criteria jsonb not null default '[]'::jsonb,
  strengths jsonb not null default '[]'::jsonb,
  improvements jsonb not null default '[]'::jsonb,
  recommended_lessons jsonb not null default '[]'::jsonb,
  technical_escalations jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create index user_progress_user_idx on public.user_lesson_progress(user_id);
create index exercise_attempt_user_idx on public.exercise_attempts(user_id, attempted_at desc);
create index xp_events_user_idx on public.xp_events(user_id, created_at desc);
create index simulation_sessions_user_idx on public.simulation_sessions(user_id, created_at desc);

-- Authenticated user's profile is initialized on signup. Role is never derived from editable user metadata.
create or replace function private.create_profile_for_auth_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles(id, display_name)
  values(new.id, coalesce(nullif(new.raw_user_meta_data ->> 'display_name',''), 'Pessoa estudante'))
  on conflict(id) do nothing;
  insert into public.user_settings(user_id) values(new.id) on conflict(user_id) do nothing;
  insert into public.user_roles(user_id, role) values(new.id, 'student') on conflict do nothing;
  return new;
end;
$$;
revoke all on function private.create_profile_for_auth_user() from public, anon, authenticated;
create trigger on_auth_user_created_sdr after insert on auth.users
for each row execute function private.create_profile_for_auth_user();

-- Validate attempted answers from the canonical answer key; clients cannot set is_correct.
create or replace function private.validate_exercise_attempt()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_correct smallint; v_choice_count integer;
begin
  if new.user_id is distinct from auth.uid() then raise exception 'user mismatch'; end if;
  select correct_index, jsonb_array_length(choices) into v_correct, v_choice_count
    from public.exercises where id = new.exercise_id;
  if v_correct is null or new.selected_index >= v_choice_count then raise exception 'invalid answer'; end if;
  new.is_correct := (new.selected_index = v_correct);
  new.attempted_at := now();
  return new;
end;
$$;
revoke all on function private.validate_exercise_attempt() from public, anon, authenticated;
create trigger validate_exercise_attempt before insert or update on public.exercise_attempts
for each row execute function private.validate_exercise_attempt();

-- Award a fixed completion amount exactly once and only after all lesson exercises are attempted.
create or replace function private.award_lesson_xp()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_module text; v_previous text; v_total integer; v_answered integer;
begin
  if new.user_id is distinct from auth.uid() then raise exception 'user mismatch'; end if;
  select module_id into v_module from public.lessons where id = new.lesson_id;
  if v_module is null then raise exception 'unknown lesson'; end if;
  select id into v_previous from public.modules where course_id = (select course_id from public.modules where id=v_module) and sort_order = (select sort_order-1 from public.modules where id=v_module);
  if v_previous is not null and exists(
    select 1 from public.lessons l where l.module_id=v_previous
      and not exists(select 1 from public.user_lesson_progress p where p.user_id=new.user_id and p.lesson_id=l.id)
  ) then raise exception 'previous unit is incomplete'; end if;
  if exists(
    select 1 from public.lessons prior
    join public.lessons current on current.module_id=prior.module_id
    where current.id=new.lesson_id and prior.sort_order < current.sort_order
      and not exists(select 1 from public.user_lesson_progress p where p.user_id=new.user_id and p.lesson_id=prior.id)
  ) then raise exception 'previous lesson is incomplete'; end if;
  select count(*) into v_total from public.exercises where lesson_id=new.lesson_id;
  select count(*) into v_answered from public.exercise_attempts a join public.exercises e on e.id=a.exercise_id
    where a.user_id=new.user_id and e.lesson_id=new.lesson_id;
  if v_total=0 or v_answered<v_total then raise exception 'answer all lesson exercises first'; end if;
  insert into public.xp_events(user_id,lesson_id,amount,reason) values(new.user_id,new.lesson_id,25,'lesson_complete') on conflict do nothing;
  insert into public.daily_activity(user_id,activity_date,lessons_completed,xp_earned)
    values(new.user_id,(now() at time zone 'America/Sao_Paulo')::date,1,25)
    on conflict(user_id,activity_date) do update set lessons_completed=public.daily_activity.lessons_completed+1,xp_earned=public.daily_activity.xp_earned+25;
  return new;
end;
$$;
revoke all on function private.award_lesson_xp() from public, anon, authenticated;
create trigger award_lesson_xp_on_progress after insert on public.user_lesson_progress
for each row execute function private.award_lesson_xp();

-- RLS on every public table. Readable curriculum and sources; learner records are isolated by auth.uid().
do $$ declare t text; begin
  foreach t in array array['profiles','user_roles','user_settings','courses','modules','lessons','exercises','knowledge_sources','company_services','lesson_sources','user_lesson_progress','exercise_attempts','review_items','daily_activity','xp_events','achievements','user_achievements','leaderboard_settings','simulation_scenarios','simulation_sessions','simulation_evaluations'] loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

create policy "profile read own" on public.profiles for select to authenticated using ((select auth.uid())=id);
create policy "profile insert own" on public.profiles for insert to authenticated with check ((select auth.uid())=id);
create policy "profile update own" on public.profiles for update to authenticated using ((select auth.uid())=id) with check ((select auth.uid())=id);
revoke update on public.profiles from authenticated;
grant update(display_name) on public.profiles to authenticated;
create policy "role read own" on public.user_roles for select to authenticated using ((select auth.uid())=user_id);
create policy "settings own read" on public.user_settings for select to authenticated using ((select auth.uid())=user_id);
create policy "settings own insert" on public.user_settings for insert to authenticated with check ((select auth.uid())=user_id);
create policy "settings own update" on public.user_settings for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy "course published read" on public.courses for select to anon,authenticated using (published);
create policy "module read" on public.modules for select to anon,authenticated using (exists(select 1 from public.courses c where c.id=course_id and c.published));
create policy "lesson read" on public.lessons for select to anon,authenticated using (exists(select 1 from public.modules m join public.courses c on c.id=m.course_id where m.id=module_id and c.published));
create policy "exercise read" on public.exercises for select to anon,authenticated using (exists(select 1 from public.lessons l join public.modules m on m.id=l.module_id join public.courses c on c.id=m.course_id where l.id=lesson_id and c.published));
create policy "sources read" on public.knowledge_sources for select to anon,authenticated using(true);
create policy "services read" on public.company_services for select to anon,authenticated using(true);
create policy "lesson sources read" on public.lesson_sources for select to anon,authenticated using(true);
create policy "progress read own" on public.user_lesson_progress for select to authenticated using ((select auth.uid())=user_id);
create policy "progress insert own" on public.user_lesson_progress for insert to authenticated with check ((select auth.uid())=user_id);
create policy "attempt read own" on public.exercise_attempts for select to authenticated using ((select auth.uid())=user_id);
create policy "attempt insert own" on public.exercise_attempts for insert to authenticated with check ((select auth.uid())=user_id);
create policy "attempt update own" on public.exercise_attempts for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy "review own all" on public.review_items for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy "activity read own" on public.daily_activity for select to authenticated using ((select auth.uid())=user_id);
create policy "xp read own" on public.xp_events for select to authenticated using ((select auth.uid())=user_id);
create policy "achievement definitions read" on public.achievements for select to anon,authenticated using(true);
create policy "user achievement read own" on public.user_achievements for select to authenticated using ((select auth.uid())=user_id);
create policy "leaderboard settings own all" on public.leaderboard_settings for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy "scenarios read enabled" on public.simulation_scenarios for select to anon,authenticated using(enabled);
create policy "simulation read own" on public.simulation_sessions for select to authenticated using ((select auth.uid())=user_id);
create policy "simulation insert own" on public.simulation_sessions for insert to authenticated with check ((select auth.uid())=user_id);
create policy "evaluation read own" on public.simulation_evaluations for select to authenticated using ((select auth.uid())=user_id);
create policy "evaluation insert own" on public.simulation_evaluations for insert to authenticated with check ((select auth.uid())=user_id);

grant select on public.courses,public.modules,public.lessons,public.exercises,public.knowledge_sources,public.company_services,public.lesson_sources,public.achievements,public.simulation_scenarios to anon,authenticated;
grant select,insert,update on public.profiles,public.user_settings,public.exercise_attempts,public.review_items,public.leaderboard_settings to authenticated;
grant select,insert on public.user_lesson_progress,public.simulation_sessions,public.simulation_evaluations to authenticated;
grant select on public.user_roles,public.daily_activity,public.xp_events,public.user_achievements to authenticated;
grant usage,select on sequence public.xp_events_id_seq to authenticated;

insert into public.achievements(id,title,description,threshold) values
 ('first','Primeira lição','Conclua uma lição.',1),('week','Uma semana de estudo','Estude em sete dias consecutivos.',7),
 ('steady','Ritmo constante','Conclua seis lições.',6),('sim','Primeira simulação','Finalize uma conversa simulada.',1),
 ('ready','SDR preparada','Conclua toda a trilha inicial.',39)
on conflict(id) do nothing;
