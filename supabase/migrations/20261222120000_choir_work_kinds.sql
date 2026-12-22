-- KORO-REF-01 F2: four more kinds of choir item. As with 'event', a new enum
-- value cannot be used in the transaction that adds it, so everything that
-- uses them is in the next migration. App versions that do not know a kind
-- skip its rows.
alter type item_kind add value if not exists 'work';
alter type item_kind add value if not exists 'season';
alter type item_kind add value if not exists 'plan';
alter type item_kind add value if not exists 'announcement';
