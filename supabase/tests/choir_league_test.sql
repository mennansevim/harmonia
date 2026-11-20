-- STRAT-03 Faz 5a weekly league. Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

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
create temp table ids (k text primary key, v text);
grant all on ids to authenticated;
create function pg_temp.c1() returns uuid language sql as $$
  select v::uuid from ids where k = 'c1'
$$;
create function pg_temp.monday() returns date language sql as $$
  select (current_date - (extract(isodow from current_date)::int - 1))
$$;
create function pg_temp.visible() returns int language sql as $$
  select count(*)::int from practice_weeks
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

select pg_temp.as_user(3);
select throws_ok(
  $$ select report_week(pg_temp.c1(), pg_temp.monday(), 3, 80) $$,
  'league is off', 'no report before the conductor switches it on');
select throws_ok(
  $$ select set_league(pg_temp.c1(), true, 30) $$,
  'only the conductor edits', 'a singer cannot run the league');
select pg_temp.as_user(1);
select lives_ok($$ select set_league(pg_temp.c1(), true, 30) $$,
  'the conductor switches it on');
select throws_ok(
  $$ select report_week(pg_temp.c1(), pg_temp.monday(), 3, 80) $$,
  'only a singer with a part reports', 'the conductor does not report');

select pg_temp.as_user(3);
select throws_ok(
  $$ select report_week(pg_temp.c1(), pg_temp.monday() + 1, 3, 80) $$,
  null, 'a week starts on a Monday');
select throws_ok(
  $$ select report_week(pg_temp.c1(), pg_temp.monday() - 28, 3, 80) $$,
  'not this week', 'old weeks cannot be rewritten');
select throws_ok(
  $$ select report_week(pg_temp.c1(), pg_temp.monday(), 9, 80) $$,
  null, 'a week has at most seven days');
select lives_ok($$ select report_week(pg_temp.c1(), pg_temp.monday(), 4, 80) $$,
  'a singer reports the week');

select pg_temp.as_user(5);
select is(pg_temp.visible(), 0, 'a singer who has not reported sees nothing');
select report_week(pg_temp.c1(), pg_temp.monday(), 2, null);
select is(pg_temp.visible(), 2, 'having reported, she sees the others');
select pg_temp.as_user(11);
select is(pg_temp.visible(), 0, 'another choir sees nothing');

select pg_temp.as_user(3);
select leave_league(pg_temp.c1());
select pg_temp.as_user(1);
select is(pg_temp.visible(), 1, 'leaving takes the reports back');

select * from finish();
rollback;
