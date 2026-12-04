-- RANK-01 rankings, daily challenge, friends. Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(32);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000001', 'ada@t'),
  ('00000000-0000-0000-0000-000000000002', 'bora@t'),
  ('00000000-0000-0000-0000-000000000003', 'cem@t'),
  ('00000000-0000-0000-0000-000000000004', 'genc@t'),
  ('00000000-0000-0000-0000-000000000005', 'dila@t');
insert into account_age (user_id, birth_year, status) values
  ('00000000-0000-0000-0000-000000000001', 1990, 'not_required'),
  ('00000000-0000-0000-0000-000000000002', 1991, 'not_required'),
  ('00000000-0000-0000-0000-000000000003', 1992, 'not_required'),
  -- a minor whose parent has not confirmed
  ('00000000-0000-0000-0000-000000000004',
     extract(year from now())::int - 15, 'pending'),
  ('00000000-0000-0000-0000-000000000005', 1993, 'not_required');

create function pg_temp.as_user(n int) returns void language sql as $$
  select set_config('role', 'authenticated', true),
         set_config('request.jwt.claims',
           json_build_object('sub', '00000000-0000-0000-0000-0000000000'
             || lpad(n::text, 2, '0'), 'role', 'authenticated')::text, true);
$$;
create temp table ids (k text primary key, v text);
grant all on ids to authenticated;
create function pg_temp.today() returns text language sql as $$
  select to_char((now() at time zone 'utc')::date, 'YYYY-MM-DD')
$$;
create function pg_temp.monday() returns date language sql as $$
  select ((now() at time zone 'utc')::date
          - (extract(isodow from (now() at time zone 'utc')::date)::int - 1))
$$;

-- Joining
select pg_temp.as_user(4);
select throws_ok($$ select rank_join('Genç') $$, 'consent_required',
  'a minor without a parent''s confirmation cannot join');
select pg_temp.as_user(1);
select throws_ok($$ select rank_join('ab') $$, 'nickname_invalid',
  'a nickname has at least three characters');
select throws_ok($$ select rank_join('ada@mail.com') $$, 'nickname_invalid',
  'a nickname cannot be an e-mail address');
select throws_ok($$ select rank_submit('ex:draft-mixed:draft-1', 5, 6, 30000) $$,
  'not_joined', 'no score before joining');
select lives_ok($$ select rank_join('Ada Söz') $$, 'an adult joins');
select ok((select rank_me()->>'friendCode') ~ '^[A-HJ-NP-Z2-9]{8}$',
  'joining gives a friend code');
insert into ids values ('code1', (select rank_me()->>'friendCode'));
select pg_temp.as_user(2);
select throws_ok($$ select rank_join('ada söz') $$, 'nickname_taken',
  'nicknames are unique regardless of case');
select lives_ok($$ select rank_join('Bora') $$, 'a second learner joins');
insert into ids values ('code2', (select rank_me()->>'friendCode'));
select pg_temp.as_user(3);
select rank_join('Cem');

-- Others' rows are never selectable directly
select throws_ok($$ select count(*) from rank_scores $$, '42501', null,
  'the score table is not readable');
select throws_ok($$ select count(*) from rank_profiles $$, '42501', null,
  'the profile table is not readable');

-- Submitting
select pg_temp.as_user(1);
select throws_ok($$ select rank_submit('ex:draft-mixed:draft-1', 7, 6, 30000) $$,
  'implausible', 'correct cannot exceed total');
select throws_ok($$ select rank_submit('ex:draft-mixed:draft-1', 6, 6, 1000) $$,
  'implausible', 'too fast to have listened');
select throws_ok($$ select rank_submit('EX:Bad Board', 5, 6, 30000) $$,
  'implausible', 'a board id follows the pattern');
select lives_ok($$ select rank_submit('ex:draft-mixed:draft-1', 5, 6, 40000) $$,
  'a plausible score is accepted');
select rank_submit('ex:draft-mixed:draft-1', 4, 6, 20000);
select is((select (rank_board('ex:draft-mixed:draft-1')->'top'->0->>'correct')::int),
  5, 'a worse attempt does not replace the best');
select rank_submit('ex:draft-mixed:draft-1', 5, 6, 30000);
select is((select (rank_board('ex:draft-mixed:draft-1')->'top'->0->>'answerMs')::int),
  30000, 'the same accuracy in less time replaces it');

select pg_temp.as_user(2);
select rank_submit('ex:draft-mixed:draft-1', 6, 6, 50000);
select pg_temp.as_user(3);
select rank_submit('ex:draft-mixed:draft-1', 5, 6, 35000);

select pg_temp.as_user(1);
select is((rank_board('ex:draft-mixed:draft-1')->>'count')::int, 3,
  'three tried');
select is((rank_board('ex:draft-mixed:draft-1')->>'myRank')::int, 2,
  'accuracy first: 6/6 beats 5/6, then the faster 5/6');
select is((rank_board('ex:draft-mixed:draft-1')->'top'->0->>'nickname'),
  'Bora', 'nicknames, not accounts, are shown');
select ok(not (rank_board('ex:draft-mixed:draft-1')->'top'->0 ? 'user_id'),
  'no account id leaves the server');

-- Daily boards keep the first attempt within the date window
select throws_ok(
  $$ select rank_submit('daily:2020-01-01:orta:v1', 8, 8, 40000) $$,
  'out_of_window', 'an old day cannot be submitted');
select lives_ok(format($$ select rank_submit('daily:%s:orta:v1', 6, 8, 40000) $$,
  pg_temp.today()), 'today''s challenge is accepted');
select rank_submit('daily:' || pg_temp.today() || ':orta:v1', 8, 8, 30000);
select is((rank_board('daily:' || pg_temp.today() || ':orta:v1')->'top'->0->>'correct')::int,
  6, 'only the first attempt of the day counts');

-- Friends
select throws_ok(format($$ select rank_add_friend(%L) $$,
  (select v from ids where k = 'code1')), 'own_code', 'not oneself');
select throws_ok($$ select rank_add_friend('ZZZZZZZZ') $$, 'code_unknown',
  'an unknown code');
select is((select rank_add_friend(lower((select v from ids where k = 'code2')))->>'nickname'),
  'Bora', 'a friend is added by code, case-insensitive');
select is((rank_board('ex:draft-mixed:draft-1', true)->>'count')::int, 2,
  'the friends board holds me and my friends');
select pg_temp.as_user(2);
select is(jsonb_array_length(rank_friend_list()), 1,
  'friendship is mutual');

-- Weekly league
select throws_ok(format($$ select rank_report_week(%L, 100) $$,
  pg_temp.monday() - 28), 'out_of_window', 'old weeks cannot be rewritten');
select rank_report_week(pg_temp.monday(), 120);
select pg_temp.as_user(1);
select rank_report_week(pg_temp.monday(), 300);
select is((rank_week(pg_temp.monday())->>'myRank')::int, 1,
  'more XP ranks higher this week');

-- A learner who has not joined sees no board
select pg_temp.as_user(5);
select throws_ok($$ select rank_board('ex:draft-mixed:draft-1') $$,
  'not_joined', 'boards are for those who joined');

-- Leaving takes everything back
select pg_temp.as_user(2);
select rank_leave();
select pg_temp.as_user(1);
select is((rank_board('ex:draft-mixed:draft-1')->>'count')::int, 2,
  'a learner who left is off the board');

select * from finish();
rollback;
