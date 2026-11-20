-- PAY-02 subscriptions: RLS, grants, is_premium, my_entitlement, account
-- deletion cascade. Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(37);

-- 31 active, 32 grace, 33 expired, 34 billing_retry, 35 active but past
-- expiry, 36 complimentary (app metadata), 37 self-written user metadata,
-- 38 no subscription, 39 active Sandbox row in a Production deployment.
insert into auth.users (id, email, raw_app_meta_data, raw_user_meta_data) values
  ('00000000-0000-0000-0000-000000000031', 'aktif@t', '{}', '{}'),
  ('00000000-0000-0000-0000-000000000032', 'grace@t', '{}', '{}'),
  ('00000000-0000-0000-0000-000000000033', 'bitti@t', '{}', '{}'),
  ('00000000-0000-0000-0000-000000000034', 'retry@t', '{}', '{}'),
  ('00000000-0000-0000-0000-000000000035', 'gecmis@t', '{}', '{}'),
  ('00000000-0000-0000-0000-000000000036', 'hediye@t', '{"premium": true}', '{}'),
  ('00000000-0000-0000-0000-000000000037', 'kendi@t', '{}', '{"premium": true}'),
  ('00000000-0000-0000-0000-000000000038', 'yok@t', '{}', '{}'),
  ('00000000-0000-0000-0000-000000000039', 'sandbox@t', '{}', '{}');

insert into subscriptions (user_id, store, original_transaction_id, product_id, status, expires_at, auto_renew, environment) values
  ('00000000-0000-0000-0000-000000000031', 'app_store', '1001', 'premium_yearly', 'active', now() + interval '7 days', true, 'Production'),
  ('00000000-0000-0000-0000-000000000032', 'play_store', 'tok-grace', 'premium_monthly', 'grace', now() + interval '1 day', true, 'Production'),
  ('00000000-0000-0000-0000-000000000033', 'app_store', '1003', 'premium_monthly', 'expired', now() - interval '1 day', false, 'Production'),
  ('00000000-0000-0000-0000-000000000034', 'app_store', '1004', 'premium_monthly', 'billing_retry', now() + interval '1 day', true, 'Production'),
  ('00000000-0000-0000-0000-000000000035', 'app_store', '1005', 'premium_monthly', 'active', now() - interval '1 minute', true, 'Production'),
  ('00000000-0000-0000-0000-000000000039', 'app_store', '1009', 'premium_monthly', 'active', now() + interval '1 day', true, 'Sandbox');

create function pg_temp.as_user(n int) returns void language sql as $$
  select set_config('role', 'authenticated', true),
         set_config('request.jwt.claims',
           json_build_object('sub', '00000000-0000-0000-0000-0000000000'
             || lpad(n::text, 2, '0'), 'role', 'authenticated')::text, true);
$$;
create function pg_temp.as_admin() returns void language sql as $$
  select set_config('role', 'postgres', true);
$$;

-- is_premium
select ok(is_premium('00000000-0000-0000-0000-000000000031'), 'active, not expired: premium');
select ok(is_premium('00000000-0000-0000-0000-000000000032'), 'grace: premium');
select ok(not is_premium('00000000-0000-0000-0000-000000000033'), 'expired: not premium');
select ok(not is_premium('00000000-0000-0000-0000-000000000034'), 'billing_retry: not premium');
select ok(not is_premium('00000000-0000-0000-0000-000000000035'), 'active past expires_at: not premium');
select ok(is_premium('00000000-0000-0000-0000-000000000036'), 'service-role app metadata grants premium');
select ok(not is_premium('00000000-0000-0000-0000-000000000037'), 'self-written user metadata does not');
select ok(not is_premium('00000000-0000-0000-0000-000000000038'), 'no subscription: not premium');
select ok(not is_premium('00000000-0000-0000-0000-000000000039'),
  'Sandbox row cannot grant in default Production deployment');

select throws_ok(
  $$ insert into subscriptions (user_id, store, original_transaction_id, product_id, status)
     values ('00000000-0000-0000-0000-000000000038', 'web', 'x', 'premium_monthly', 'active') $$,
  '23514', null, 'store is app_store or play_store');

-- A signed-in user reads only their own row and cannot write.
select pg_temp.as_user(31);
select is((select count(*)::int from subscriptions), 1, 'user sees only their own row');
select is((select original_transaction_id from subscriptions), '1001', 'and it is theirs');
select throws_ok(
  $$ insert into subscriptions (user_id, original_transaction_id, product_id, status)
     values ('00000000-0000-0000-0000-000000000031', '9999', 'premium_yearly', 'active') $$,
  '42501', null, 'user cannot insert');
select throws_ok(
  $$ update subscriptions set status = 'active' where original_transaction_id = '1001' $$,
  '42501', null, 'user cannot update');
select throws_ok(
  $$ delete from subscriptions where original_transaction_id = '1001' $$,
  '42501', null, 'user cannot delete');
select throws_ok(
  $$ select is_premium('00000000-0000-0000-0000-000000000032') $$,
  '42501', null, 'user cannot query another account through is_premium');
select is(my_entitlement()->>'isPremium', 'true', 'my_entitlement: premium');
select is(my_entitlement()->>'productId', 'premium_yearly', 'my_entitlement: product');
select is(my_entitlement()->>'store', 'app_store', 'my_entitlement: store');

select pg_temp.as_user(38);
select is(my_entitlement(),
  '{"isPremium": false, "productId": null, "status": null, "expiresAt": null, "autoRenew": null, "environment": null, "store": null}'::jsonb,
  'my_entitlement without a subscription');
select pg_temp.as_user(33);
select is(my_entitlement()->>'status', 'expired', 'expired row is reported, not premium');

-- Deployment environment is service-only and fail-closed. A dedicated test
-- project can opt into Sandbox, which simultaneously disables Production.
select pg_temp.as_admin();
set local role service_role;
select ok(_subscription_environment_allowed('Production'),
  'Production is the migration default');
select ok(not _subscription_environment_allowed('Sandbox'),
  'Sandbox is not enabled by default');
select lives_ok(
  $$ update subscription_runtime_config set allowed_environment = 'Sandbox'
      where singleton $$,
  'service role can explicitly configure a dedicated Sandbox project');
select ok(is_premium('00000000-0000-0000-0000-000000000039'),
  'Sandbox row grants only after explicit Sandbox configuration');
select ok(not is_premium('00000000-0000-0000-0000-000000000031'),
  'Production row does not grant in Sandbox deployment');
update subscription_runtime_config set allowed_environment = 'Production'
 where singleton;

-- A Play void/refund is permanent across restore attempts.
select pg_temp.as_admin();
set local role service_role;
select ok(not _play_purchase_voided('tok-grace'), 'token starts without tombstone');
select is(_void_play_purchase('tok-grace'), 1, 'void tombstones and revokes current row');
select ok(_play_purchase_voided('tok-grace'), 'void tombstone is queryable by service');
select is((select status from subscriptions where original_transaction_id = 'tok-grace'),
  'revoked', 'voided Play row is revoked');
select is((select auto_renew from subscriptions where original_transaction_id = 'tok-grace'),
  false, 'voided Play row cannot auto-renew');
update subscriptions set status = 'active', auto_renew = true
 where original_transaction_id = 'tok-grace';
select is((select status from subscriptions where original_transaction_id = 'tok-grace'),
  'revoked', 'restore upsert trigger cannot resurrect a voided token');

-- anon reaches neither the table nor the functions.
select pg_temp.as_admin();
set local role anon;
select throws_ok($$ select count(*) from subscriptions $$, '42501', null, 'anon cannot read');
select throws_ok($$ select my_entitlement() $$, '42501', null, 'anon cannot call my_entitlement');
select throws_ok($$ select is_premium('00000000-0000-0000-0000-000000000031') $$,
  '42501', null, 'anon cannot call is_premium');

-- Account deletion takes the subscription row with the user (cascade); the
-- store subscription can then be claimed again by a new account.
select pg_temp.as_admin();
set local role service_role;
select lives_ok($$ select _delete_account('00000000-0000-0000-0000-000000000031') $$,
  'subscriber deletes their account');
select pg_temp.as_admin();
select is((select count(*)::int from subscriptions where original_transaction_id = '1001'), 0,
  'their subscription row is gone');

select * from finish();
rollback;
