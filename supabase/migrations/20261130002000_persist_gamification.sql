-- Persist achievements and expose only explicitly opted-in, nickname-only leaderboard rows.
create or replace function private.award_lesson_xp()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_module text; v_previous text; v_total integer; v_answered integer; v_done integer; v_days integer;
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
    select 1 from public.lessons prior join public.lessons current on current.module_id=prior.module_id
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
  select count(*) into v_done from public.user_lesson_progress where user_id=new.user_id;
  if v_done >= 1 then insert into public.user_achievements(user_id,achievement_id) values(new.user_id,'first') on conflict do nothing; end if;
  if v_done >= 6 then insert into public.user_achievements(user_id,achievement_id) values(new.user_id,'steady') on conflict do nothing; end if;
  if v_done >= 39 then insert into public.user_achievements(user_id,achievement_id) values(new.user_id,'ready') on conflict do nothing; end if;
  select count(*) into v_days from public.daily_activity where user_id=new.user_id
    and activity_date >= (now() at time zone 'America/Sao_Paulo')::date - 6
    and activity_date <= (now() at time zone 'America/Sao_Paulo')::date;
  if v_days >= 7 then insert into public.user_achievements(user_id,achievement_id) values(new.user_id,'week') on conflict do nothing; end if;
  return new;
end;
$$;

create or replace function private.award_simulation_achievement()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.user_id is distinct from auth.uid() then raise exception 'user mismatch'; end if;
  insert into public.user_achievements(user_id,achievement_id) values(new.user_id,'sim') on conflict do nothing;
  return new;
end;
$$;
revoke all on function private.award_simulation_achievement() from public, anon, authenticated;
create trigger award_simulation_achievement_on_session after insert on public.simulation_sessions
for each row execute function private.award_simulation_achievement();

create or replace function private.leaderboard_snapshot()
returns table(rank bigint,nickname text,xp bigint)
language sql security definer set search_path = '' as $$
  select row_number() over(order by coalesce(sum(e.amount),0) desc, s.nickname asc), s.nickname, coalesce(sum(e.amount),0)::bigint
  from public.leaderboard_settings s left join public.xp_events e on e.user_id=s.user_id
  where s.opted_in and nullif(btrim(s.nickname),'') is not null
  group by s.user_id,s.nickname
  order by 1 limit 100
$$;
revoke all on function private.leaderboard_snapshot() from public, anon;
grant execute on function private.leaderboard_snapshot() to authenticated;
grant usage on schema private to authenticated;
create or replace function public.leaderboard_public()
returns table(rank bigint,nickname text,xp bigint)
language sql security invoker set search_path = public, pg_temp as $$
  select * from private.leaderboard_snapshot()
$$;
revoke all on function public.leaderboard_public() from public, anon;
grant execute on function public.leaderboard_public() to authenticated;
