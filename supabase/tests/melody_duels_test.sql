-- DUEL-01 melody duels between friends. Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000001', 'ada@t'),
  ('00000000-0000-0000-0000-000000000002', 'bora@t'),
  ('00000000-0000-0000-0000-000000000003', 'cem@t');
insert into account_age (user_id, birth_year, status) values
  ('00000000-0000-0000-0000-000000000001', 1990, 'not_required'),
  ('00000000-0000-0000-0000-000000000002', 1991, 'not_required'),
  ('00000000-0000-0000-0000-000000000003', 1992, 'not_required');

create function pg_temp.as_user(n int) returns void language sql as $$
  select set_config('role', 'authenticated', true),
         set_config('request.jwt.claims',
           json_build_object('sub', '00000000-0000-0000-0000-0000000000'
             || lpad(n::text, 2, '0'), 'role', 'authenticated')::text, true);
$$;
create temp table ids (k text primary key, v text);
grant all on ids to authenticated;

select pg_temp.as_user(1);
select rank_join('Ada');
insert into ids select 'ada', rank_me()->>'friendCode';
select pg_temp.as_user(2);
select rank_join('Bora');
insert into ids select 'bora', rank_me()->>'friendCode';
select pg_temp.as_user(3);
select rank_join('Cem');
insert into ids select 'cem', rank_me()->>'friendCode';

-- Only friends
select pg_temp.as_user(1);
select throws_ok(
  $$ select duel_create((select v from ids where k = 'bora'),
                        'l3-arc', 'echo-1', 4, 5) $$,
  'not_friends', 'a duel needs a friendship');
select rank_add_friend((select v from ids where k = 'bora'));
select throws_ok(
  $$ select duel_create((select v from ids where k = 'bora'),
                        'l3-arc', 'echo-1', 6, 5) $$,
  'implausible', 'more right notes than steps is refused');
select throws_ok(
  $$ select duel_create((select v from ids where k = 'bora'),
                        'L3 ARC', 'echo-1', 4, 5) $$,
  'implausible', 'a melody id outside the pattern is refused');
insert into ids select 'd1', duel_create((select v from ids where k = 'bora'),
                                         'l3-arc', 'echo-1', 4, 5)::text;
select is(jsonb_array_length(duel_list()), 1, 'the challenger sees the duel');
select is(duel_list()->0->>'role', 'challenger', 'as the challenger');
select is((duel_list()->0->>'theirsRight'), null, 'with no answer yet');

-- No direct table access
select throws_ok($$ select * from melody_duels $$, '42501',
  'rows are not selectable');

-- Someone else cannot answer
select pg_temp.as_user(3);
select is(jsonb_array_length(duel_list()), 0, 'a third learner sees nothing');
select throws_ok(
  $$ select duel_answer((select v from ids where k = 'd1')::uuid, 5, 5) $$,
  'duel_closed', 'only the opponent answers');

-- The opponent answers once
select pg_temp.as_user(2);
select is(duel_list()->0->>'role', 'opponent', 'the friend is the opponent');
select is((duel_list()->0->>'theirsRight')::int, 4,
  'and sees the challenger''s score');
select lives_ok(
  $$ select duel_answer((select v from ids where k = 'd1')::uuid, 5, 5) $$,
  'the opponent answers');
select throws_ok(
  $$ select duel_answer((select v from ids where k = 'd1')::uuid, 5, 5) $$,
  'duel_closed', 'a second answer is refused');

select pg_temp.as_user(1);
select is((duel_list()->0->>'theirsRight')::int, 5,
  'the challenger sees the answer');

-- At most three open duels to the same friend
select duel_create((select v from ids where k = 'bora'), 'l1-up', 'echo-1', 3, 3);
select duel_create((select v from ids where k = 'bora'), 'l1-up', 'echo-1', 3, 3);
select duel_create((select v from ids where k = 'bora'), 'l1-up', 'echo-1', 3, 3);
select throws_ok(
  $$ select duel_create((select v from ids where k = 'bora'),
                        'l1-up', 'echo-1', 3, 3) $$,
  'too_many', 'a fourth open duel to one friend is refused');

-- Removing the friend deletes the duels
select rank_remove_friend((select v from ids where k = 'bora'));
select is(jsonb_array_length(duel_list()), 0, 'removing the friend clears duels');

select * from finish();
rollback;
