-- KORO-REF-01 F2: works, the change counter and assignments with takes.
-- Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(42);

-- Choir 1 = sef1, ece (soprano), aylin (alto). Choir 2 = sef2.
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000001', 'sef1@t'),
  ('00000000-0000-0000-0000-000000000003', 'ece@t'),
  ('00000000-0000-0000-0000-000000000005', 'aylin@t'),
  ('00000000-0000-0000-0000-000000000011', 'sef2@t');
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
create function pg_temp.n() returns bigint language sql as $$
  select n from choir_versions where choir_id = pg_temp.c1()
$$;
create function pg_temp.work(id text, title text, folder text) returns jsonb language sql as $$
  select jsonb_build_object('id', id, 'choirId', pg_temp.c1()::text,
    'title', title, 'folder', folder, 'composer', '', 'voicing', 'SATB',
    'createdAt', '2026-12-22T09:00:00.000Z',
    'midiIds', '[]'::jsonb, 'resourceIds', '[]'::jsonb)
$$;
-- Assignment a1: p1 (bars 5-8) and p2, for soprano and alto.
create function pg_temp.task(p1 jsonb, extra jsonb default '{}') returns jsonb language sql as $$
  select jsonb_build_object('id', 'a1', 'choirId', pg_temp.c1()::text,
    'title', 'Hafta 1', 'parts', jsonb_build_array('soprano', 'alto'),
    'maxRecordingSeconds', 120,
    'pieces', jsonb_build_array(
      jsonb_build_object('id', 'p1', 'title', 'Gloria', 'mode', 'lyrics',
        'fromMeasure', 5, 'toMeasure', 8, 'sectionNote', '',
        'withAccompaniment', false, 'midiReferenceId', null) || p1,
      jsonb_build_object('id', 'p2', 'title', 'Kyrie', 'mode', 'solfege'))) || extra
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
select pg_temp.as_admin();
insert into media (id, choir_id, kind, owner_id, ext, mime, size_bytes, status, drive_file_id) values
  ('10000000-0000-0000-0000-000000000003', pg_temp.c1(), 'take',
   '00000000-0000-0000-0000-000000000003', 'wav', 'audio/wav', 1000, 'ready', 'd-ece'),
  ('10000000-0000-0000-0000-000000000005', pg_temp.c1(), 'take',
   '00000000-0000-0000-0000-000000000005', 'wav', 'audio/wav', 1000, 'ready', 'd-aylin');

-- ---------------------------------------------------------------- works
select pg_temp.as_user(3);
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'work', 'w1', pg_temp.work('w1', 'Gloria', 'Gloria')) $$,
  'only the conductor edits', 'a singer cannot add a work');
select pg_temp.as_user(11);
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'work', 'w1', pg_temp.work('w1', 'Gloria', 'Gloria')) $$,
  'only the conductor edits', 'nor can another choir''s conductor');
select pg_temp.as_user(1);
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'work', 'w1', pg_temp.work('w1', ' ', 'Gloria')) $$,
  'work is incomplete', 'a work needs a title');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'work', 'w1', pg_temp.work('w1', 'Gloria', '')) $$,
  'work is incomplete', 'a work needs a folder');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'work', 'w1',
       pg_temp.work('w1', 'Gloria', 'Gloria') - 'midiIds') $$,
  'work is incomplete', 'a work lists its files');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'work', 'w1',
       pg_temp.work('w1', 'Gloria', 'Gloria') || '{"midiIds": ["yok.mid"]}') $$,
  'unknown reference', 'a work names only files the choir has');
select lives_ok(
  $$ select put_item(pg_temp.c1(), 'work', 'w1', pg_temp.work('w1', 'Gloria', 'Gloria')) $$,
  'the conductor adds a work');
select lives_ok(
  $$ select put_item(pg_temp.c1(), 'work', 'w1', pg_temp.work('w1', 'Gloria RV 589', 'Gloria')) $$,
  'and renames it');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'work', 'w1', pg_temp.work('w1', 'Gloria', 'Gloria RV 589')) $$,
  'work folder is fixed', 'but its folder stays');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'season', 's1',
       jsonb_build_object('id', 's1', 'choirId', pg_temp.c1()::text)) $$,
  'kind is not open yet', 'the later kinds wait for their phase');
select pg_temp.as_user(3);
select is((select body ->> 'title' from choir_items where kind = 'work'), 'Gloria RV 589',
          'a singer reads the work');
select throws_ok($$ select delete_item(pg_temp.c1(), 'work', 'w1') $$,
  'only the conductor edits', 'and cannot delete it');
select throws_ok($$ insert into choir_items (choir_id, kind, id, body, updated_by)
  values (pg_temp.c1(), 'work', 'w9', '{}', auth.uid()) $$, '42501', null,
  'nor write past the function');
select pg_temp.as_user(11);
select is((select count(*)::int from choir_items where kind = 'work'), 0,
          'another choir sees no work');

-- ---------------------------------------------------------------- pieces
select pg_temp.as_user(1);
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'assignment', 'a1', pg_temp.task('{"workId": "w9"}')) $$,
  'unknown work', 'a piece names only a work of the choir');
select lives_ok(
  $$ select put_item(pg_temp.c1(), 'assignment', 'a1', pg_temp.task('{}')) $$,
  'an assignment of an older app, without works, still goes');

-- ---------------------------------------------------------------- counter
insert into ids values ('n0', pg_temp.n()::text);
select is(pg_temp.n(), (select v::bigint from ids where k = 'n0'),
          'reading does not move the counter');
select put_item(pg_temp.c1(), 'event', 'e1', jsonb_build_object('id', 'e1',
  'choirId', pg_temp.c1()::text, 'kind', 'rehearsal', 'title', 'Prova',
  'startsAt', '2026-12-29T16:00:00.000Z'));
select ok(pg_temp.n() > (select v::bigint from ids where k = 'n0'),
          'a new event does');
select pg_temp.as_user(3);
update ids set v = pg_temp.n()::text where k = 'n0';
select set_rsvp(pg_temp.c1(), 'e1', 'coming');
select ok(pg_temp.n() > (select v::bigint from ids where k = 'n0'),
          'so does a singer''s answer');
select pg_temp.as_user(11);
select is((select count(*)::int from choir_versions where choir_id = pg_temp.c1()), 0,
          'another choir cannot read the counter');
select is((select n from choir_versions), 1::bigint + 1,
          'its own starts with the choir and counts its first member');
select throws_ok($$ update choir_versions set n = 99 $$, '42501', null,
  'nobody sets a counter');

-- ---------------------------------------------------------------- takes
select pg_temp.as_user(3);
select throws_ok($$ select submit_take(pg_temp.c1(), 'a1', 'p9',
  '10000000-0000-0000-0000-000000000003', 1000) $$,
  'assignment has changed', 'no take for a piece that is gone');
select lives_ok($$ select submit_take(pg_temp.c1(), 'a1', 'p1',
  '10000000-0000-0000-0000-000000000003', 1000) $$, 'ece sends p1');

select pg_temp.as_user(1);
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'assignment', 'a1', pg_temp.task('{"toMeasure": 12}')) $$,
  'assignment has takes', 'the bars of a sung piece stay');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'assignment', 'a1', pg_temp.task('{"mode": "solfege"}')) $$,
  'assignment has takes', 'and how it is sung');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'assignment', 'a1', pg_temp.task('{"id": "p3"}')) $$,
  'assignment has takes', 'and the piece itself');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'assignment', 'a1',
       pg_temp.task('{}', '{"parts": ["alto"]}')) $$,
  'assignment has takes', 'and the part that sang');
select throws_ok(
  $$ select put_item(pg_temp.c1(), 'assignment', 'a1',
       pg_temp.task('{}', '{"maxRecordingSeconds": 60}')) $$,
  'assignment has takes', 'and the limit is not cut');
select pg_temp.as_admin();
select ok(_breaks_takes(pg_temp.c1(), pg_temp.task('{}'), pg_temp.task(j::jsonb)), what)
  from (values
    ('{"fromMeasure": 4}', 'the first bar counts too'),
    ('{"sectionNote": "nakarat"}', 'and the named section'),
    ('{"withAccompaniment": true}', 'and the accompaniment'),
    ('{"midiReferenceId": "x.mid"}', 'and the file')) v(j, what);
select pg_temp.as_user(1);
select lives_ok(
  $$ select put_item(pg_temp.c1(), 'assignment', 'a1',
       pg_temp.task('{"title": "Gloria RV 589", "workId": "w1", "voicing": "SATB"}',
                    '{"title": "Hafta 1-2", "parts": ["soprano"]}')) $$,
  'title, work and a part nobody sang for may change');
select throws_ok($$ select delete_item(pg_temp.c1(), 'assignment', 'a1') $$,
  'assignment has takes', 'an assignment with takes is not deleted');
select throws_ok($$ select delete_item(pg_temp.c1(), 'work', 'w1') $$,
  'work is in use', 'nor a work an assignment uses');
select pg_temp.as_user(5);
select throws_ok($$ select submit_take(pg_temp.c1(), 'a1', 'p1',
  '10000000-0000-0000-0000-000000000005', 1000) $$,
  'assignment has changed', 'no take from a part it is no longer for');

select pg_temp.as_user(1);
select lives_ok(
  $$ select put_item(pg_temp.c1(), 'assignment', 'a1',
       pg_temp.task('{"workId": "w1"}', '{"closedAt": "2026-12-22T12:00:00.000Z"}')) $$,
  'an assignment with takes can be closed');
select pg_temp.as_user(5);
select throws_ok($$ select submit_take(pg_temp.c1(), 'a1', 'p1',
  '10000000-0000-0000-0000-000000000005', 1000) $$,
  'assignment is closed', 'a closed assignment takes nothing new');

-- ---------------------------------------------------------------- the end
select pg_temp.as_user(1);
select put_item(pg_temp.c1(), 'work', 'w2', pg_temp.work('w2', 'Kyrie', 'Kyrie'));
select lives_ok($$ select delete_item(pg_temp.c1(), 'work', 'w2') $$,
  'a work nobody uses can go');
select pg_temp.as_admin();
select lives_ok($$ delete from choirs where id = pg_temp.c1() $$,
  'a choir with works and takes is deleted whole');
select is((select count(*)::int from choir_versions where choir_id = pg_temp.c1()), 0,
          'and its counter with it');

select * from finish();
rollback;
