-- PAY-02 sunucu: Premium aboneliklerinin (App Store + Google Play) TEK yetki
-- kaynağı. Rotori'nin son hâlinden (0010, 0011, 0025-0027, 0031) tek
-- migration'a taşındı; kota/tarama/sosyal kısımları alınmadı.
--
-- İstemci buraya YAZAMAZ. Yazan yalnız service_role ile çalışan Edge
-- Function'lar: `verify-subscription` (satın alma/geri yükleme sonrası),
-- `app-store-notifications` (Apple Server Notifications V2) ve
-- `play-store-notifications` (Play RTDN). İstemcinin yazabildiği bir yetki
-- tablosu yetki olmaktan çıkar.
--
-- original_transaction_id birincil anahtar değildir: aynı mağaza aboneliği
-- hesap değiştirip "geri yükle" ile başka bir hesaba bağlanabilir. Tekil
-- kısıt original_transaction_id'de, user_id güncellenebilir. Sahiplik kuralı
-- `functions/_shared/subscription_ownership.ts`'tedir.
--
-- - App Store satırı: original_transaction_id = Apple originalTransactionId.
-- - Play satırı: original_transaction_id = purchase token (yenilemede
--   değişmez; plan değişimi/yeniden abonelikte yeni token gelir, eski satır
--   `upgraded` olur). Token'lar Apple'ın sayısal kimlikleriyle çakışmaz.
--
-- Hesap silme (`_delete_account`) auth.users satırını siler; abonelik satırı
-- cascade ile gider. Apple/Play aboneliği mağaza kimliğine bağlı kalır ve
-- faturalanmaya devam eder; aynı mağaza kimliğiyle açılan yeni hesap geri
-- yüklemede onu devralabilir (token sahibi silinmiş istisnası).

create extension if not exists pgcrypto with schema extensions;

create table public.subscriptions (
  id                      uuid        primary key default gen_random_uuid(),
  user_id                 uuid        not null references auth.users (id) on delete cascade,
  store                   text        not null default 'app_store'
                                      check (store in ('app_store', 'play_store')),
  original_transaction_id text        not null,
  -- Bu satırı en son güncelleyen işlem / Play sipariş kimliği (denetim için).
  latest_transaction_id   text,
  -- premium_monthly | premium_yearly (Play temel planı da bu adlara çevrilir;
  -- temel plan okunamazsa 'premium').
  product_id              text        not null,
  -- active ve grace yetki verir; diğerleri vermez.
  status                  text        not null check (status in (
                                        'active', 'grace', 'billing_retry',
                                        'expired', 'revoked', 'upgraded')),
  expires_at              timestamptz,
  purchased_at            timestamptz,
  auto_renew              boolean     not null default false,
  -- 'Sandbox' | 'Production'. TestFlight ve Play test satın almaları Sandbox.
  environment             text        not null default 'Production',
  -- Mağazadan çözülen işlem/yenileme bilgisi (uyuşmazlık ayıklaması). Kart
  -- veya kişisel veri içermez.
  raw_payload             jsonb,
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now(),
  constraint subscriptions_original_txn_unique unique (original_transaction_id)
);

create index subscriptions_entitlement_idx
  on public.subscriptions (user_id, status, expires_at desc);

alter table public.subscriptions enable row level security;

-- Kullanıcı yalnız kendi satırını OKUR. Yazma politikası yok → default deny;
-- service_role RLS'i atlar.
create policy subscriptions_self_read on public.subscriptions
  for select to authenticated
  using ((select auth.uid()) = user_id);

revoke all on table public.subscriptions from public, anon, authenticated;
grant select on table public.subscriptions to authenticated;
grant all on table public.subscriptions to service_role;

-- One deployment accepts exactly one store environment for entitlement.
-- Production is fail-closed default. A dedicated sandbox Supabase project may
-- explicitly switch this row to Sandbox; never share that database with live
-- users. The Edge function checks it before binding, and is_premium checks it
-- again so stale/raced rows cannot grant cross-environment access.
create table public.subscription_runtime_config (
  singleton           boolean primary key default true check (singleton),
  allowed_environment text not null default 'Production'
                           check (allowed_environment in ('Sandbox', 'Production'))
);
insert into public.subscription_runtime_config (singleton, allowed_environment)
values (true, 'Production');
alter table public.subscription_runtime_config enable row level security;
revoke all on table public.subscription_runtime_config
  from public, anon, authenticated;
grant all on table public.subscription_runtime_config to service_role;

create function public._subscription_environment_allowed(requested_environment text)
returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.subscription_runtime_config
     where singleton and allowed_environment = requested_environment
  );
$$;
revoke execute on function public._subscription_environment_allowed(text)
  from public, anon, authenticated;
grant execute on function public._subscription_environment_allowed(text)
  to service_role;

-- Play refund/chargeback tombstones outlive the account/subscription row, so
-- deleting an account and restoring cannot resurrect a voided purchase. Only
-- a SHA-256 of the high-entropy purchase token is retained.
create table public.play_voided_purchases (
  token_hash text        primary key check (length(token_hash) = 64),
  voided_at  timestamptz not null default now()
);
alter table public.play_voided_purchases enable row level security;
revoke all on table public.play_voided_purchases from public, anon, authenticated;
grant all on table public.play_voided_purchases to service_role;

create function public._play_token_hash(purchase_token text) returns text
language sql immutable strict set search_path = public, extensions as $$
  select encode(digest(purchase_token, 'sha256'), 'hex');
$$;

create function public._play_purchase_voided(purchase_token text) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (
    select 1 from public.play_voided_purchases
     where token_hash = public._play_token_hash(purchase_token)
  );
$$;

-- RTDN service-role entry point. Tombstone and current entitlement revocation
-- are one transaction; the row count is diagnostic only.
create function public._void_play_purchase(purchase_token text)
returns int
language plpgsql security definer set search_path = public, extensions as $$
declare
  changed int;
begin
  insert into public.play_voided_purchases (token_hash)
    values (public._play_token_hash(purchase_token))
    on conflict (token_hash) do update set
      voided_at = now();
  update public.subscriptions set status = 'revoked', auto_renew = false
   where store = 'play_store' and original_transaction_id = purchase_token;
  get diagnostics changed = row_count;
  return changed;
end $$;

-- Final race guard: if RTDN wins while verify-subscription is in flight, a
-- later upsert is persisted as revoked and the Edge response uses this state.
create function public.block_voided_play_restore() returns trigger
language plpgsql set search_path = public, extensions as $$
begin
  if new.store = 'play_store'
     and public._play_purchase_voided(new.original_transaction_id) then
    new.status := 'revoked';
    new.auto_renew := false;
  end if;
  return new;
end $$;

create trigger subscriptions_block_voided_play_restore
  before insert or update on public.subscriptions
  for each row execute function public.block_voided_play_restore();

create function public.touch_subscriptions_updated_at() returns trigger
language plpgsql set search_path = public as $$
begin
  new.updated_at := now();
  return new;
end $$;

revoke execute on function public.touch_subscriptions_updated_at()
  from public, anon, authenticated;
revoke execute on function public._play_token_hash(text)
  from public, anon, authenticated;
revoke execute on function public._play_purchase_voided(text)
  from public, anon, authenticated;
revoke execute on function public._void_play_purchase(text)
  from public, anon, authenticated;
revoke execute on function public.block_voided_play_restore()
  from public, anon, authenticated;
grant execute on function public._play_token_hash(text) to service_role;
grant execute on function public._play_purchase_voided(text) to service_role;
grant execute on function public._void_play_purchase(text) to service_role;

create trigger subscriptions_touch_updated_at
  before update on public.subscriptions
  for each row execute function public.touch_subscriptions_updated_at();

-- Premium yetkisi: (a) yalnız service_role'ün yazabildiği
-- raw_app_meta_data.premium (komplimenter/destek erişimi) VEYA (b) aktif/grace
-- abonelik. Kullanıcının kendi yazabildiği raw_user_meta_data OKUNMAZ
-- (Rotori 0011, P0).
create function public.is_premium(_user_id uuid) returns boolean
language sql security definer stable set search_path = public as $$
  select
    coalesce(
      (select (raw_app_meta_data->>'premium')::boolean
         from auth.users where id = _user_id),
      false
    )
    or exists (
      select 1 from public.subscriptions s
       where s.user_id = _user_id
         and s.status in ('active', 'grace')
         and public._subscription_environment_allowed(s.environment)
         -- expires_at null ise süreye bakılmaz; durum zaten yetki veriyor.
         and (s.expires_at is null or s.expires_at > now())
    );
$$;

-- İstemcinin tek çağrıyla okuduğu yetki. Yalnız çağıranın KENDİ durumu;
-- abonelik yoksa alanlar null, isPremium yine hesaplanır.
create function public.my_entitlement() returns jsonb
language sql security definer stable set search_path = public as $$
  select jsonb_build_object(
    'isPremium', public.is_premium(me.uid),
    'productId', s.product_id,
    'status', s.status,
    'expiresAt', s.expires_at,
    'autoRenew', s.auto_renew,
    'environment', s.environment,
    'store', s.store
  )
  from (select (select auth.uid()) as uid) me
  left join lateral (
    select * from public.subscriptions
     where user_id = me.uid
     order by expires_at desc nulls last
     limit 1
  ) s on true;
$$;

-- Supabase public şemadaki yeni fonksiyonlara anon/authenticated'a doğrudan
-- execute verir; PUBLIC'ten almak yetmez (Rotori 0026/0027).
revoke execute on function public.is_premium(uuid) from public, anon, authenticated;
revoke execute on function public.my_entitlement() from public, anon;
grant execute on function public.is_premium(uuid) to service_role;
grant execute on function public.my_entitlement() to authenticated, service_role;

comment on table public.subscriptions is
  'App Store ve Google Play abonelik durumu. Yalnız Edge Functions service_role ile yazar (verify-subscription, app-store-notifications, play-store-notifications). İstemciler yalnız kendi satırlarını okur.';
comment on column public.subscriptions.store is
  'app_store (original_transaction_id = Apple originalTransactionId) veya play_store (original_transaction_id = Google Play purchase token).';
comment on function public.is_premium(uuid) is
  'Service-role helper: premium yetkisi raw_app_meta_data.premium VEYA active/grace ve süresi dolmamış abonelik. İstemci yalnız my_entitlement() çağırır.';
