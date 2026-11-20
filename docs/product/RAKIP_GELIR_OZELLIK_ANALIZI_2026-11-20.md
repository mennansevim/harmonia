# Vocalart — En çok kazanan ses/vokal uygulamaları ve entegre edilebilir özellikler

**Tarih:** 2026-11-20 · **Tür:** masa başı araştırma · **Kod değişikliği:** yok

Önceki rakip belgeleri ([COMPETITOR_RESEARCH.md](../../COMPETITOR_RESEARCH.md),
[COMMERCIAL_BENCHMARK_2026-10.md](../../COMMERCIAL_BENCHMARK_2026-10.md)) ürünleri
**konuya yakınlığa** göre seçmişti. Bu belge ürünleri **tahmini gelire** göre
seçer ve ortak özelliklerini Vocalart'ın bugünkü koduyla karşılaştırır.

## 0. Veri hakkında önemli uyarı

- **Gerçek MRR kamuya açık değil.** Bu uygulamaların hiçbiri aylık yinelenen
  gelirini denetlenmiş olarak yayımlamıyor. Aşağıdaki rakamlar üç türden:
  şirket beyanı, resmî şirket sicili (şirket toplamı) ve mağaza tahmin
  araçları (AppSprint, Adapty paywall kütüphanesi, AppGoblin, Sensor Tower).
- **Tahmin araçları birbirini tutmuyor.** Örneğin Vocal Image için AppGoblin
  "<10 bin $/ay", ScreensDesign "260 bin $/ay", şirket "12 M$ ARR" diyor.
  Bu yüzden ilk altı uygulama arasında kesin sıra verilmez; hepsi kabaca
  **ayda ~1 M$ bandında** ve belirsizlik aradaki farktan büyük.
- **Çoğu tahmin yalnız App Store'u** kapsar; web satışı, reklam ve Android
  çoğunlukla dahil değil.
- **"Ses eğitimi" sektörü üç farklı pazardan oluşuyor:** şarkı dersi,
  sosyal karaoke ve konuşma sesi/müzisyen araçları. En çok kazananların
  ikisi (Smule, StarMaker) eğitim değil karaoke uygulaması. Tabloda ayrıldı.

## 1. Gelire göre ilk 10 (tahmini aylık gelir bandı)

| # | Uygulama | Segment | Tahmini aylık gelir | Kaynak / güven |
|---|---|---|---|---|
| — | **Yousician** (referans) | Müzik dersi (gitar, piyano, şarkı) | ≈4,4 M€ (yıllık 53 M€ ÷ 12) | Resmî şirket sicili 2025; **şirket toplamı**, şarkı payı bilinmiyor. Sıralamaya katılmadı. |
| 1 | **Smule** | Sosyal karaoke | 0,8–2,5 M$ | AppSprint ve App Vulture, yalnız App Store · orta |
| 2 | **Moises** | Müzisyen pratiği (vokal ayırma, tempo) | ≈1,3 M$ (16 M$ ARR) | ToolJunction tahmini, yöntem görünmüyor · düşük |
| 3 | **StarMaker** | Sosyal karaoke | ≈1 M$+ (Android ana uygulama) | AppGoblin tahmini, %65 IAP / %35 reklam · düşük-orta |
| 4 | **Vocal Image** | Konuşma sesi koçu | ≈1 M$ (12 M$ ARR, Ağu 2025) | Şirket beyanı (TechCrunch) + Sacra; araçlar çok daha düşük gösteriyor · orta |
| 5 | **Simply Sing** | Şarkı dersi | ≈0,9 M$ | Adapty paywall kütüphanesi tahmini · orta |
| 6 | **Appcompanist** | Şarkıcı için eşlik/prova | ≈70 bin $ | Adapty tahmini; <1 bin indirme ile çelişkili · düşük |
| 7 | **Vocalista** | Şarkı dersi | ≈45 bin $ (dönemi belirsiz) | ScreensDesign · düşük |
| 8 | **Sing Sharp** | Şarkı dersi | ≈20 bin $ | Sensor Tower, ~1,5 yıl eski sayfa · düşük |
| 9 | **Riyaz** | Şarkı dersi (Hint müziği) | ≈8 bin $ (FY25 ₹84 lakh/yıl) | Inc42, yıl belirtilmiş · orta |
| 10 | **Erol Singer's Studio** | Şarkı dersi / ısınma | ≈7 bin $ | appstor.io tahmini · düşük |

**Veri bulunamayan:** Singing Carrots (fiyatları biliniyor, geliri değil).

**Çıkarım:** Para, saf "şarkı dersi" uygulamasından çok **şarkı + sosyal +
günlük alışkanlık** birleşiminde. Ders odaklı uygulamalarda Simply Sing açık
ara önde; geri kalanlar (Vocalista, Sing Sharp, Erol, Riyaz) küçük. Bu,
Simply Sing'in büyük pazarlama bütçesi ve Simply Piano'dan gelen kitlesiyle
de ilgili; tek başına özelliklerin başarısı sayılmaz.

## 2. Ortak özellikler (10 uygulamada ne kadar yaygın)

| Özellik | Kimde var | Yaygınlık |
|---|---|---|
| **Gerçek zamanlı pitch geri bildirimi** (nota bandı / çizgi) | Simply Sing, Yousician, Smule, StarMaker, Vocalista, Sing Sharp, Riyaz, Singing Carrots | Çok yüksek |
| **Her denemede puan** (pitch + zamanlama, "ses skoru") | Simply Sing, Vocal Image, Smule, StarMaker, Vocalista | Yüksek |
| **Ses aralığı testi → kişiselleştirme** (şarkıyı rahat tona taşıma) | Simply Sing, StarMaker, Vocalista, Singing Carrots | Yüksek |
| **Şarkı kataloğu + eşlik + ton ayarı** | Simply Sing, Yousician, Smule, StarMaker, Appcompanist, Moises | Yüksek |
| **Günlük kısa plan + seri (streak)** | Vocal Image, Simply, Yousician, Vocalista | Yüksek |
| **Isınma, nefes, vokal egzersizleri** | Sing Sharp, Vocalista, Vocal Image, Erol, Riyaz | Orta-yüksek |
| **Kendi kaydını dinleme / tekrar** | Smule, StarMaker, Moises, Simply Sing | Orta |
| **Sosyal: düet, paylaşım, lig/arena** | Smule, StarMaker (düet, parti odaları), Vocal Image (Voice Arena), Singing Carrots (lig) | Orta |
| **AI koç açıklaması** | Vocal Image, Vocalista, Singing Carrots | Orta |
| **Yavaşlatma, döngü, zor bölümü tekrar** | Yousician, Moises, Appcompanist | Orta |
| **Eğitmen videosu** | Sing Sharp, Riyaz, Erol | Düşük-orta |
| **Ses efekti / pitch düzeltme (auto-tune)** | Smule, StarMaker | Yalnız karaoke |
| **Paywall erken** (aralık testinden hemen sonra; deneme + yıllık) | Simply Sing, Vocal Image | Yaygın ödeme kalıbı |

## 3. Vocalart'ta bugünkü durum ve entegrasyon önerisi

Durum, 2026-11-20 kodu ve son analiz
([UX_PREMIUM_MUFREDAT_ANALIZI](./UX_PREMIUM_MUFREDAT_ANALIZI_2026-11-19.md))
üzerinden. **Var** = kodda mevcut; cihazda doğrulandığı anlamına gelmez.

| Özellik | Vocalart'ta | Entegre edebilir miyiz? | Efor | Engel / kural |
|---|---|---|---|---|
| Canlı pitch geri bildirimi | **Var** (`live_pitch_tracker`, `pitch_sing_card`) | Zaten var; görsel iyileştirme yapılabilir | Düşük | — |
| Her denemede puan | **Kısmi**: söyleme dersleri puansız (E4) | Evet, ama **gerçek cihaz pitch doğruluk kapısından sonra** | Orta | Doğrulanmamış ölçüm puan üretmez; yanlış oktav başarı sayılmaz |
| Aralık testi → kişiselleştirme | **Büyük ölçüde var** (2026-11-20 düzeltmesi): ezgi tekrarı ölçülen aralığı kullanıyor (`echoRange`, sınav adımı dahil); dersler ölçülen aralıktan önerilen SATB grubunu kullanıyor (`suggestPart` → `voicePart`). **Boşluk:** derslerdeki isteğe bağlı "Söyle" kartı ölçülen aralığı değil grubun sabit oktavını kullanıyor; dar aralıklı seslerde normal derste 12 hedefin 2–4'ü, pes/tiz bölge alıştırmalarında 12'ye kadarı aralık dışında | Evet, dar düzeltme: yalnız "Söyle" kartının hedef oktavını ölçülen aralığa göre seç, görünür not ile | Düşük | Dinleme/sınav içeriğinin bölgesi değişmez; kart puansız kalır; hedefin oktavı sessizce değişmez |
| Günlük plan + seri + haftalık hedef + hatırlatma | **Var** (GROW-01a/b/c, REM-01c) | Zaten var; eksikler: kutlama anları, widget, seri dondurma (A2–A4) | Düşük | — |
| Isınma / nefes | **Kısmi**: nefes ekranı var, vokal ısınma yok (E8) | Evet: 3–5 dk ısınma rutini Bugün rotasına | Orta | **Eğitimci onaylı içerik gerekir**; ölçmediğimiz şeyi (ses kalitesi) puanlamayız |
| Kendi kaydını dinleme | **Kısmi** (REVIEW-01b, ezgide tekrar dinleme) | Evet: ders sonunda "kaydını dinle + hedef çizgisi" | Düşük | Kayıt cihazda kalır; geçmiş/puanı değiştirmez |
| Yavaşlatma / döngü | **Kısmi** (RETRY-01a/b/c hata kesiti) | Evet: ezgi tekrarına tempo kaydırıcısı | Orta | Rehberli tur sınav kanıtı sayılmaz |
| AI koç açıklaması | **Planda** (gpt-4o-mini, yalnız açıklama) | Evet, sunucu tarafında | Orta | Mobilde API anahtarı yok; AI ölçmez, puanlamaz; ücretli API ayrı izin |
| Sosyal: lig / paylaşım | **Kısmi**: paylaşım kartı + QR var; lig sözleşmesi var ama kapalı (SOC-01a) | Evet: önce özel sınıf/koro ligi | Yüksek | Backend, moderasyon, takma ad; aralık genişliği yarıştırılmaz |
| Düet (Smule/StarMaker'ın ana özelliği) | **Yok**; ama **Koro var** | **Evet, eğitim versiyonuyla:** koro partisini diğer partilerin kaydıyla birlikte söylemek (F23) | Yüksek | Kulaklık şart; kendi rehberin kapalı ölçüm; Vocalart'a özgü fark olur |
| Şarkı kataloğu + eşlik | **Yok** (bilinçli: telif) | Sınırlı: özgün veya lisanslı mini repertuvar (F19) | Yüksek | Lisansı belirsiz ses kopyalanmaz/dağıtılmaz |
| Eğitmen videosu | **Yok** (E9) | Evet, kısa "nasıl söylenir" videoları; Plus eğitmeniyle bağlanabilir | Orta (içerik maliyeti) | Gerçek eğitimci üretmeli |
| Ses efekti / auto-tune | Yok | **Önerilmez**: eğitim uygulamasında hatayı gizler | — | Ürün ilkesine aykırı |
| Vokal ayırma (Moises) | Yok | **Şimdilik önerilmez**: ağır ML + kullanıcının yüklediği şarkılarda telif | — | — |
| Konuşma sesi koçluğu (Vocal Image) | Yok | **Kapsam dışı**; diksiyon yalnız koro bağlamında düşünülebilir | — | Ürün konumu dağılır |
| Erken paywall (aralık testinden sonra) | Premium altyapısı var, satış kapalı (PAY-02) | Karar senin: ADR-042 beceri başına ücretsiz basamak diyor; GROWTH erken paywall diyor (§9 açık karar) | — | Canlı ödeme ayrı yetki |

## 4. Önerilen sıra

Vocalart'ta zaten olan parçaları birleştiren, telif ve backend gerektirmeyen
işler önce:

1. **"Söyle" kartını ölçülen aralığa oturt.** Aralık → kişiselleştirme
   ezgi tekrarında ve dersin genel bölgesinde zaten var; kalan boşluk
   derslerdeki söyleme hedefinin oktavı. *Düşük efor.*
2. **Ders sonunda "kaydını dinle + hedef çizgisi".** Karaoke uygulamalarının
   tekrar dinleme alışkanlığının eğitim versiyonu; puan gerektirmez.
   *Düşük efor.*
3. **Vokal ısınma rutini (3–5 dk)** Bugün rotasının ses adımına. Nefes ekranı
   altyapısını kullanır. *Orta efor; eğitimci içeriği gerekir.*
4. **Ezgi tekrarında yavaşlatma/döngü.** *Orta efor.*
5. **Koro düeti** (uzun vade): Smule/StarMaker'ın en çok para getiren
   özelliğinin eğitim karşılığı ve Vocalart'a özgü bir fark. *Yüksek efor.*

**En büyük engel:** Rakiplerin neredeyse hepsinde olan "her denemede puan",
Vocalart'ta gerçek cihaz pitch doğruluk kapısı geçilmeden açılamaz. Bu
olmadan söyleme tarafı rakiplerin gerisinde kalır; yukarıdaki 1–4 bu kapıyı
beklemeden yapılabilir.

## 5. Kaynaklar

- Yousician: [Asiakastieto](https://www.asiakastieto.fi/yritykset/fi/yousician-oy/23743640/taloustiedot) (önceki belgeden)
- Smule: [AppSprint](https://appsprint.app/smule-monthly-recurring-revenue), [App Vulture](https://appvulture.com/apps/smule-sing-duet-karaoke-android/)
- Moises: [ToolJunction](https://www.tooljunction.io/ai-tools/moises-the-musicians-app/company), [AppGoblin](https://appgoblin.info/apps/1515796612/trends), [Moises 2025](https://moises.ai/newsroom/company-milestones/2025-year-in-review)
- StarMaker: [AppGoblin](https://appgoblin.info/apps/com.starmakerinteractive.starmaker), [App Store](https://apps.apple.com/gb/app/id342138881)
- Vocal Image: [TechCrunch](https://techcrunch.com/2025/08/29/vocal-image-is-using-ai-to-help-people-communicate-better/), [Sacra](https://sacra.com/research/vocal-image), [AppGoblin](https://appgoblin.info/apps/1535324205), [App Store](https://apps.apple.com/us/app/vocal-image-ai-voice-coach/id1535324205)
- Simply Sing: [Adapty](https://adapty.io/paywall-library/simply-sing-my-singing-app/), [Similarweb sıralama](https://similarweb.com/top-apps/apple/music/top-grossing/), [Singing Carrots karşılaştırması](https://singingcarrots.com/blog/simply-sing-vs-singing-carrots-which-app-helps-you-sing-better/) (rakip kaynağı, taraflı olabilir)
- Appcompanist: [Adapty](https://adapty.io/paywall-library/appcompanist/)
- Vocalista: [ScreensDesign](https://screensdesign.com/apps/vocalista-vocal-training/)
- Sing Sharp: [Sensor Tower](https://app.sensortower.com/overview/772052329?country=US), [inceleme](https://www.bloomvocal.site/en/blog/sing-sharp-review-2026)
- Riyaz: [Inc42](https://inc42.com/company/riyaz/)
- Erol Singer's Studio: [appstor.io](https://appstor.io/app/erol-singers-studio-voice-lessons)
