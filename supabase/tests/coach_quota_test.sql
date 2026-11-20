-- STRAT-03 Faz 4 coach quota. Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(5);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000021', 'kullanici@t');

select ok(_coach_take('00000000-0000-0000-0000-000000000021', 2), 'first call');
select ok(_coach_take('00000000-0000-0000-0000-000000000021', 2), 'second call');
select ok(not _coach_take('00000000-0000-0000-0000-000000000021', 2),
          'the third call of the day is refused');
select is((select calls from coach_usage), 2, 'a refused call is not counted');

set local role authenticated;
select throws_ok(
  $$ select _coach_take('00000000-0000-0000-0000-000000000021', 99) $$,
  '42501', null, 'a signed-in user cannot take quota directly');
reset role;

select * from finish();
rollback;
