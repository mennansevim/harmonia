-- The choir's Google refresh token lives in Vault (choir_drive.token_secret_id).
-- Deleting a choir cascades to choir_drive but left the Vault secret behind,
-- so a deleted choir's Drive access stayed on the server. Remove it with the
-- row, and clear any already orphaned (found on the remote test, 2026-11-11).

create function _drop_drive_secret() returns trigger
language plpgsql security definer set search_path = public, vault as $$
begin
  delete from vault.secrets where id = old.token_secret_id;
  return old;
end $$;

revoke execute on function _drop_drive_secret from public, anon, authenticated;

create trigger choir_drive_drop_secret
  after delete on choir_drive
  for each row execute function _drop_drive_secret();

delete from vault.secrets s
 where s.name like 'drive-%'
   and not exists (select 1 from choir_drive d where d.token_secret_id = s.id);
