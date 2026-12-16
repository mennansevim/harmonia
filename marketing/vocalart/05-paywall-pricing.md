# 05 — Paywall, fiyat ve teklifler

Skill: paywalls, pricing, offers · Bağlayıcı: ADR-042, ADR-043, ADR-047, ADR-048. **Satış kapalı; bu dosya satış açıldığında kullanılacak metin ve öneridir.**

## 1. Altyapı gerçeği

- Satın alma: `in_app_purchase` (StoreKit 2 + Play Billing); hak doğrulama Supabase `verify-subscription` + `my_entitlement()`. Kaynak doğruluk burası.
- RevenueCat: **yalnız gözlemci modu** (commit `37fb4ec`), işlemleri okur, analitik için. Paywall veya hak kararı vermez.
- Ürünler: iOS `premium_monthly`, `premium_yearly`; Play `premium` (temel plan `monthly`/`yearly`). Mağazada henüz açılmadı.
- Paywall yerleşimi: menüde üyelik sayfası + kilitli içerikte alt sayfa (ADR-048). Onboarding sonunda zorunlu paywall **yok**.
- Satın alma hesap ister; 13–17 veli onayı olmadan Premium satın alma kapalı.

## 2. Paketler

| Paket | İçerik | TR fiyat | Global (çalışma varsayımı) | Deneme |
|---|---|---|---|---|
| Ücretsiz | Serbest çalışma, günlük rota, her beceri yolunun ilk basamağı, aralık testi + kart, varsayılan maskot | ₺0 | $0 | — |
| Premium aylık | Derslerin devamı + kişisel koçluk (gelişim panosu, karşılaştırma) | ₺99/ay | $6.99/ay | yok |
| Premium yıllık | Aynı | ₺599,99/yıl (≈ ₺50/ay) | $39.99/yıl (≈ $3.33/ay) | **7 gün** |
| Koro paketi | Şef paneli + koristlerin koro özellikleri; Premium'u açmaz | **Belirlenmedi** (pilot ücretsiz) | Belirlenmedi | Pilot |
| Plus | Premium + gerçek eğitimci yorumu (ör. ayda 1) | **Fiyatsız**; yalnız bekleme listesi | — | — |
| Maskot karakterleri | Tek seferlik, kozmetik; Premium açmaz | Öneri §6 | Öneri §6 | — |

**Global fiyat notu:** $39.99/yıl kullanıcının seçtiği çalışma varsayımı. Aylık $6.99 ile yıllık ≈ %52 avantaj; TR'deki ≈ %50 oranına yakın. Apple/Google fiyat basamakları ve bölgesel otomatik fiyatlama ayrıca kontrol edilmeli. TR fiyatı global fiyata bağlı değildir (ADR-043).

**Premium'da şu an olmayan (paywall'da yazılmaz):** AI açıklama (deploy yok), akor kayıtları (kapalı), haftalık kişisel program (açık iş), konservatuvar akademisi (2.0).

## 3. Paywall metni

İlke: önce değer (her becerinin ilk basamağı bitince), sonra teklif. "Şimdi değil" her zaman görünür ve eşit okunur. Kapatma tuşu gizlenmez, gecikmez.

### 3a. Kilitli ders alt sayfası (mevcut `premium_sheet.dart` dili korunarak)

| | TR | EN |
|---|---|---|
| Başlık | Bu bölüm Premium'da | This part is in Premium |
| Gövde | İlk basamağı bitirdin. Premium bu yolun devamını ve diğer bütün basamakları açar. Ücretsiz çalışma ve günlük rota açık kalır. | You finished the first stage. Premium opens the rest of this path and every other stage. Free practice and the daily route stay open. |
| Fayda 1 | Tüm ders basamakları | Every lesson stage |
| Fayda 2 | Gelişim panosu: haftalık ve aylık karşılaştırma | Progress board: week and month compared |
| Fayda 3 | Ezgi yankısı, ritim merdiveni, akor yankısı ve deneme sınavının tamamı | Full melody echo, rhythm ladder and mock exam |
| Birincil | Planları gör | See plans |
| İkincil | Şimdi değil | Not now |

(Fayda 3'teki her öğe yayın günü `premiumBenefitsFor` listesiyle eşleşmeli; listede olmayan yazılmaz.)

### 3b. Üyelik sayfası

- Başlık: **Önce değeri gör** / **See the value first** (mevcut)
- Plan kartları: Yıllık (varsayılan seçili değil; kullanıcı seçer), Aylık.
  - Yıllık: `₺599,99/yıl · ayda yaklaşık ₺50 · 7 gün ücretsiz` / `$39.99/year · about $3.33 a month · 7 days free`
  - Aylık: `₺99/ay` / `$6.99/month`
- Deneme açıklaması (butonun hemen üstünde, okunur boyutta): **"7 gün ücretsiz, sonra [tarih] tarihinde ₺599,99 yıllık ücret alınır. Bu tarihten önce mağaza ayarlarından iptal edebilirsin. 2 gün kala hatırlatırız."** / **"7 days free, then ₺599.99 a year from [date]. Cancel in your store settings before then. We'll remind you 2 days before."**
- Butonlar: `7 gün ücretsiz dene` / `Try 7 days free` · `Premium'a geç` / `Get Premium` · `Satın alımı geri yükle` · `Aboneliği yönet` · Gizlilik · Kullanım koşulları (EULA).
- Fiyatlar her zaman mağazadan (`product.price`) gelir; sabit metin değil.

### 3c. Deneme bitiş hatırlatması (push + e-posta, 12'de)

TR: "Denemen 2 gün sonra bitiyor. Devam etmek istemezsen mağaza ayarlarından iptal edebilirsin." EN: "Your trial ends in 2 days. If you don't want to continue, cancel in your store settings."

## 4. Çocuk-güvenli paywall kuralları (pazarlıksız)

1. Geri sayım, "son şans", "sadece bugün", sahte üstü çizili fiyat yok.
2. Paywall bir dersin ortasında, başarısız turdan hemen sonra veya onboarding'de çıkmaz.
3. "Şimdi değil" birincil butonla aynı ekranda, aynı okunurlukta.
4. Seri (streak) kaybı paywall veya ücretli "kurtarma" ile bağlanmaz.
5. Maskot üzgün/suçlayıcı pozla satın almaya yönlendirmez.
6. 13–17: Premium satın alma veli onayına kadar kapalı; paywall "Veli onayı gerekiyor" der ve veli akışına götürür.
7. 13 altı hesapsız kullanıcıya paywall gösterilmez; kilitli içerik "Bu bölüm hesap gerektirir" bilgisiyle kalır `[ürün kararı: 13 altı satın alma hiç mi?]`.
8. Bir oturumda en fazla bir paywall; reddedildikten sonra aynı gün tekrar yok.
9. Yenileme tutarı, deneme bitiş tarihi ve iptal yolu satın almadan önce görünür (mevcut kod notu ile uyumlu).

## 5. Teklif ve fiyat stratejisi (offers, pricing)

- **Tek değer metriği:** ders basamağı (öğrenme ilerlemesi). Koro paketinde koro başına.
- **Yıllığı öne çıkarma gerekçesi:** sınav mevsimsel; 4–6 ay aylık ödeme yıllıktan pahalı (ADR-043). Bunu velilere açıkça anlat: "Sınava 6 ay varsa yıllık plan aylıktan ucuz."
- **Sınav dönemi paketi** (yenilenmeyen 4–5 ay): ilk satışta yok; talep sinyali (veli sorusu, iptal nedeni "sınav bitti") görülünce değerlendirilir.
- **Fiyat artışı yönü:** konservatuvar denemesi + akor kayıtları + eğitimci onayı gelince yeni kullanıcı aylık ₺149–199 olabilir; mevcutlar eski fiyatta (ADR-043, karar değil).
- **İndirim:** yok. Lansmanda "kurucu fiyatı" kampanyası önerilmez (sahte kıtlık riski). Yerine: beta katılımcılarına ve pilot koristlere açıkça tanımlı "beta teşekkürü" (ör. 1 ay Premium kodu; App Store offer code), süresi ve koşulu net.
- **Fiyat araştırması:** ilk 200 deneme sonrası Van Westendorp (4 soru) e-posta anketi; 13–17 yaşa gönderilmez, veliye gönderilir.

## 6. Koro paketi ve Plus seçenekleri (karar değil)

### Koro paketi

| Seçenek | Yapı | Artı | Eksi |
|---|---|---|---|
| A | Tek fiyat/koro, ör. ₺399/ay (ADR-043 hipotezi) | Basit | Büyük korolarda düşük |
| B | Kademe ≤25 / ≤50 / ≤80 korist | Adil | Pilot öncesi karmaşık |
| C | Yıllık sezon (Eylül–Haziran) + yaz ücretsiz | Koro takvimine uygun | Nakit akışı mevsimsel |

Öneri: Pilot ücretsiz → 3 şefle ödeme isteği görüşmesi ("Bu hizmet için koronuz ne öderdi?") → A ile başla, B'ye geç. Kurum faturalı satış (mağaza dışı) için Apple 3.1.3(c) ve Play politikası `[hukuki teyit]`.

### Plus

Bekleme listesi metni: "Gerçek bir eğitimci kaydını dinler ve yorumu kendisi yazar. Yapay zekâ metni eğitimci yorumu diye sunulmaz. Kontenjan ve teslim süresi pilotta belirlenecek." Fiyat yönü ₺400–600 (eğitimci maliyeti ≈ ₺400/değerlendirme varsayımı); ilk satış tek seferlik "sınav öncesi değerlendirme" olabilir (REV-01 #3). HUM-07 pilotu olmadan fiyat yayınlanmaz.

## 7. Maskot satışı

- Yalnız **onaylı çizimi** olan karakterler (`docs/MASCOT_PERSONAS.md`: Tik-Tak, Deniz, Ada, Rıza, Selin, Murat, Nermin Teyze, Maestro Ferit, Madam Sol, Mırnav; çizim onayı `[DOLDUR: hangileri hazır]`).
- Tek seferlik IAP (non-consumable), öneri ₺49,99–79,99 / $1.99–2.99 `[karar gerekli]`. Kozmetik; puan, ders veya avantaj açmaz (pay-to-win yok).
- Paket: "Koro kadrosu" (Murat + Nermin Teyze + Maestro Ferit) şef/koro kitlesine; "Sınav ekibi" (Ada + Deniz + Tik-Tak) adaylara.
- Çocuklara yönelik dürtüsel satın alma riskini azaltmak için maskot mağazası 13–17'de veli onayı kapısının arkasında, 13 altında kapalı.
- Varsayılan "Vocalart" kuşu her zaman ücretsiz.

## 8. A/B (13'te detay)

Paywall testleri ancak analitik sağlayıcı ve yeterli trafik varken: (1) yıllık kartın sırası, (2) fayda listesinin ilk maddesi, (3) kilit sayfasında "Planları gör" vs. "Premium'u incele". Fiyat testi mağaza politikasıyla ve aynı ülkede iki fiyat göstermeden (kafa karışıklığı + güven).
