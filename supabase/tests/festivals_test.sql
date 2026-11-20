-- STRAT-03 Faz 6 festival guide. Run: supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(5);

insert into festivals (id, name, city, country_code, region, kind,
                       official_url, apply_by, checked_on, check_kind, published)
values
  ('open', 'Açık', 'Linz', 'AT', 'europe', 'competition',
   'https://example.org/a', '2027-01-20', '2026-11-14', 'webSearch', true),
  ('draft', 'Taslak', 'Ankara', 'TR', 'turkey', 'festival',
   'https://example.org/b', null, '2026-11-14', 'webSearch', false);

set local role anon;
select is((select count(*)::int from festivals), 1,
          'anyone reads published entries only');
select throws_ok(
  $$ insert into festivals (id, name, city, country_code, region, kind,
       official_url, checked_on, check_kind)
     values ('x', 'X', 'Y', 'TR', 'turkey', 'festival', 'https://e.org',
       '2026-11-14', 'official') $$,
  '42501', null, 'nobody writes through the API');
set local role authenticated;
select is((select count(*)::int from festivals), 1,
          'a signed-in reader sees the same');
reset role;
select throws_ok(
  $$ insert into festivals (id, name, city, country_code, region, kind,
       official_url, checked_on, check_kind)
     values ('h', 'H', 'Y', 'TR', 'turkey', 'festival', 'http://e.org',
       '2026-11-14', 'official') $$,
  '23514', null, 'a link must be https');
select throws_ok(
  $$ insert into festivals (id, name, city, country_code, region, kind,
       official_url, starts_on, ends_on, checked_on, check_kind)
     values ('d', 'D', 'Y', 'TR', 'turkey', 'festival', 'https://e.org',
       '2027-05-10', '2027-05-01', '2026-11-14', 'official') $$,
  '23514', null, 'an entry cannot end before it starts');

select * from finish();
rollback;
