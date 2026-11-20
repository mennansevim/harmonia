-- STRAT-03 Faz 6: the festival guide's entries.
--
-- Public reading (signed in or not) of published rows only; nobody writes
-- through the API: entries are added by the project team in the dashboard
-- or a reviewed migration, each with how and when it was last checked.
-- Summaries are our own words; the official page decides.

create table festivals (
  id text primary key check (length(id) between 1 and 80),
  name text not null check (length(trim(name)) between 1 and 160),
  city text not null check (length(city) <= 80),
  country_code text not null check (country_code ~ '^[A-Z]{2}$'),
  region text not null
    check (region in ('turkey', 'europe', 'northAmerica', 'asia', 'other')),
  kind text not null check (kind in ('festival', 'competition')),
  official_url text not null check (official_url like 'https://%'),
  starts_on date,
  ends_on date,
  apply_by date,
  early_apply_by date,
  summary_tr text not null default '' check (length(summary_tr) <= 400),
  summary_en text not null default '' check (length(summary_en) <= 400),
  checked_on date not null,
  check_kind text not null check (check_kind in ('official', 'webSearch')),
  published boolean not null default false,
  check (ends_on is null or starts_on is null or ends_on >= starts_on),
  check (early_apply_by is null or apply_by is null or apply_by >= early_apply_by)
);
alter table festivals enable row level security;
create policy festivals_read on festivals for select
  to anon, authenticated using (published);
grant select on festivals to anon, authenticated;
