-- Account deletion (_delete_account). Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

-- 1 conductor, 2 soprano leader, 3 soprano, 4 alto.
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000001', 'sef@t'),
  ('00000000-0000-0000-0000-000000000002', 'lider@t'),
  ('00000000-0000-0000-0000-000000000003', 'sop@t'),
  ('00000000-0000-0000-0000-000000000004', 'alto@t');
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

select pg_temp.as_user(1);
insert into ids values ('c', create_choir('Koro', 'Şef'));
insert into ids values ('inv', create_invite((select v::uuid from ids where k = 'c')));
select pg_temp.as_user(2);
insert into ids values ('r2', request_join((select v from ids where k = 'inv'), 'Lider', 'soprano'));
select pg_temp.as_user(3);
insert into ids values ('r3', request_join((select v from ids where k = 'inv'), 'Sop', 'soprano'));
select pg_temp.as_user(4);
insert into ids values ('r4', request_join((select v from ids where k = 'inv'), 'Alto', 'alto'));
select pg_temp.as_user(1);
select decide_join((select v::uuid from ids where k = x), true) from (values ('r2'), ('r3'), ('r4')) v(x);
select set_section_leader((select v::uuid from ids where k = 'c'),
                          '00000000-0000-0000-0000-000000000002', true);

select pg_temp.as_admin();
insert into media (id, choir_id, kind, owner_id, ext, mime, size_bytes, status, drive_file_id) values
  ('20000000-0000-0000-0000-000000000003', (select v::uuid from ids where k = 'c'), 'take',
   '00000000-0000-0000-0000-000000000003', 'wav', 'audio/wav', 100, 'ready', 'd-take3'),
  ('20000000-0000-0000-0000-000000000004', (select v::uuid from ids where k = 'c'), 'take',
   '00000000-0000-0000-0000-000000000004', 'wav', 'audio/wav', 100, 'ready', 'd-take4'),
  ('20000000-0000-0000-0000-000000000002', (select v::uuid from ids where k = 'c'), 'voice_note',
   '00000000-0000-0000-0000-000000000002', 'wav', 'audio/wav', 100, 'ready', 'd-voice');
select pg_temp.as_user(1);
select put_item((select v::uuid from ids where k = 'c'), 'assignment', 'a1',
  jsonb_build_object('id', 'a1', 'choirId', (select v from ids where k = 'c'), 'pieces', '[]'::jsonb));
select pg_temp.as_user(3);
insert into ids values ('s3', submit_take((select v::uuid from ids where k = 'c'), 'a1', 'p1',
  '20000000-0000-0000-0000-000000000003', 1000));
-- The leader sends it back with a note: feedback written by user 2.
select pg_temp.as_user(2);
select leader_decide((select v::uuid from ids where k = 's3'), false, 'Nefes',
  '{}', '[]', '20000000-0000-0000-0000-000000000002');
select pg_temp.as_user(4);
insert into ids values ('s4', submit_take((select v::uuid from ids where k = 'c'), 'a1', 'p1',
  '20000000-0000-0000-0000-000000000004', 1000));

-- Nobody but the service role may call it.
select pg_temp.as_user(3);
select throws_ok($$ select _delete_account('00000000-0000-0000-0000-000000000003') $$,
  '42501', null, 'a signed-in user cannot call it directly');
set local role anon;
select throws_ok($$ select _delete_account('00000000-0000-0000-0000-000000000003') $$,
  '42501', null, 'nor anon');

select pg_temp.as_admin();
set local role service_role;
-- The conductor deletes the choir first.
select throws_ok($$ select _delete_account('00000000-0000-0000-0000-000000000001') $$,
  'conducts a choir', 'a conductor cannot delete their account');
select throws_ok($$ select _delete_account('00000000-0000-0000-0000-000000000099') $$,
  'no such user', 'an unknown user is refused');

-- The leader goes: their note on someone else's take goes too, the take stays.
select lives_ok($$ select _delete_account('00000000-0000-0000-0000-000000000002') $$,
  'the section leader deletes their account');
select pg_temp.as_admin();
select is((select count(*)::int from auth.users where id = '00000000-0000-0000-0000-000000000002'), 0, 'leader user gone');
select is((select count(*)::int from feedback where author_id = '00000000-0000-0000-0000-000000000002'), 0, 'their feedback gone');
select is((select count(*)::int from media where owner_id = '00000000-0000-0000-0000-000000000002'), 0, 'their voice note row gone');
select is((select count(*)::int from submissions where id = (select v::uuid from ids where k = 's3')), 1, 'the singer''s take stays');

-- The soprano goes: membership, take and media row with them; the alto's stay.
set local role service_role;
select lives_ok($$ select _delete_account('00000000-0000-0000-0000-000000000003') $$,
  'a singer deletes their account');
select pg_temp.as_admin();
select is((select count(*)::int from members where user_id = '00000000-0000-0000-0000-000000000003'), 0, 'membership gone');
select is((select count(*)::int from submissions where member_id = '00000000-0000-0000-0000-000000000003'), 0, 'takes gone');
select is((select count(*)::int from media where owner_id = '00000000-0000-0000-0000-000000000003'), 0, 'media rows gone');
select is((select count(*)::int from submissions where id = (select v::uuid from ids where k = 's4')), 1, 'another singer''s take stays');

-- Deleting a choir takes its Drive token out of Vault too.
select pg_temp.as_admin();
select _store_drive((select v::uuid from ids where k = 'c'), 'koro@gmail.com', 'refresh-x', 'root-x', '{}', '00000000-0000-0000-0000-000000000001');
select is((select count(*)::int from vault.secrets where name = 'drive-' || (select v from ids where k = 'c')), 1, 'the Drive token is in Vault');
delete from choirs where id = (select v::uuid from ids where k = 'c');
select is((select count(*)::int from vault.secrets where name = 'drive-' || (select v from ids where k = 'c')), 0, 'and leaves with the choir');

select * from finish();
rollback;
