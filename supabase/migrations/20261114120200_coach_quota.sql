-- STRAT-03 Faz 4: the AI coach's per-user daily quota. Only the coach Edge
-- Function (service role) takes from it; nobody reads or writes it through
-- the API. Holds a count per user and day, nothing about the content.

create table coach_usage (
  user_id uuid not null references auth.users (id) on delete cascade,
  day date not null,
  calls int not null default 0 check (calls >= 0),
  primary key (user_id, day)
);
alter table coach_usage enable row level security;

-- One call from today's (UTC) quota; false when it is used up.
create function _coach_take(u uuid, lim int) returns boolean
language plpgsql security definer set search_path = public as $$
declare
  used int;
begin
  insert into coach_usage (user_id, day, calls) values (u, current_date, 1)
  on conflict (user_id, day) do update set calls = coach_usage.calls + 1
    where coach_usage.calls < lim
  returning calls into used;
  return used is not null;
end $$;

revoke execute on function _coach_take from public, anon, authenticated;
grant execute on function _coach_take to service_role;
