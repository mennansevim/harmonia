-- Account deletion (App Store 5.1.1(v), ADR-041). Called only by the
-- `account` Edge Function after it has removed the person's files from the
-- choir's Drive; the function checks the caller's token first.
--
-- A conductor deletes their choir first: a choir has one conductor and no
-- hand-over, and deleting it here would erase everyone else's work.
-- Feedback the person wrote (section leader notes) goes with them; their own
-- memberships, requests, takes, media rows and feedback on their takes go by
-- cascade.

create function _delete_account(u uuid) returns void
language plpgsql security definer set search_path = public, auth as $$
begin
  if exists (select 1 from choirs where conductor_id = u) then
    raise exception 'conducts a choir';
  end if;
  delete from feedback where author_id = u;
  delete from auth.users where id = u;
  if not found then raise exception 'no such user'; end if;
end $$;

revoke execute on function _delete_account from public, anon, authenticated;
grant execute on function _delete_account to service_role;
