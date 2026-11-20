-- STRAT-03 Faz 3.3: a singer's own range test result, shared with the choir.
--
-- Sharing is the singer's choice and unsharing deletes the row. The match
-- score is the app's RANGE-04 score, unchanged; the range is descriptive.
-- The conductor reads every row; a singer reads their own, and the others'
-- only once their own is shared (reciprocity, K5 pending). One replacement
-- per 20 hours keeps the board from inviting repeated strain. Nothing here
-- is a voice type or a teacher's assessment. The rules mirror
-- lib/choir/domain/choir_access.dart (canShareRange, canSeeRange).

create table range_results (
  choir_id uuid not null references choirs (id) on delete cascade,
  member_id uuid not null references auth.users (id) on delete cascade,
  low_midi smallint not null check (low_midi between 24 and 96),
  high_midi smallint not null check (high_midi between 24 and 96),
  match_score smallint not null check (match_score between 0 and 100),
  model_version text not null check (length(model_version) between 1 and 20),
  measured_at timestamptz not null,
  shared_at timestamptz not null default now(),
  primary key (choir_id, member_id),
  check (high_midi > low_midi)
);
alter table range_results enable row level security;

-- Reads the table without RLS, so the read policy can ask about my own row
-- without recursing into itself.
create function _shared_range(c uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from range_results
                  where choir_id = c and member_id = auth.uid());
$$;

create policy range_results_read on range_results for select using (
  is_conductor(choir_id)
  or member_id = auth.uid()
  or (is_member(choir_id) and _shared_range(choir_id))
);

create function share_range(c uuid, low int, high int, score int, model text,
                            measured timestamptz) returns void
language plpgsql security definer set search_path = public as $$
declare
  me members;
begin
  me := my_member(c);
  if me.user_id is null or me.role <> 'singer' then
    raise exception 'only a singer shares a range';
  end if;
  if measured > now() + interval '5 minutes' then
    raise exception 'measured in the future';
  end if;
  if exists (select 1 from range_results
              where choir_id = c and member_id = auth.uid()
                and shared_at > now() - interval '20 hours') then
    raise exception 'once a day';
  end if;
  insert into range_results (choir_id, member_id, low_midi, high_midi,
                             match_score, model_version, measured_at)
    values (c, auth.uid(), low, high, score, model, measured)
  on conflict (choir_id, member_id) do update
    set low_midi = excluded.low_midi, high_midi = excluded.high_midi,
        match_score = excluded.match_score,
        model_version = excluded.model_version,
        measured_at = excluded.measured_at, shared_at = now();
end $$;

create function unshare_range(c uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from range_results where choir_id = c and member_id = auth.uid();
end $$;

-- Someone who leaves or is removed takes their result along.
create function _range_member_cleanup() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  delete from range_results
   where choir_id = old.choir_id and member_id = old.user_id;
  return old;
end $$;
create trigger members_range_cleanup after delete on members
  for each row execute function _range_member_cleanup();

revoke execute on function share_range, unshare_range, _shared_range,
  _range_member_cleanup from public, anon, authenticated;
grant execute on function share_range, unshare_range, _shared_range
  to authenticated;
