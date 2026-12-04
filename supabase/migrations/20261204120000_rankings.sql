-- RANK-01 (user request 2026-12-04): rankings, the daily challenge and
-- friends.
--
-- Opt-in only: a learner joins with a nickname they choose; nothing else
-- about them is ever shown (no e-mail, name, voice or recording). A score
-- is accuracy (correct/total) and summed answer time, computed on the
-- device from a finished touch round (lib/domain/ranking); the server only
-- checks that it is plausible. Exercise boards (`ex:<exercise>:<version>`)
-- keep each learner's best; daily boards (`daily:<YYYY-MM-DD>:<tier>:v<n>`)
-- keep the first attempt. Order: accuracy, then less answer time, then the
-- earlier submit (the same as compareAttempts in ranked_attempt.dart).
--
-- Others' rows are never selectable: every read goes through rank_board /
-- rank_week, which return a nickname and a score only, and only to a
-- learner who joined (reciprocity, like the choir league). Minors take part
-- only through the parental-consent gate (account_consent_ok). Leaving
-- deletes every row; account deletion cascades (auth.users).
--
-- Not deployed: applying this to the remote project is a separate,
-- explicit step (AGENTS.md).

create table rank_profiles (
  user_id      uuid primary key references auth.users (id) on delete cascade,
  nickname     text not null,
  nickname_key text not null unique,
  friend_code  text not null unique check (friend_code ~ '^[A-HJ-NP-Z2-9]{8}$'),
  created_at   timestamptz not null default now()
);

create table rank_scores (
  user_id      uuid not null references auth.users (id) on delete cascade,
  board        text not null check (board ~ '^(ex|daily):[a-z0-9:._-]{1,100}$'),
  correct      smallint not null,
  total        smallint not null,
  answer_ms    int not null,
  submitted_at timestamptz not null default now(),
  primary key (user_id, board),
  check (total between 1 and 50 and correct between 0 and total),
  check (answer_ms between 0 and 3600000)
);
create index rank_scores_board on rank_scores (board);

create table rank_weeks (
  user_id    uuid not null references auth.users (id) on delete cascade,
  week_start date not null check (extract(isodow from week_start) = 1),
  xp         int not null check (xp between 0 and 100000),
  updated_at timestamptz not null default now(),
  primary key (user_id, week_start)
);

-- Friendship is mutual: adding someone's code (which they shared) links
-- both ways; removing unlinks both ways.
create table rank_friends (
  user_id    uuid not null references auth.users (id) on delete cascade,
  friend_id  uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, friend_id),
  check (user_id <> friend_id)
);

alter table rank_profiles enable row level security;
alter table rank_scores enable row level security;
alter table rank_weeks enable row level security;
alter table rank_friends enable row level security;
revoke all on rank_profiles, rank_scores, rank_weeks, rank_friends
  from public, anon, authenticated;

-- The signed-in learner, once their account may take part.
create function _rank_ready() returns uuid
language plpgsql stable security definer set search_path = public as $$
declare
  me uuid := auth.uid();
begin
  if me is null then raise exception 'not_signed_in'; end if;
  if not account_consent_ok(me) then raise exception 'consent_required'; end if;
  return me;
end $$;

-- ... and has joined.
create function _rank_joined() returns uuid
language plpgsql stable security definer set search_path = public as $$
declare
  me uuid := _rank_ready();
begin
  if not exists (select 1 from rank_profiles where user_id = me) then
    raise exception 'not_joined';
  end if;
  return me;
end $$;

create function rank_me() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('nickname', p.nickname, 'friendCode', p.friend_code)
    from rank_profiles p where p.user_id = auth.uid();
$$;

-- 3–20 characters, no control characters, no '@' (no e-mail addresses),
-- no markup, not starting or ending with a space. Joining again renames.
create function rank_join(nick text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare
  me uuid := _rank_ready();
  n text := btrim(coalesce(nick, ''));
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  code text;
  b bytea;
begin
  if char_length(n) not between 3 and 20
     or n ~ '[[:cntrl:]@<>/\\{}]'
     or n ~ '\s\s' then
    raise exception 'nickname_invalid';
  end if;
  if exists (select 1 from rank_profiles
              where nickname_key = lower(n) and user_id <> me) then
    raise exception 'nickname_taken';
  end if;
  if exists (select 1 from rank_profiles where user_id = me) then
    update rank_profiles set nickname = n, nickname_key = lower(n)
     where user_id = me;
  else
    loop
      b := gen_random_bytes(8);
      code := '';
      for i in 0..7 loop
        code := code || substr(alphabet, (get_byte(b, i) % 32) + 1, 1);
      end loop;
      exit when not exists (select 1 from rank_profiles where friend_code = code);
    end loop;
    insert into rank_profiles (user_id, nickname, nickname_key, friend_code)
      values (me, n, lower(n), code);
  end if;
  return rank_me();
exception when unique_violation then
  raise exception 'nickname_taken';
end $$;

-- Takes everything back. Allowed without the consent gate: a learner can
-- always leave.
create function rank_leave() returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
begin
  if me is null then raise exception 'not_signed_in'; end if;
  delete from rank_scores where user_id = me;
  delete from rank_weeks where user_id = me;
  delete from rank_friends where user_id = me or friend_id = me;
  delete from rank_profiles where user_id = me;
end $$;

-- At least 300 ms of answer time per item: a faster round was not answered
-- by a person listening. A daily board is open the day before to the day
-- after its date (time zones), and keeps the first attempt.
create function rank_submit(b text, c int, t int, ms int) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := _rank_joined();
  d date;
begin
  if b is null or b !~ '^(ex|daily):[a-z0-9:._-]{1,100}$'
     or t is null or t not between 1 and 50
     or c is null or c not between 0 and t
     or ms is null or ms < t * 300 or ms > 3600000 then
    raise exception 'implausible';
  end if;
  if b like 'daily:%' then
    d := substring(b from '^daily:(\d{4}-\d{2}-\d{2}):')::date;
    if d is null or abs(d - (now() at time zone 'utc')::date) > 1 then
      raise exception 'out_of_window';
    end if;
    insert into rank_scores (user_id, board, correct, total, answer_ms)
      values (me, b, c, t, ms)
    on conflict (user_id, board) do nothing;
  else
    insert into rank_scores (user_id, board, correct, total, answer_ms)
      values (me, b, c, t, ms)
    on conflict (user_id, board) do update
      set correct = excluded.correct, total = excluded.total,
          answer_ms = excluded.answer_ms, submitted_at = now()
      where excluded.correct::numeric / excluded.total
              > rank_scores.correct::numeric / rank_scores.total
         or (excluded.correct::numeric / excluded.total
               = rank_scores.correct::numeric / rank_scores.total
             and excluded.answer_ms < rank_scores.answer_ms);
  end if;
end $$;

create function _rank_is_friend(me uuid, other uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from rank_friends
                  where user_id = me and friend_id = other);
$$;

-- {count, myRank, top: [{rank, nickname, correct, total, answerMs, me,
-- friend}]}: the first top_n rows plus the learner's own row.
create function rank_board(b text, friends_only boolean default false,
                           top_n int default 10) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  me uuid := _rank_joined();
  n int := least(greatest(coalesce(top_n, 10), 1), 50);
begin
  return (
    with pool as (
      select s.user_id, s.correct, s.total, s.answer_ms, s.submitted_at,
             p.nickname
        from rank_scores s join rank_profiles p using (user_id)
       where s.board = b
         and (not friends_only or s.user_id = me
              or _rank_is_friend(me, s.user_id))
    ), ranked as (
      select pool.*, row_number() over (
               order by correct::numeric / total desc, answer_ms,
                        submitted_at, user_id) as rnk
        from pool
    )
    select jsonb_build_object(
      'count', (select count(*) from ranked),
      'myRank', (select rnk from ranked where user_id = me),
      'top', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'rank', rnk, 'nickname', nickname, 'correct', correct,
                 'total', total, 'answerMs', answer_ms,
                 'me', user_id = me,
                 'friend', _rank_is_friend(me, user_id)) order by rnk)
          from ranked where rnk <= n or user_id = me), '[]'::jsonb))
  );
end $$;

-- This week or last week only (a local Monday may be a day ahead of UTC).
create function rank_report_week(w date, x int) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := _rank_joined();
begin
  if w is null or extract(isodow from w) <> 1
     or w > (now() at time zone 'utc')::date + 1
     or w < (now() at time zone 'utc')::date - 13 then
    raise exception 'out_of_window';
  end if;
  if x is null or x not between 0 and 100000 then
    raise exception 'implausible';
  end if;
  insert into rank_weeks (user_id, week_start, xp) values (me, w, x)
  on conflict (user_id, week_start) do update
    set xp = excluded.xp, updated_at = now();
end $$;

-- {count, myRank, top: [{rank, nickname, xp, me, friend}]}
create function rank_week(w date, friends_only boolean default false,
                          top_n int default 10) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  me uuid := _rank_joined();
  n int := least(greatest(coalesce(top_n, 10), 1), 50);
begin
  return (
    with pool as (
      select k.user_id, k.xp, k.updated_at, p.nickname
        from rank_weeks k join rank_profiles p using (user_id)
       where k.week_start = w
         and (not friends_only or k.user_id = me
              or _rank_is_friend(me, k.user_id))
    ), ranked as (
      select pool.*, row_number() over (
               order by xp desc, updated_at, user_id) as rnk
        from pool
    )
    select jsonb_build_object(
      'count', (select count(*) from ranked),
      'myRank', (select rnk from ranked where user_id = me),
      'top', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'rank', rnk, 'nickname', nickname, 'xp', xp,
                 'me', user_id = me,
                 'friend', _rank_is_friend(me, user_id)) order by rnk)
          from ranked where rnk <= n or user_id = me), '[]'::jsonb))
  );
end $$;

create function rank_add_friend(code text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  me uuid := _rank_joined();
  other rank_profiles;
begin
  select * into other from rank_profiles
   where friend_code = upper(btrim(coalesce(code, '')));
  if other.user_id is null then raise exception 'code_unknown'; end if;
  if other.user_id = me then raise exception 'own_code'; end if;
  insert into rank_friends (user_id, friend_id) values (me, other.user_id)
    on conflict do nothing;
  insert into rank_friends (user_id, friend_id) values (other.user_id, me)
    on conflict do nothing;
  return jsonb_build_object('nickname', other.nickname,
                            'friendCode', other.friend_code);
end $$;

create function rank_remove_friend(code text) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  other uuid;
begin
  if me is null then raise exception 'not_signed_in'; end if;
  select user_id into other from rank_profiles
   where friend_code = upper(btrim(coalesce(code, '')));
  if other is null then return; end if;
  delete from rank_friends
   where (user_id = me and friend_id = other)
      or (user_id = other and friend_id = me);
end $$;

create function rank_friend_list() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'nickname', p.nickname, 'friendCode', p.friend_code)
           order by p.nickname_key), '[]'::jsonb)
    from rank_friends f join rank_profiles p on p.user_id = f.friend_id
   where f.user_id = auth.uid();
$$;

revoke execute on function _rank_ready, _rank_joined, _rank_is_friend,
  rank_me, rank_join, rank_leave, rank_submit, rank_board, rank_report_week,
  rank_week, rank_add_friend, rank_remove_friend, rank_friend_list
  from public, anon, authenticated;
grant execute on function rank_me, rank_join, rank_leave, rank_submit,
  rank_board, rank_report_week, rank_week, rank_add_friend,
  rank_remove_friend, rank_friend_list
  to authenticated;
