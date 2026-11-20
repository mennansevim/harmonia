-- CONSENT-01 parental consent: age bands, immutability, RLS, grants, choir
-- gate, link record/confirm, account deletion. Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(38);

-- 41 adult, 42 exactly 18, 43 is 17, 44 is 13, 45 is 12, 46 never declares.
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000041', 'yetiskin@t'),
  ('00000000-0000-0000-0000-000000000042', 'onsekiz@t'),
  ('00000000-0000-0000-0000-000000000043', 'onyedi@t'),
  ('00000000-0000-0000-0000-000000000044', 'onuc@t'),
  ('00000000-0000-0000-0000-000000000045', 'oniki@t'),
  ('00000000-0000-0000-0000-000000000046', 'beyan-yok@t'),
  ('00000000-0000-0000-0000-000000000047', 'kardes@t');

create function pg_temp.as_user(n int) returns void language sql as $$
  select set_config('role', 'authenticated', true),
         set_config('request.jwt.claims',
           json_build_object('sub', '00000000-0000-0000-0000-0000000000'
             || lpad(n::text, 2, '0'), 'role', 'authenticated')::text, true);
$$;
create function pg_temp.as_admin() returns void language sql as $$
  select set_config('role', 'postgres', true);
$$;
create function pg_temp.y(age int) returns int language sql as $$
  select extract(year from (now() at time zone 'utc'))::int - age;
$$;
create temp table ids (k text primary key, v text);
grant all on ids to authenticated;
grant execute on function pg_temp.y(int) to authenticated, anon;

-- Age bands (same boundaries as consent_core_test.ts).
select pg_temp.as_user(41);
select is(declare_birth_year(pg_temp.y(40))->>'ageBand', 'adult', '40: adult');
select is(my_account_consent()->>'consentRequired', 'false', 'an adult needs no consent');
select is(my_account_consent()->>'status', 'not_required', 'status not_required');
select pg_temp.as_user(42);
select is(declare_birth_year(pg_temp.y(18))->>'ageBand', 'adult', '18: adult');
select pg_temp.as_user(43);
select is(declare_birth_year(pg_temp.y(17))->>'status', 'pending', '17: pending');
select is(my_account_consent()->>'consentRequired', 'true', '17: consent required');
select pg_temp.as_user(44);
select is(declare_birth_year(pg_temp.y(13))->>'ageBand', 'minor', '13: minor');
select pg_temp.as_user(45);
select throws_ok($$ select declare_birth_year(pg_temp.y(12)) $$,
  'under_minimum_age', '12: no account');
select is((select count(*)::int from account_age), 0, 'nothing stored for under 13');
select throws_ok($$ select declare_birth_year(pg_temp.y(-1)) $$,
  'birth_year_invalid', 'a future year is refused');

-- Birth year is fixed once declared.
select pg_temp.as_user(43);
select throws_ok($$ select declare_birth_year(pg_temp.y(30)) $$,
  'birth_year_already_set', 'a minor cannot become an adult');
select lives_ok($$ select declare_birth_year(pg_temp.y(17)) $$, 'same year again is a no-op');
select is((select count(*)::int from account_age), 1, 'a user sees only their own row');
select throws_ok($$ update account_age set status = 'confirmed' $$,
  '42501', null, 'a user cannot confirm themselves');
select throws_ok($$ insert into account_age (user_id, birth_year, status)
  values ('00000000-0000-0000-0000-000000000046', 1990, 'not_required') $$,
  '42501', null, 'a user cannot insert');
select throws_ok($$ select account_consent_ok('00000000-0000-0000-0000-000000000043') $$,
  '42501', null, 'account_consent_ok is service-role only');
select throws_ok($$ select _consent_confirm('h') $$, '42501', null, 'confirm is service-role only');

select pg_temp.as_user(46);
select is(my_account_consent()->>'status', 'undeclared', 'no declaration: undeclared');
select is(my_account_consent()->>'consentRequired', 'true', 'and consent required');

select pg_temp.as_admin();
set local role anon;
select throws_ok($$ select declare_birth_year(1990) $$, '42501', null, 'anon cannot declare');

-- Choir create/join wait for consent.
select pg_temp.as_user(41);
insert into ids values ('c', create_choir('Koro', 'Şef'));
insert into ids values ('inv', create_invite((select v::uuid from ids where k = 'c')));
select pg_temp.as_user(43);
select throws_ok($$ select create_choir('Benim', 'Ben') $$,
  'parental_consent_required', 'a pending minor cannot create a choir');
select pg_temp.as_user(46);
select throws_ok($$ select request_join((select v from ids where k = 'inv'), 'X', 'alto') $$,
  'parental_consent_required', 'an undeclared account cannot join');

-- Link: record, rate limit, confirm (service role).
select pg_temp.as_admin();
insert into account_age (user_id, birth_year, status)
  values ('00000000-0000-0000-0000-000000000047', pg_temp.y(16), 'pending');
set local role service_role;
select is(_consent_record_send('00000000-0000-0000-0000-000000000043', 'h1',
  repeat('a', 64), 'v***@g***.com', 'v1', '7 days', 3, 6, 60), 'ok', 'a link is recorded');
select is(_consent_record_send('00000000-0000-0000-0000-000000000043', 'h1b',
  repeat('a', 64), 'v***@g***.com', 'v1', '7 days', 3, 6, 60), 'cooldown', 'a second send within 60 s waits');
select is(_consent_record_send('00000000-0000-0000-0000-000000000047', 'h7',
  repeat('a', 64), 'v***@g***.com', 'v1', '7 days', 3, 6, 60),
  'recipient_cooldown', 'the same recipient is throttled across accounts');
select pg_temp.as_admin();
update account_age set last_sent_at = now() - interval '2 minutes', sends_today = 3
 where user_id = '00000000-0000-0000-0000-000000000043';
update consent_recipient_limit set last_sent_at = now() - interval '2 minutes', sends_today = 6
 where recipient_key = repeat('a', 64);
set local role service_role;
select is(_consent_record_send('00000000-0000-0000-0000-000000000043', 'h1c',
  repeat('a', 64), 'v***@g***.com', 'v1', '7 days', 3, 6, 60), 'daily_limit', 'at most 3 sends a day');
select is(_consent_record_send('00000000-0000-0000-0000-000000000047', 'h7b',
  repeat('a', 64), 'v***@g***.com', 'v1', '7 days', 3, 6, 60),
  'recipient_daily_limit', 'one recipient gets at most 6 sends across accounts');
select is(_consent_record_send('00000000-0000-0000-0000-000000000041', 'h9',
  repeat('a', 64), 'v***@g***.com', 'v1', '7 days', 3, 6, 60), 'not_required', 'adults get no link');
select is(_consent_record_send('00000000-0000-0000-0000-000000000046', 'h8',
  repeat('a', 64), 'v***@g***.com', 'v1', '7 days', 3, 6, 60), 'undeclared', 'undeclared gets no link');
select is((select state from _consent_lookup('h1')), 'pending', 'link is pending');
select is(_consent_confirm('yok'), 'invalid', 'unknown token');
select is(_consent_confirm('h1'), 'confirmed', 'the parent confirms');
select is(_consent_confirm('h1'), 'already_confirmed', 'confirming twice is harmless');
select ok(account_consent_ok('00000000-0000-0000-0000-000000000043'), 'consent now ok');
select is(_consent_record_send('00000000-0000-0000-0000-000000000044', 'h2',
  repeat('b', 64), 'v***@g***.com', 'v1', '0 seconds', 3, 6, 60), 'ok', 'a link that expires at once');
select is(_consent_confirm('h2'), 'expired', 'an expired link does not confirm');

select pg_temp.as_user(43);
select lives_ok($$ select create_choir('Benim', 'Ben') $$, 'after consent the minor may create a choir');

-- Account deletion takes the row.
select pg_temp.as_admin();
set local role service_role;
select _delete_account('00000000-0000-0000-0000-000000000044');
select pg_temp.as_admin();
select is((select count(*)::int from account_age
            where user_id = '00000000-0000-0000-0000-000000000044'), 0,
  'account deletion removes the consent row');

select * from finish();
rollback;
