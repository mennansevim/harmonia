-- CHOIR-C1 calendar, answers and ready marks. Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(24);

-- Choir 1 = sef1, ece (soprano), aylin (alto). Choir 2 = sef2.
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000001', 'sef1@t'),
  ('00000000-0000-0000-0000-000000000003', 'ece@t'),
  ('00000000-0000-0000-0000-000000000005', 'aylin@t'),
  ('00000000-0000-0000-0000-000000000011', 'sef2@t');
-- CONSENT-01: choir create/join needs a declared adult (or parent consent).
insert into account_age (user_id, birth_year, status)
  select id, 1990, 'not_required' from auth.users on conflict do nothing;

create function pg_temp.as_user(n int) returns void language sql as $$
  select set_config('role', 'authenticated', true),
         set_config('request.jwt.claims',
           json_build_object('sub', '00000000-0000-0000-0000-0000000000'
             || lpad(n::text, 2, '0'), 'role', 'authenticated')::text, true);
$$;
create function pg_temp.as_admin() returns void language sql as $$
  select set_config('role', 'postgres', true);
$$;
create temp table ids (k text primary key, v text);
grant all on ids to authenticated;
create function pg_temp.c1() returns uuid language sql as $$
  select v::uuid from ids where k = 'c1'
$$;
create function pg_temp.event(id text, title text) returns jsonb language sql as $$
  select jsonb_build_object('id', id, 'choirId', pg_temp.c1()::text,
    'kind', 'rehearsal', 'title', title, 'startsAt', '2026-11-20T16:00:00.000Z',
    'createdAt', '2026-11-12T09:00:00.000Z', 'place', 'Salon', 'note', '')
$$;

select pg_temp.as_user(1);
insert into ids values ('c1', create_choir('Koro Bir', 'Şef Bir'));
insert into ids values ('inv1', create_invite(pg_temp.c1()));
select pg_temp.as_user(3);
insert into ids values ('r3', request_join((select v from ids where k = 'inv1'), 'Ece', 'soprano'));
select pg_temp.as_user(5);
insert into ids values ('r5', request_join((select v from ids where k = 'inv1'), 'Aylin', 'alto'));
select pg_temp.as_user(1);
select decide_join((select v::uuid from ids where k = k2), true)
  from (values ('r3'), ('r5')) v(k2);
select pg_temp.as_user(11);
insert into ids values ('c2', create_choir('Koro İki', 'Şef İki'));

-- ---------------------------------------------------------------- events
select pg_temp.as_user(3);
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'event', 'e1', pg_temp.event('e1', 'Prova')) $$,
  'only the conductor edits', 'a singer cannot add an event');

select pg_temp.as_user(1);
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'event', 'e0', pg_temp.event('e0', '  ')) $$,
  'event is incomplete', 'an event needs a title');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'event', 'e0',
       pg_temp.event('e0', 'Prova') - 'startsAt') $$,
  'event is incomplete', 'an event needs a start');
select lives_ok(
  $$ select put_item(pg_temp.c1(), 'event', 'e1', pg_temp.event('e1', 'Salı provası')) $$,
  'the conductor adds an event');
select put_item(pg_temp.c1(), 'assignment', 'a1', jsonb_build_object(
  'id', 'a1', 'choirId', pg_temp.c1()::text,
  'pieces', jsonb_build_array(jsonb_build_object('id', 'p1', 'title', 'Gloria'))));

select pg_temp.as_user(3);
select is((select count(*)::int from choir_items where kind = 'event'), 1,
          'a singer sees the event');
select pg_temp.as_user(11);
select is((select count(*)::int from choir_items where kind = 'event'), 0,
          'another choir sees nothing');

-- ---------------------------------------------------------------- answers
select throws_ok(
  $$ select set_rsvp(pg_temp.c1(), 'e1', 'coming') $$,
  'not a member', 'an outsider cannot answer');
select pg_temp.as_user(3);
select throws_ok(
  $$ select set_rsvp(pg_temp.c1(), 'nope', 'coming') $$,
  'no such event', 'an unknown event is refused');
select throws_ok(
  $$ select set_rsvp(pg_temp.c1(), 'e1', 'perhaps') $$,
  '23514', null, 'an unknown answer is refused');
select lives_ok(
  $$ select set_rsvp(pg_temp.c1(), 'e1', 'notComing', '  Sınavım var ') $$,
  'a singer answers');
select is((select note from event_rsvps), 'Sınavım var', 'the note is trimmed');
select throws_ok(
  $$ insert into event_rsvps (choir_id, event_id, member_id, answer)
     values (pg_temp.c1(), 'e1', auth.uid(), 'coming') $$,
  '42501', null, 'tables are not written directly');

select pg_temp.as_user(5);
select is((select count(*)::int from event_rsvps), 0,
          'another singer does not see the answer');
select set_rsvp(pg_temp.c1(), 'e1', 'coming');
select pg_temp.as_user(1);
select is((select count(*)::int from event_rsvps), 2, 'the conductor sees every answer');
select pg_temp.as_user(11);
select is((select count(*)::int from event_rsvps), 0, 'another choir sees no answer');

select pg_temp.as_user(3);
select set_rsvp(pg_temp.c1(), 'e1', 'maybe');
select is((select answer from event_rsvps where member_id = auth.uid()), 'maybe',
          'an answer can change');
select set_rsvp(pg_temp.c1(), 'e1', null);
select is((select count(*)::int from event_rsvps), 0, 'an answer can be taken back');

-- ---------------------------------------------------------------- ready
select pg_temp.as_user(1);
select throws_ok(
  $$ select set_ready(pg_temp.c1(), 'a1', 'p1', true) $$,
  'only a singer with a part marks ready', 'the conductor has nothing to mark');
select pg_temp.as_user(3);
select throws_ok(
  $$ select set_ready(pg_temp.c1(), 'a1', 'nope', true) $$,
  'no such piece', 'an unknown piece is refused');
select set_ready(pg_temp.c1(), 'a1', 'p1', true);
select pg_temp.as_user(5);
select is((select part::text from ready_marks), 'soprano',
          'the choir sees who marked a piece ready, with their part');
select pg_temp.as_user(11);
select is((select count(*)::int from ready_marks), 0, 'another choir sees no mark');

-- ---------------------------------------------------------------- cleanup
select pg_temp.as_user(1);
select delete_item(pg_temp.c1(), 'event', 'e1');
select pg_temp.as_admin();
select is((select count(*)::int from event_rsvps), 0, 'an event takes its answers along');
select pg_temp.as_user(1);
select remove_member(pg_temp.c1(), '00000000-0000-0000-0000-000000000003');
select pg_temp.as_admin();
select is((select count(*)::int from ready_marks), 0,
          'a removed singer takes their marks along');
select is(has_function_privilege('authenticated', '_member_cleanup()', 'execute'), false,
          'cleanup functions are not callable by clients');

select * from finish();
rollback;
