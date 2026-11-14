-- CHOIR-C1: rehearsals and concerts are choir items the conductor writes.
-- A new enum value cannot be used in the transaction that adds it, so the
-- tables and functions that use it are in the next migration.
alter type item_kind add value if not exists 'event';
