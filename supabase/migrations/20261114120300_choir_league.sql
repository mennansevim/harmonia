-- STRAT-03 Faz 5a: the choir's weekly league.
--
-- The conductor switches it on and sets a shared goal of practice days. A
-- singer with a part may report their own week: how many days they
-- practised and, optionally, first-try listening accuracy, both computed on
-- their device. Like range results, the conductor reads every report and a
-- singer the others' only once they reported (reciprocity). Leaving takes
-- every report back. Counts practice, never voice quality. The rules mirror
-- lib/choir/domain/choir_access.dart (canSetLeague, canReportWeek,
-- canSeeWeek).

create table choir_league (
  choir_id uuid primary key references choirs (id) on delete cascade,
  enabled boolean not null default false,
  goal_days int not null default 50 check (goal_days between 1 and 10000),
  updated_at timestamptz not null default now()
);
alter table choir_league enable row level security;
create policy choir_league_read on choir_league for select
  using (is_member(choir_id));

create table practice_weeks (
  choir_id uuid not null references choirs (id) on delete cascade,
  member_id uuid not null references auth.users (id) on delete cascade,
  week_start date not null check (extract(isodow from week_start) = 1),
  days smallint not null check (days between 0 and 7),
  accuracy smallint check (accuracy between 0 and 100),
  updated_at timestamptz not null default now(),
  primary key (choir_id, member_id, week_start)
);
alter table practice_weeks enable row level security;

create function _in_league(c uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from practice_weeks
                  where choir_id = c and member_id = auth.uid());
$$;

create policy practice_weeks_read on practice_weeks for select using (
  is_conductor(choir_id)
  or member_id = auth.uid()
  or (is_member(choir_id) and _in_league(choir_id))
);

create function set_league(c uuid, on_ boolean, goal int) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not is_conductor(c) then raise exception 'only the conductor edits'; end if;
  insert into choir_league (choir_id, enabled, goal_days)
    values (c, on_, goal)
  on conflict (choir_id) do update
    set enabled = excluded.enabled, goal_days = excluded.goal_days,
        updated_at = now();
end $$;

-- This week or last week only: a report cannot rewrite history.
create function report_week(c uuid, week date, n int, acc int) returns void
language plpgsql security definer set search_path = public as $$
declare
  me members;
begin
  me := my_member(c);
  if me.user_id is null or me.role <> 'singer' or me.part is null then
    raise exception 'only a singer with a part reports';
  end if;
  if not exists (select 1 from choir_league where choir_id = c and enabled) then
    raise exception 'league is off';
  end if;
  if week > current_date or week < current_date - 13 then
    raise exception 'not this week';
  end if;
  insert into practice_weeks (choir_id, member_id, week_start, days, accuracy)
    values (c, auth.uid(), week, n, acc)
  on conflict (choir_id, member_id, week_start) do update
    set days = excluded.days, accuracy = excluded.accuracy, updated_at = now();
end $$;

create function leave_league(c uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from practice_weeks where choir_id = c and member_id = auth.uid();
end $$;

create function _league_member_cleanup() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  delete from practice_weeks
   where choir_id = old.choir_id and member_id = old.user_id;
  return old;
end $$;
create trigger members_league_cleanup after delete on members
  for each row execute function _league_member_cleanup();

revoke execute on function set_league, report_week, leave_league, _in_league,
  _league_member_cleanup from public, anon, authenticated;
grant execute on function set_league, report_week, leave_league, _in_league
  to authenticated;
