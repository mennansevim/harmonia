-- CHOIR-C1: the choir calendar, members' answers and "ready" marks.
--
-- Events are choir_items of kind 'event' (the app's ChoirEvent JSON): the
-- conductor writes them with put_item/delete_item, every member reads them.
-- An answer is written by its member and read by that member and the
-- conductor. A ready mark is a singer's own word that they can hold a piece
-- alone; like "sent", every member sees who marked it. Nothing here is a
-- measurement. The rules mirror lib/choir/domain/choir_access.dart.

create table event_rsvps (
  choir_id uuid not null references choirs (id) on delete cascade,
  event_id text not null check (length(event_id) between 1 and 80),
  member_id uuid not null references auth.users (id) on delete cascade,
  answer text not null check (answer in ('coming', 'maybe', 'notComing')),
  note text not null default '' check (length(note) <= 200),
  updated_at timestamptz not null default now(),
  primary key (choir_id, event_id, member_id)
);
alter table event_rsvps enable row level security;
create policy event_rsvps_read on event_rsvps for select
  using (member_id = auth.uid() or is_conductor(choir_id));

create table ready_marks (
  choir_id uuid not null references choirs (id) on delete cascade,
  assignment_id text not null check (length(assignment_id) between 1 and 80),
  piece_id text not null check (length(piece_id) between 1 and 80),
  member_id uuid not null references auth.users (id) on delete cascade,
  part choir_part not null,
  marked_at timestamptz not null default now(),
  primary key (choir_id, assignment_id, piece_id, member_id)
);
alter table ready_marks enable row level security;
create policy ready_marks_read on ready_marks for select using (is_member(choir_id));

-- ---------------------------------------------------------------- events

-- put_item as before, plus: an event needs a title, a kind and a start.
create or replace function put_item(c uuid, k item_kind, item_id text, item jsonb,
                                    m uuid default null) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not is_conductor(c) then raise exception 'only the conductor edits'; end if;
  if item ->> 'id' is distinct from item_id
     or item ->> 'choirId' is distinct from c::text then
    raise exception 'item does not match';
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
  insert into choir_items (choir_id, kind, id, body, media_id, updated_by)
    values (c, k, item_id, item, m, auth.uid())
  on conflict (choir_id, kind, id) do update
    set body = excluded.body, media_id = excluded.media_id,
        updated_by = excluded.updated_by, updated_at = now();
end $$;

-- An event's answers and an assignment's ready marks go with it.
create function _item_cleanup() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if old.kind = 'event' then
    delete from event_rsvps where choir_id = old.choir_id and event_id = old.id;
  elsif old.kind = 'assignment' then
    delete from ready_marks where choir_id = old.choir_id and assignment_id = old.id;
  end if;
  return old;
end $$;
create trigger choir_items_cleanup after delete on choir_items
  for each row execute function _item_cleanup();

-- Someone who leaves or is removed takes their answers and marks along.
create function _member_cleanup() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  delete from event_rsvps where choir_id = old.choir_id and member_id = old.user_id;
  delete from ready_marks where choir_id = old.choir_id and member_id = old.user_id;
  return old;
end $$;
create trigger members_cleanup after delete on members
  for each row execute function _member_cleanup();

-- ---------------------------------------------------------------- answers

-- The caller's answer to an event; a null reply takes it back.
create function set_rsvp(c uuid, event text, reply text, body text default '')
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not is_member(c) then raise exception 'not a member'; end if;
  if not exists (select 1 from choir_items
                 where choir_id = c and kind = 'event' and id = event) then
    raise exception 'no such event';
  end if;
  if reply is null then
    delete from event_rsvps
     where choir_id = c and event_id = event and member_id = auth.uid();
    return;
  end if;
  insert into event_rsvps (choir_id, event_id, member_id, answer, note)
    values (c, event, auth.uid(), reply, trim(coalesce(body, '')))
  on conflict (choir_id, event_id, member_id) do update
    set answer = excluded.answer, note = excluded.note, updated_at = now();
end $$;

-- ---------------------------------------------------------------- ready

-- A singer with a part marks one piece of an assignment ready, or unmarks.
create function set_ready(c uuid, assignment text, piece text, ready boolean)
returns void
language plpgsql security definer set search_path = public as $$
declare
  me members;
begin
  me := my_member(c);
  if me.user_id is null or me.role <> 'singer' or me.part is null then
    raise exception 'only a singer with a part marks ready';
  end if;
  if not exists (
       select 1 from choir_items i, jsonb_array_elements(i.body -> 'pieces') p
        where i.choir_id = c and i.kind = 'assignment' and i.id = assignment
          and p ->> 'id' = piece) then
    raise exception 'no such piece';
  end if;
  if ready then
    insert into ready_marks (choir_id, assignment_id, piece_id, member_id, part)
      values (c, assignment, piece, auth.uid(), me.part)
    on conflict (choir_id, assignment_id, piece_id, member_id) do update
      set part = excluded.part, marked_at = now();
  else
    delete from ready_marks
     where choir_id = c and assignment_id = assignment and piece_id = piece
       and member_id = auth.uid();
  end if;
end $$;

revoke execute on function set_rsvp, set_ready, _item_cleanup, _member_cleanup
  from public, anon, authenticated;
grant execute on function set_rsvp, set_ready to authenticated;
