-- KORO-REF-01 F2: the choir's works, a change counter per choir, and
-- assignments that sent takes rest on.
--
-- A work is a choir_item of kind 'work' (the app's Work JSON): the conductor
-- writes it with put_item/delete_item, every member reads it. Function
-- signatures stay as they were, so older app versions keep working. The
-- rules mirror lib/choir/domain/assignment_edit.dart.

-- ---------------------------------------------------------------- counter
-- n goes up whenever something of the choir a member may read changes. The
-- app reads n first; the same n as last time means nothing to fetch. It says
-- nothing about what changed.

create table choir_versions (
  choir_id uuid primary key references choirs (id) on delete cascade,
  n bigint not null default 1
);
alter table choir_versions enable row level security;
revoke all on choir_versions from anon, authenticated;
grant select on choir_versions to authenticated;
create policy choir_versions_read on choir_versions for select
  using (is_member(choir_id));

insert into choir_versions (choir_id) select id from choirs
  on conflict do nothing;

create function _choir_created() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into choir_versions (choir_id) values (new.id) on conflict do nothing;
  return new;
end $$;
create trigger choirs_version_start after insert on choirs
  for each row execute function _choir_created();

-- Only ever an update: while a choir is being deleted its counter may be
-- gone already, and must not come back.
create function _choir_changed() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  c uuid;
begin
  if tg_table_name = 'choirs' then
    c := new.id;
  elsif tg_op = 'DELETE' then
    c := old.choir_id;
  else
    c := new.choir_id;
  end if;
  update choir_versions set n = n + 1 where choir_id = c;
  return null;
end $$;

create trigger choirs_version after update on choirs
  for each row execute function _choir_changed();
create trigger members_version after insert or update or delete on members
  for each row execute function _choir_changed();
create trigger choir_items_version after insert or update or delete on choir_items
  for each row execute function _choir_changed();
create trigger media_version after insert or update or delete on media
  for each row execute function _choir_changed();
create trigger submissions_version after insert or update or delete on submissions
  for each row execute function _choir_changed();
create trigger feedback_version after insert or update or delete on feedback
  for each row execute function _choir_changed();
create trigger event_rsvps_version after insert or update or delete on event_rsvps
  for each row execute function _choir_changed();
create trigger ready_marks_version after insert or update or delete on ready_marks
  for each row execute function _choir_changed();
create trigger range_results_version after insert or update or delete on range_results
  for each row execute function _choir_changed();
create trigger choir_league_version after insert or update or delete on choir_league
  for each row execute function _choir_changed();
create trigger practice_weeks_version after insert or update or delete on practice_weeks
  for each row execute function _choir_changed();

-- ---------------------------------------------------------------- items

-- Whether a sent take rests on something the new body would change or drop.
-- The title, the voicing label and the work a piece belongs to are not part
-- of what was sung.
-- e.value by name: a bare p in the second lateral would mean o.p.
create function _breaks_takes(c uuid, old_body jsonb, new_body jsonb)
returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1
      from submissions s
      join lateral (
        select e.value as p from jsonb_array_elements(old_body -> 'pieces') e
         where e.value ->> 'id' = s.piece_id limit 1) o on true
      left join lateral (
        select e.value as p from jsonb_array_elements(new_body -> 'pieces') e
         where e.value ->> 'id' = s.piece_id limit 1) f on true
     where s.choir_id = c and s.assignment_id = old_body ->> 'id'
       and s.status <> 'draft'
       and (f.p is null
            or o.p ->> 'mode' is distinct from f.p ->> 'mode'
            or o.p ->> 'fromMeasure' is distinct from f.p ->> 'fromMeasure'
            or o.p ->> 'toMeasure' is distinct from f.p ->> 'toMeasure'
            or coalesce(o.p ->> 'sectionNote', '')
               is distinct from coalesce(f.p ->> 'sectionNote', '')
            or o.p ->> 'withAccompaniment'
               is distinct from f.p ->> 'withAccompaniment'
            or o.p ->> 'midiReferenceId'
               is distinct from f.p ->> 'midiReferenceId'
            or (coalesce(old_body -> 'parts', '[]') ? s.part::text
                and not coalesce(new_body -> 'parts', '[]') ? s.part::text)
            or (new_body ->> 'maxRecordingSeconds')::numeric
               < (old_body ->> 'maxRecordingSeconds')::numeric))
$$;

-- put_item as before, plus: works, and sent takes keep their assignment.
create or replace function put_item(c uuid, k item_kind, item_id text, item jsonb,
                                    m uuid default null) returns void
language plpgsql security definer set search_path = public as $$
declare
  was jsonb;
begin
  if not is_conductor(c) then raise exception 'only the conductor edits'; end if;
  if item ->> 'id' is distinct from item_id
     or item ->> 'choirId' is distinct from c::text then
    raise exception 'item does not match';
  end if;
  -- Their contents are defined with the phases that bring them (F3, F4).
  if k in ('season', 'plan', 'announcement') then
    raise exception 'kind is not open yet';
  end if;
  if m is not null and not _own_ready_media(c, m::text, 'repertoire') then
    raise exception 'no such file';
  end if;
  -- An assignment may only point at this choir's repertoire.
  if k = 'assignment' and exists (
       select 1 from jsonb_array_elements(item -> 'pieces') p
        where p ->> 'midiReferenceId' is not null
          and not exists (select 1 from choir_items r
                          where r.choir_id = c and r.kind = 'reference'
                            and r.id = p ->> 'midiReferenceId')) then
    raise exception 'unknown reference';
  end if;
  if k = 'event' and (
       length(trim(coalesce(item ->> 'title', ''))) not between 1 and 80
       or coalesce(item ->> 'kind', '') not in ('rehearsal', 'concert')
       or item ->> 'startsAt' is null
       or length(coalesce(item ->> 'place', '')) > 120
       or length(coalesce(item ->> 'note', '')) > 500) then
    raise exception 'event is incomplete';
  end if;
  if k = 'work' then
    if length(trim(coalesce(item ->> 'title', ''))) not between 1 and 120
       or length(trim(coalesce(item ->> 'folder', ''))) not between 1 and 80
       or length(coalesce(item ->> 'composer', '')) > 120
       or jsonb_typeof(item -> 'midiIds') is distinct from 'array'
       or jsonb_typeof(item -> 'resourceIds') is distinct from 'array' then
      raise exception 'work is incomplete';
    end if;
    if exists (
         select 1 from jsonb_array_elements_text(item -> 'midiIds') f
          where not exists (select 1 from choir_items r
                            where r.choir_id = c and r.kind = 'reference'
                              and r.id = f)) then
      raise exception 'unknown reference';
    end if;
  end if;

  if k = 'assignment' then
    -- Held until this is done, so the work cannot go meanwhile.
    perform 1 from choir_items w
      where w.choir_id = c and w.kind = 'work'
        and w.id in (select p ->> 'workId'
                       from jsonb_array_elements(item -> 'pieces') p)
      for share;
    if exists (
         select 1 from jsonb_array_elements(item -> 'pieces') p
          where p ->> 'workId' is not null
            and not exists (select 1 from choir_items w
                            where w.choir_id = c and w.kind = 'work'
                              and w.id = p ->> 'workId')) then
      raise exception 'unknown work';
    end if;
  end if;

  -- submit_take shares this lock: no take slips in between check and write.
  select body into was from choir_items
   where choir_id = c and kind = k and id = item_id for update;
  if found then
    if k = 'work' and was ->> 'folder' is distinct from item ->> 'folder' then
      raise exception 'work folder is fixed';
    end if;
    if k = 'assignment' and _breaks_takes(c, was, item) then
      raise exception 'assignment has takes';
    end if;
  end if;

  insert into choir_items (choir_id, kind, id, body, media_id, updated_by)
    values (c, k, item_id, item, m, auth.uid())
  on conflict (choir_id, kind, id) do update
    set body = excluded.body, media_id = excluded.media_id,
        updated_by = excluded.updated_by, updated_at = now();
end $$;

-- delete_item as before, except for an assignment with takes and a work in
-- use. Here and not in a trigger: a deleted choir takes everything along.
create or replace function delete_item(c uuid, k item_kind, item_id text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not is_conductor(c) then raise exception 'only the conductor edits'; end if;
  perform 1 from choir_items
   where choir_id = c and kind = k and id = item_id for update;
  if k = 'assignment' and exists (
       select 1 from submissions s
        where s.choir_id = c and s.assignment_id = item_id
          and s.status <> 'draft') then
    raise exception 'assignment has takes';
  end if;
  if k = 'work' and exists (
       select 1 from choir_items a, jsonb_array_elements(a.body -> 'pieces') p
        where a.choir_id = c and a.kind = 'assignment'
          and p ->> 'workId' = item_id) then
    raise exception 'work is in use';
  end if;
  delete from choir_items where choir_id = c and kind = k and id = item_id;
end $$;

-- ---------------------------------------------------------------- takes

-- submit_take as before, plus: not to a closed assignment, a piece that is
-- gone, or another part's assignment.
create or replace function submit_take(
  c uuid, assignment text, piece text, file_id text, duration int,
  sung text default 'accompaniedMix'
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  me members;
  s submissions;
  work jsonb;
begin
  me := my_member(c);
  if me.user_id is null or me.role <> 'singer' or me.part is null then
    raise exception 'only a singer with a part sends takes';
  end if;
  if duration is null or duration <= 0 or not _own_ready_media(c, file_id, 'take') then
    raise exception 'take needs a recording';
  end if;
  select body into work from choir_items
   where choir_id = c and kind = 'assignment' and id = assignment for share;
  if not found then
    raise exception 'no such assignment';
  end if;
  if work ->> 'closedAt' is not null then
    raise exception 'assignment is closed';
  end if;
  -- The app never writes an assignment without pieces.
  if jsonb_array_length(coalesce(work -> 'pieces', '[]')) > 0
     and not exists (select 1 from jsonb_array_elements(work -> 'pieces') p
                     where p ->> 'id' = piece) then
    raise exception 'assignment has changed';
  end if;
  if jsonb_typeof(work -> 'parts') = 'array'
     and not work -> 'parts' ? me.part::text then
    raise exception 'assignment has changed';
  end if;
  select * into s from submissions
   where choir_id = c and assignment_id = assignment and piece_id = piece
     and member_id = auth.uid() for update;
  if not found then
    insert into submissions (choir_id, assignment_id, piece_id, member_id, part, status,
                             recording_file_id, duration_ms, submitted_at, take_kind)
      values (c, assignment, piece, auth.uid(), me.part, 'submitted', file_id, duration,
              now(), sung)
      returning * into s;
  elsif s.status in ('draft', 'revisionRequested') then
    update submissions
       set status = 'submitted', part = me.part, recording_file_id = file_id,
           duration_ms = duration, submitted_at = now(), listened_at = null,
           forwarded_at = null, take_kind = sung,
           attempt = case when s.status = 'revisionRequested' then s.attempt + 1
                          else s.attempt end
     where id = s.id returning * into s;
  else
    raise exception 'take already sent';
  end if;
  return s.id;
end $$;

revoke execute on function _choir_created, _choir_changed, _breaks_takes
  from public, anon, authenticated;
