-- CONSENT-01 (user decision 2026-11-16): parental consent for minors.
--
-- At account creation the person declares a birth year. Age is the plain
-- difference current year − birth year (UTC), computed live:
--   < 13   no account: declare_birth_year raises, nothing is stored
--   13–17  account features (create/join choir, Premium purchase) wait until a
--          parent confirms through an e-mail link (parent-consent function)
--   18+    no consent needed (a minor who turns 18 is let through)
-- Account-less practice is not affected.
--
-- This is a self-declaration plus a check that someone with access to the
-- given e-mail address clicked "confirm". It is NOT identity or age
-- verification; KVKK/legal review is pending (PARENTAL_CONSENT.md).
--
-- Privacy: the parent's address is needed only while sending; only its masked
-- form (p***@g***.com) is kept for the child's screen. The link token is
-- stored as a SHA-256 hash, never raw. The row goes with the account
-- (_delete_account deletes auth.users → cascade).
--
-- Birth year is immutable for the user once set (only the service role may
-- change it), so a minor cannot flip to 18+ after a refusal.

create table public.account_age (
  user_id             uuid        primary key references auth.users (id) on delete cascade,
  birth_year          int         not null check (birth_year between 1900 and 2200),
  -- Stored state of the consent flow; 18+ is decided live, not from this.
  status              text        not null check (status in (
                                    'not_required', 'pending', 'confirmed', 'revoked')),
  consent_version     text,
  parent_email_masked text,
  token_hash          text        unique,
  requested_at        timestamptz,
  expires_at          timestamptz,
  confirmed_at        timestamptz,
  sends_day           date,
  sends_today         int         not null default 0 check (sends_today >= 0),
  last_sent_at        timestamptz,
  created_at          timestamptz not null default now()
);

alter table public.account_age enable row level security;
create policy account_age_self_read on public.account_age
  for select to authenticated using ((select auth.uid()) = user_id);
revoke all on table public.account_age from public, anon, authenticated;
grant select on table public.account_age to authenticated;
grant all on table public.account_age to service_role;

-- Cross-account abuse guard. recipient_key is an HMAC-SHA256 produced by the
-- Edge Function with CONSENT_RATE_LIMIT_SECRET, not a plain e-mail hash.
create table public.consent_recipient_limit (
  recipient_key text        primary key check (length(recipient_key) = 64),
  sends_day    date,
  sends_today  int         not null default 0 check (sends_today >= 0),
  last_sent_at timestamptz
);
alter table public.consent_recipient_limit enable row level security;
revoke all on table public.consent_recipient_limit from public, anon, authenticated;
grant all on table public.consent_recipient_limit to service_role;

-- Age in whole years by calendar year; the same rule as consent_core.ts
-- ageFromBirthYear (boundary cases tested on both sides).
create function public._age_of(y int) returns int
language sql stable set search_path = public as $$
  select extract(year from (now() at time zone 'utc'))::int - y;
$$;

create function public.account_consent_ok(u uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(
    (select _age_of(a.birth_year) >= 18 or a.status = 'confirmed'
       from account_age a where a.user_id = u),
    false);
$$;

create function public.my_account_consent() returns jsonb
language sql stable security definer set search_path = public as $$
  select case
    when a.user_id is null then jsonb_build_object(
      'ageBand', null, 'birthYear', null, 'status', 'undeclared',
      'consentRequired', true, 'parentEmailMasked', null,
      'requestedAt', null, 'expiresAt', null, 'lastSentAt', null)
    else jsonb_build_object(
      'ageBand', case when _age_of(a.birth_year) >= 18 then 'adult' else 'minor' end,
      'birthYear', a.birth_year,
      'status', case when _age_of(a.birth_year) >= 18 and a.status <> 'confirmed'
                     then 'not_required' else a.status end,
      'consentRequired', not account_consent_ok(a.user_id),
      'parentEmailMasked', a.parent_email_masked,
      'requestedAt', a.requested_at,
      'expiresAt', a.expires_at,
      'lastSentAt', a.last_sent_at)
  end
  from (select (select auth.uid()) as uid) me
  left join account_age a on a.user_id = me.uid;
$$;

-- Errors (message text): not signed in | birth_year_invalid |
-- under_minimum_age | birth_year_already_set. Same year again is a no-op.
create function public.declare_birth_year(y int) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  existing int;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  if y is null or y < 1900 or _age_of(y) < 0 then
    raise exception 'birth_year_invalid';
  end if;
  select birth_year into existing from account_age where user_id = auth.uid();
  if found then
    if existing <> y then raise exception 'birth_year_already_set'; end if;
    return my_account_consent();
  end if;
  if _age_of(y) < 13 then raise exception 'under_minimum_age'; end if;
  insert into account_age (user_id, birth_year, status)
    values (auth.uid(), y,
            case when _age_of(y) >= 18 then 'not_required' else 'pending' end);
  return my_account_consent();
end $$;

-- Service role (parent-consent function): record a new link before sending.
-- Rate limit is enforced here under a row lock: at most max_per_day sends per
-- UTC day and cooldown_s seconds between sends. A new send replaces the old
-- token. Result: ok | undeclared | not_required | already_confirmed |
-- revoked | cooldown | daily_limit.
create function public._consent_record_send(
  u uuid, hash text, recipient_key_arg text, masked text, version text, ttl interval,
  max_per_day int, max_per_recipient_day int, cooldown_s int)
returns text
language plpgsql security definer set search_path = public as $$
declare
  a account_age;
  r consent_recipient_limit;
  today date := (now() at time zone 'utc')::date;
begin
  select * into a from account_age where user_id = u for update;
  if not found then return 'undeclared'; end if;
  if _age_of(a.birth_year) >= 18 then return 'not_required'; end if;
  if a.status = 'confirmed' then return 'already_confirmed'; end if;
  -- A revoked consent is reopened only by the service role (support).
  if a.status = 'revoked' then return 'revoked'; end if;
  if a.last_sent_at is not null
     and a.last_sent_at > now() - make_interval(secs => cooldown_s) then
    return 'cooldown';
  end if;
  if a.sends_day = today and a.sends_today >= max_per_day then
    return 'daily_limit';
  end if;
  -- Daily-derived HMAC keys are unlinkable across days. Keep only a small
  -- operational window; this cleanup runs opportunistically on new sends.
  delete from consent_recipient_limit
   where sends_day is not null and sends_day < today - 2;
  insert into consent_recipient_limit (recipient_key)
    values (recipient_key_arg) on conflict do nothing;
  select * into r from consent_recipient_limit
   where consent_recipient_limit.recipient_key = recipient_key_arg
   for update;
  if r.last_sent_at is not null
     and r.last_sent_at > now() - make_interval(secs => cooldown_s) then
    return 'recipient_cooldown';
  end if;
  if r.sends_day = today and r.sends_today >= max_per_recipient_day then
    return 'recipient_daily_limit';
  end if;
  update consent_recipient_limit set
    sends_today = case when sends_day = today then sends_today + 1 else 1 end,
    sends_day = today,
    last_sent_at = now()
  where consent_recipient_limit.recipient_key = recipient_key_arg;
  update account_age set
    status = 'pending',
    token_hash = hash,
    parent_email_masked = masked,
    consent_version = version,
    requested_at = now(),
    expires_at = now() + ttl,
    sends_today = case when sends_day = today then sends_today + 1 else 1 end,
    sends_day = today,
    last_sent_at = now()
  where user_id = u;
  return 'ok';
end $$;

-- State of a link for the confirm page: pending | confirmed | expired |
-- revoked | invalid. Says nothing about the child.
create function public._consent_lookup(hash text)
returns table (state text, expires_at timestamptz)
language sql stable security definer set search_path = public as $$
  select coalesce(
           (select case
              when a.status = 'confirmed' then 'confirmed'
              when a.status = 'revoked' then 'revoked'
              when a.expires_at is null or a.expires_at <= now() then 'expired'
              else 'pending' end
              from account_age a where a.token_hash = hash),
           'invalid'),
         (select a.expires_at from account_age a where a.token_hash = hash);
$$;

-- Confirm by link. Idempotent: confirmed | already_confirmed | expired |
-- revoked | invalid.
create function public._consent_confirm(hash text) returns text
language plpgsql security definer set search_path = public as $$
declare
  a account_age;
begin
  update account_age set status = 'confirmed', confirmed_at = now()
   where token_hash = hash and status = 'pending' and expires_at > now();
  if found then return 'confirmed'; end if;
  select * into a from account_age where token_hash = hash;
  if not found then return 'invalid'; end if;
  if a.status = 'confirmed' then return 'already_confirmed'; end if;
  if a.status = 'revoked' then return 'revoked'; end if;
  return 'expired';
end $$;

revoke execute on function public._age_of(int) from public, anon, authenticated;
revoke execute on function public.account_consent_ok(uuid) from public, anon, authenticated;
revoke execute on function public._consent_record_send(uuid, text, text, text, text, interval, int, int, int)
  from public, anon, authenticated;
revoke execute on function public._consent_lookup(text) from public, anon, authenticated;
revoke execute on function public._consent_confirm(text) from public, anon, authenticated;
revoke execute on function public.declare_birth_year(int) from public, anon;
revoke execute on function public.my_account_consent() from public, anon;
grant execute on function public._age_of(int) to service_role;
grant execute on function public.account_consent_ok(uuid) to service_role;
grant execute on function public._consent_record_send(uuid, text, text, text, text, interval, int, int, int)
  to service_role;
grant execute on function public._consent_lookup(text) to service_role;
grant execute on function public._consent_confirm(text) to service_role;
grant execute on function public.declare_birth_year(int) to authenticated, service_role;
grant execute on function public.my_account_consent() to authenticated, service_role;

-- ------------------------------------------------ choir: create and join wait
-- Same bodies as 20261110120000_choir_core.sql plus the consent check right
-- after the sign-in check. Existing memberships are not touched.

create or replace function create_choir(choir_name text, conductor_name text) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  new_id uuid;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  if not account_consent_ok(auth.uid()) then
    raise exception 'parental_consent_required';
  end if;
  insert into choirs (name, conductor_id) values (trim(choir_name), auth.uid())
    returning id into new_id;
  insert into members (choir_id, user_id, display_name, role)
    values (new_id, auth.uid(), trim(conductor_name), 'conductor');
  return new_id;
end $$;

create or replace function request_join(invite_code text, name text, wanted choir_part default null)
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  inv invites;
  req_id uuid;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  if not account_consent_ok(auth.uid()) then
    raise exception 'parental_consent_required';
  end if;
  select * into inv from invites where code = upper(invite_code) for update;
  if not found or inv.revoked or inv.expires_at <= now()
     or (inv.max_uses is not null and inv.uses >= inv.max_uses) then
    raise exception 'invite not valid';
  end if;
  if exists (select 1 from members where choir_id = inv.choir_id and user_id = auth.uid()) then
    raise exception 'already a member';
  end if;
  select id into req_id from join_requests
   where choir_id = inv.choir_id and user_id = auth.uid() and status = 'pending';
  if req_id is not null then return req_id; end if;
  update invites set uses = uses + 1 where code = inv.code;
  insert into join_requests (choir_id, user_id, display_name, wanted_part)
    values (inv.choir_id, auth.uid(), trim(name), wanted) returning id into req_id;
  return req_id;
end $$;

comment on table public.account_age is
  'Self-declared birth year and parental e-mail consent state (CONSENT-01). Written only by declare_birth_year and service-role helpers; users read their own row.';
