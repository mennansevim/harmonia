-- STRAT-03 Faz 3.3 shared range results. Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(14);

-- Choir 1 = sef1, ece (soprano), aylin (alto), deniz (tenor). Choir 2 = sef2.
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000001', 'sef1@t'),
  ('00000000-0000-0000-0000-000000000003', 'ece@t'),
  ('00000000-0000-0000-0000-000000000005', 'aylin@t'),
  ('00000000-0000-0000-0000-000000000007', 'deniz@t'),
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
create function pg_temp.visible() returns int language sql as $$
  select count(*)::int from range_results
$$;

select pg_temp.as_user(1);
insert into ids values ('c1', create_choir('Koro Bir', 'Şef Bir'));
insert into ids values ('inv1', create_invite(pg_temp.c1()));
select pg_temp.as_user(3);
insert into ids values ('r3', request_join((select v from ids where k = 'inv1'), 'Ece', 'soprano'));
select pg_temp.as_user(5);
insert into ids values ('r5', request_join((select v from ids where k = 'inv1'), 'Aylin', 'alto'));
select pg_temp.as_user(7);
insert into ids values ('r7', request_join((select v from ids where k = 'inv1'), 'Deniz', 'tenor'));
select pg_temp.as_user(1);
select decide_join((select v::uuid from ids where k = k2), true)
  from (values ('r3'), ('r5'), ('r7')) v(k2);
select pg_temp.as_user(11);
insert into ids values ('c2', create_choir('Koro İki', 'Şef İki'));

-- ---------------------------------------------------------------- share
select pg_temp.as_user(1);
select throws_ok(
  $$ select share_range(pg_temp.c1(), 48, 72, 80, 'match-1', now()) $$,
  'only a singer shares a range', 'the conductor does not share a range');
select pg_temp.as_user(11);
select throws_ok(
  $$ select share_range(pg_temp.c1(), 48, 72, 80, 'match-1', now()) $$,
  'only a singer shares a range', 'an outsider cannot share');
select pg_temp.as_user(3);
select throws_ok(
  $$ select share_range(pg_temp.c1(), 72, 48, 80, 'match-1', now()) $$,
  null, 'the top note must be above the bottom one');
select throws_ok(
  $$ select share_range(pg_temp.c1(), 60, 84, 80, 'match-1', now() + interval '1 day') $$,
  'measured in the future', 'a result from the future is refused');
select lives_ok(
  $$ select share_range(pg_temp.c1(), 60, 84, 82, 'match-1', now()) $$,
  'a singer shares their result');
select throws_ok(
  $$ select share_range(pg_temp.c1(), 60, 86, 90, 'match-1', now()) $$,
  'once a day', 'a second share the same day is refused');
select is(pg_temp.visible(), 1, 'a sharer sees their own row');

-- ---------------------------------------------------------------- read
select pg_temp.as_user(5);
select is(pg_temp.visible(), 0, 'a singer who has not shared sees nothing');
select lives_ok(
  $$ select share_range(pg_temp.c1(), 48, 70, 75, 'match-1', now()) $$,
  'the second singer shares');
select is(pg_temp.visible(), 2, 'having shared, she sees the others');
select pg_temp.as_user(1);
select is(pg_temp.visible(), 2, 'the conductor sees every shared result');
select pg_temp.as_user(11);
select is(pg_temp.visible(), 0, 'another choir sees nothing');

-- ---------------------------------------------------------------- withdraw
select pg_temp.as_user(3);
select unshare_range(pg_temp.c1());
select pg_temp.as_user(1);
select is(pg_temp.visible(), 1, 'unsharing deletes the row');
select remove_member(pg_temp.c1(), '00000000-0000-0000-0000-000000000005');
select is(pg_temp.visible(), 0, 'a removed singer takes their result along');

select * from finish();
rollback;
