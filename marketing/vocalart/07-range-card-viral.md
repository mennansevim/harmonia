# 07 — Ses aralığı kartı: viral döngü, paylaşım, davet

Skill: marketing-loops, referrals, social · Kaynak: `lib/trainer/koro/range_result_share.dart`, GROWTH G1/G2, ADR-044/045.

## 1. Döngü

```
Install → aralık testi → 9:16 kart → paylaşım (Story/WhatsApp)
   ↑                                         ↓
   └── izleyen merak eder ← kartta link/QR ←─┘
Haftalık yeniden test ("Sesin değişti mi?") → yeni kart → yeniden paylaşım
Arkadaş daveti → haftalık lig → karşılıklı motivasyon
```

**Döngünün kırık halkası:** kartta doğrulanmış link/QR yok (fail-closed; domain + AASA/assetlinks + cihaz testi açık). Link yokken kart yalnız marka bilinirliği üretir; izleyen "Vocalart" diye aramalı. Bu yüzden **link/QR işi lansman önceliği** ve kart tasarımında "Vocalart" yazısı okunur boyutta kalmalı.

**Doğruluk kapısı:** cihaz pitch doğruluğu doğrulanmadan kart **ana kanca olarak reklamda** kullanılmaz; organik paylaşım zaten mümkün. Yanlış sonuç paylaşılırsa döngü güveni yakar.

## 2. Kart metinleri

Mevcut (korunur):
- Kart: `{low} – {high}` · `{n} yarım ses · eşleme göstergesi {score}/100` · `Ölçülen aralık · ses tipi veya yetenek değil`
- Paylaşım metni: "Vocalart ses aralığı sonucum: {low} – {high} ({n} yarım ses). Bu ölçülen aralıktır; ses tipi değildir." / "My Vocalart vocal range: {low} – {high} ({n} semitones). This is a measured range, not a voice type."

Öneri (daha paylaşılır, yine dürüst):

| Yer | TR | EN |
|---|---|---|
| Kart üst satır | Benim ses aralığım | My vocal range |
| Paylaşım metni A | Ses aralığımı ölçtüm: {low} – {high}. Seninki ne? 🎤 | I measured my vocal range: {low} – {high}. What's yours? 🎤 |
| Paylaşım metni B | {n} yarım ses. Bir dakikada sen de ölç. | {n} semitones. Measure yours in a minute. |
| Kart alt (sabit) | Ölçülen aralık · ses tipi değil | Measured range · not a voice type |
| Link satırı (doğrulanınca) | vocalart.app/range | vocalart.app/range |

"Eşleme göstergesi" puanı kart için kafa karıştırıcı olabilir; A/B'de puan satırı olan/olmayan kart test edilir (13).

**Yazılmayacak:** "Bariton/tenor/soprano çıktım", "kullanıcıların %X'inden geniş", "yetenekli", "mükemmel kulak".

## 3. Paylaşım CTA'sı

| Yer | TR | EN |
|---|---|---|
| Sonuç ekranı birincil | Kartı paylaş | Share card |
| Sonuç ekranı ikincil | Arkadaşına meydan oku | Challenge a friend |
| Gizlilik notu (mevcut) | Kart adını, hesabını veya kaydını içermez. | The card contains no name, account or recording. |

"Arkadaşına meydan oku" = paylaşım metni A ile aynı paylaşım; ayrı bir rekabet/sıralama yaratmaz. **Ses aralığı genişliği yarışması yok** (COMPETITOR_RESEARCH "kopyalanmayacak").

13–17 yaş: paylaşım sistem paylaşım sayfasıyla, kullanıcının kendi eylemi; uygulama sosyal ağa otomatik gönderi atmaz. 13 altı hesapsız kullanıcıda kart çalışır (kişisel veri içermediği için); ek bir "velinle paylaş" önerisi düşünülebilir `[ürün kararı]`.

## 4. Haftalık yeniden test

Mevcut: uygulama içi "Sesin değişti mi?" kartı (push yok).

| Kanal | TR | EN |
|---|---|---|
| Bugün kartı | Sesin değişti mi? Bir dakikada yeniden ölç. | Has your voice changed? Re-measure in a minute. |
| Sonuç (genişledi) | Geçen haftadan {d} yarım ses farklı. Ölçüm koşulları da etkiler; birkaç hafta izle. | {d} semitones different from last week. Conditions matter too; watch it over a few weeks. |
| Sonuç (değişmedi/daraldı) | Bu hafta benzer. Aralık yavaş değişir; günlük çalışman asıl ilerleme. | Similar this week. Range changes slowly; daily practice is the real progress. |
| Yeni kart | Yeni kartın hazır. | Your new card is ready. |

"30 günde +3 yarım ton" grafiği **yok**: aralık ölçümü cihazda doğrulanana kadar açık iş (GROWTH F4). Vaat edilmez.

## 5. Arkadaş ve lig daveti (referrals)

Önkoşul: RANK-01 imzalı e2e testi ve cihaz denemesi.

| Yer | TR | EN |
|---|---|---|
| Davet butonu | Arkadaşını çağır | Invite a friend |
| Davet metni | Vocalart'ta birlikte çalışalım mı? Her gün 10 dakika kulak ve ses. {link} | Want to practise together on Vocalart? 10 minutes of ear and voice a day. {link} |
| Lig boş durum | Bu hafta ligde tek başınasın. Bir arkadaşını çağır, birlikte çalışın. | You're on your own in the league this week. Invite a friend to practise together. |

**Ödül:** iki tarafa aynı, küçük, kozmetik ödül (ör. davet edilen ilk çalışmasını bitirince ikisine de bir maskot pozu/rozet). Premium günü ödülü satış açıldıktan sonra değerlendirilir; 13–17'de para benzeri ödül yok. Takma ad zorunlu, gerçek ad ligde görünmez.

**Hoca/şef affiliate'i ayrı program** (09): referral (kullanıcı→kullanıcı, kozmetik) ile affiliate (profesyonel→öğrenci, komisyon) karışmaz.

## 6. Metrikler (13'e bağlı)

| Metrik | Hedef (GROWTH kapısı) |
|---|---|
| Kartı paylaşan / testi bitiren | > %10 |
| Paylaşım başına yeni install (k-faktör bileşeni) | `[DOLDUR: link/QR + attribution sonrası]` |
| Haftalık yeniden test oranı | `[DOLDUR]` |
| Davet → davet edilenin ilk çalışması | `[DOLDUR]` |

Bugün yalnız opt-in yerel "kart açıldı / paylaşım istendi" olayı var; gönderim yok. Link tıklaması ölçmek için UTM'li `/range` sayfası (04 §9) ve analitik sağlayıcı gerekir.

## 7. Loop operasyonu (marketing-loops)

Haftalık 30 dk rutin (yayından sonra): paylaşım oranı → en çok paylaşılan aralık bandı (anonim) → kart varyant notu → bir değişiklik önerisi. Otomatik "growth hack" yok; her değişiklik kullanıcı onayıyla.
