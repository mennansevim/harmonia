-- DUEL-01 (user request 2026-12-06): a turn-based melody duel between two
-- friends, scores only.
--
-- A learner sings one echo melody (lib/trainer/koro/melody_echo_levels.dart)
-- placed in their own range, then challenges a friend (a rank_friends row,
-- both joined) with the same melody id and content version. The friend
-- sings it in their own range. Each side's first measured take is its score:
-- notes sung right over the steps of the alignment (wrong octave, missing
-- and extra notes count against it). No audio, no pitch track, nothing but
-- two small integers per side ever leaves the device.
--
-- A duel score is a microphone indicator, never verified on a device: it is
-- kept apart from rank_scores (touch rounds only), is never on a board and
-- is visible only to the two learners of the duel. It changes no level,
-- rubric, XP or mastery.
--
-- Rows are read and written only through the duel_* functions below. A
-- duel is open for 7 days. Leaving the rankings or removing the friend
-- deletes the duels; account deletion cascades.
--
-- Not deployed: applying this to the remote project is a separate,
-- explicit step (AGENTS.md). The client stays off until then
-- (--dart-define=DUEL_SERVER=true turns it on).

create table melody_duels (
  id               uuid primary key default gen_random_uuid(),
  challenger_id    uuid not null references auth.users (id) on delete cascade,
  opponent_id      uuid not null references auth.users (id) on delete cascade,
  melody_id        text not null check (melody_id ~ '^[a-z0-9._-]{1,40}$'),
  content_version  text not null check (content_version ~ '^[a-z0-9._-]{1,20}$'),
  challenger_right smallint not null,
  challenger_steps smallint not null,
  opponent_right   smallint,
  opponent_steps   smallint,
  created_at       timestamptz not null default now(),
  expires_at       timestamptz not null default now() + interval '7 days',
  answered_at      timestamptz,
  check (challenger_id <> opponent_id),
  check (challenger_steps between 1 and 30
         and challenger_right between 0 and challenger_steps),
  check ((opponent_right is null) = (opponent_steps is null)
         and (opponent_right is null) = (answered_at is null)),
  check (opponent_steps is null or (opponent_steps between 1 and 30
         and opponent_right between 0 and opponent_steps))
);
create index melody_duels_challenger on melody_duels (challenger_id);
create index melody_duels_opponent on melody_duels (opponent_id);

alter table melody_duels enable row level security;
revoke all on melody_duels from public, anon, authenticated;

-- At most 3 open duels sent to the same friend and 20 created a day.
create function duel_create(code text, melody text, version text,
                            r int, s int) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  me uuid := _rank_joined();
  other uuid;
  new_id uuid;
begin
  select user_id into other from rank_profiles
   where friend_code = upper(btrim(coalesce(code, '')));
  if other is null then raise exception 'code_unknown'; end if;
  if not _rank_is_friend(me, other) then raise exception 'not_friends'; end if;
  if melody is null or melody !~ '^[a-z0-9._-]{1,40}$'
     or version is null or version !~ '^[a-z0-9._-]{1,20}$'
     or s is null or s not between 1 and 30
     or r is null or r not between 0 and s then
    raise exception 'implausible';
  end if;
  if (select count(*) from melody_duels
       where challenger_id = me and opponent_id = other
         and answered_at is null and expires_at > now()) >= 3
     or (select count(*) from melody_duels
          where challenger_id = me
            and created_at > now() - interval '1 day') >= 20 then
    raise exception 'too_many';
  end if;
  insert into melody_duels (challenger_id, opponent_id, melody_id,
                            content_version, challenger_right,
                            challenger_steps)
    values (me, other, melody, version, r, s)
    returning id into new_id;
  return new_id;
end $$;

-- The opponent's one take, while the duel is open.
create function duel_answer(duel uuid, r int, s int) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := _rank_joined();
  d melody_duels;
begin
  select * into d from melody_duels where id = duel for update;
  if d.id is null or d.opponent_id <> me then raise exception 'duel_closed'; end if;
  if d.answered_at is not null or d.expires_at <= now() then
    raise exception 'duel_closed';
  end if;
  if s is null or s not between 1 and 30
     or r is null or r not between 0 and s then
    raise exception 'implausible';
  end if;
  update melody_duels
     set opponent_right = r, opponent_steps = s, answered_at = now()
   where id = duel;
end $$;

-- The opponent turns an open duel down; it is deleted.
create function duel_decline(duel uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
begin
  if me is null then raise exception 'not_signed_in'; end if;
  delete from melody_duels
   where id = duel and opponent_id = me and answered_at is null;
end $$;

-- The learner's duels of the last 30 days, newest first:
-- [{id, role, nickname, melodyId, contentVersion, createdAt, expiresAt,
--   answeredAt, mineRight, mineSteps, theirsRight, theirsSteps}]
create function duel_list() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  me uuid := _rank_joined();
begin
  return coalesce((
    select jsonb_agg(row order by created desc)
      from (
        select d.created_at as created, jsonb_build_object(
                 'id', d.id,
                 'role', case when d.challenger_id = me
                              then 'challenger' else 'opponent' end,
                 'nickname', p.nickname,
                 'melodyId', d.melody_id,
                 'contentVersion', d.content_version,
                 'createdAt', d.created_at,
                 'expiresAt', d.expires_at,
                 'answeredAt', d.answered_at,
                 'mineRight', case when d.challenger_id = me
                                   then d.challenger_right
                                   else d.opponent_right end,
                 'mineSteps', case when d.challenger_id = me
                                   then d.challenger_steps
                                   else d.opponent_steps end,
                 'theirsRight', case when d.challenger_id = me
                                     then d.opponent_right
                                     else d.challenger_right end,
                 'theirsSteps', case when d.challenger_id = me
                                     then d.opponent_steps
                                     else d.challenger_steps end) as row
          from melody_duels d
          join rank_profiles p
            on p.user_id = case when d.challenger_id = me
                                then d.opponent_id else d.challenger_id end
         where (d.challenger_id = me or d.opponent_id = me)
           and d.created_at > now() - interval '30 days'
      ) x), '[]'::jsonb);
end $$;

-- Leaving the rankings and removing a friend take the duels with them.
create or replace function rank_leave() returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
begin
  if me is null then raise exception 'not_signed_in'; end if;
  delete from melody_duels where challenger_id = me or opponent_id = me;
  delete from rank_scores where user_id = me;
  delete from rank_weeks where user_id = me;
  delete from rank_friends where user_id = me or friend_id = me;
  delete from rank_profiles where user_id = me;
end $$;

create or replace function rank_remove_friend(code text) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  other uuid;
begin
  if me is null then raise exception 'not_signed_in'; end if;
  select user_id into other from rank_profiles
   where friend_code = upper(btrim(coalesce(code, '')));
  if other is null then return; end if;
  delete from melody_duels
   where (challenger_id = me and opponent_id = other)
      or (challenger_id = other and opponent_id = me);
  delete from rank_friends
   where (user_id = me and friend_id = other)
      or (user_id = other and friend_id = me);
end $$;

revoke execute on function duel_create, duel_answer, duel_decline, duel_list
  from public, anon, authenticated;
grant execute on function duel_create, duel_answer, duel_decline, duel_list
  to authenticated;
