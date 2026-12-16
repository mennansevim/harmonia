# Vocalart marketing paketi

**Tarih:** 2026-12-05 · **Durum:** taslak; hiçbir şey yayınlanmadı, gönderilmedi, commit edilmedi. `site/index.html` değişmedi.
İki oturumda üretildi: ASO oturumu (00, 03) ve tam paket oturumu (01, 02, 04–13, 99). Yayın sırası: **TR + global aynı gün**.

## Dosyalar

| Dosya | İçerik |
|---|---|
| [00-varsayimlar.md](00-varsayimlar.md) | Kullanıcı kararları (iki tur) ve varsayımlar |
| [01-product-context.md](01-product-context.md) | İddia durumu tablosu, konumlandırma, 5 persona, JTBD, değer önerisi, mesaj hiyerarşisi, araştırma planı |
| [../../.agents/product-marketing.md](../../.agents/product-marketing.md) | Marketing skill'lerinin okuduğu bağlam (v1). `.agents/product-marketing-context.md` yalnız buraya işaret eder |
| [02-competitors.md](02-competitors.md) | Karşılaştırma tablosu, boşluklar, "vs" sayfa fikirleri, battle card |
| [03-aso.md](03-aso.md) | ASO (Set A/B, TR + EN, en-GB alanı); [03-aso-tam-paket-taslagi.md](03-aso-tam-paket-taslagi.md) eski taslak, yalnız referans |
| [04-landing-copy.md](04-landing-copy.md) | vocalart.app teşhisi, hero, 4 eksen, konservatuvar, koro, veli, SSS, `/range` |
| [05-paywall-pricing.md](05-paywall-pricing.md) | Paketler, paywall metni, çocuk-güvenli kurallar, koro/Plus seçenekleri, maskot satışı |
| [06-onboarding.md](06-onboarding.md) | Mevcut ve hedef ilk 60 sn, aktivasyon tanımı, veli onayı metinleri |
| [07-range-card-viral.md](07-range-card-viral.md) | Kart döngüsü, kart/paylaşım metinleri, haftalık yeniden test, davet |
| [08-ugc-social.md](08-ugc-social.md) | Hook bankası, 30 günlük takvim, üretici brief'i ve ödeme, founder serisi, 3 Spark Ads |
| [09-choir-b2b.md](09-choir-b2b.md) | Agora Voice pilotu → vaka çalışması, satış kiti, demo, affiliate, soğuk e-posta |
| [10-launch.md](10-launch.md) | Hazırlık kapıları, faz planı, L günü, Product Hunt, Reddit, dizinler, basın |
| [11-content-seo.md](11-content-seo.md) | İçerik sütunları, ilk 10 makale, programmatic SEO, AI arama, ücretsiz web aracı |
| [12-lifecycle.md](12-lifecycle.md) | Hoş geldin, deneme, alışkanlık/tekrar push'ları, geri kazanma |
| [13-analytics.md](13-analytics.md) | Olaylar, KPI ↔ GROWTH kapıları, UTM/attribution, ilk 5 A/B testi |
| [99-30-gun-plan.md](99-30-gun-plan.md) | 4 haftalık plan, yayın öncesi/sonrası ayrımı |

## İlk 5 iş

1. **Cihaz pitch doğruluk testi** (iPhone + 2 Android, Agora Voice ile). Yayın, ASO Set A/B ve kartın reklamda kullanılması buna bağlı.
2. **Analitik sağlayıcı kararı** (öneri PostHog) ve 13 §1 olayları. Olmadan hiçbir karar kapısı ölçülemez.
3. **Agora Voice pilot mutabakatı + izin formu.** Tohum kullanıcılar, ilk gerçek müşteri dili, vaka çalışması.
4. **Kart link/QR + `/range` sayfası** (domain, AASA, assetlinks). Viral döngünün kırık halkası.
5. **Landing'i yeni konuma göre yenile + bekleme listesi** (04). Bugünkü sayfa koro odaklı ve CTA'sız.

## Tüm `[DOLDUR]` ve karar alanları

**ASO oturumundan (03):** §1.1 TR ve US arama hacmi + zorluk (konservatuvar/konservatuar yazımı) · §2.5 yayın sürümünün özellik listesi · §2.6 Apple yaş derecelendirmesi / Kids kategorisi kararı · §3.3–3.4 Play hedef yaş grubu + SDK uygunluk kontrolü · §6 yayın sonrası gerçek yorum sayısı ve ortalaması.

**Tam paketten:**
- 01: F0 cihaz doğruluk sonucu; pilot sonrası şef cümlesi. `.agents`: gerçek müşteri alıntıları; Agora Voice'un adının anılması için izin.
- 02: rakip tablosunun kontrol tarihi.
- 04: satış açılınca fiyatlar.
- 05: hangi maskot çizimlerinin onaylı olduğu; maskot fiyatı (karar); 13 altı satın alma kuralı (ürün kararı).
- 06: —
- 07: paylaşım başına install, haftalık yeniden test ve davet oranları (ölçüm sonrası); 13 altı "velinle paylaş" (ürün kararı).
- 08: L günü tarihi; kurucu adı ve "neden" hikâyesi; pilot sonrası gerçek gönderi.
- 09: vaka çalışmasının tüm alanları (şef başlığı, sayılar, izinli alıntı); affiliate komisyon oranı ve öğrenci teklifi; koro federasyonu/festival listesi.
- 10: L günü; `parent-consent` deploy durumu; TR koro dernekleri listesi; kurucu sözü ve şehir bilgisi.
- 11: arama hacmi verisi; konservatuvar içeriklerini gözden geçirecek eğitimci; doğrulanmış kılavuzu olan okullar.
- 12: pazarlama e-postası aracı + İYS entegrasyonu; mağaza grace period ayarı; veliye aylık özet (ürün kararı).
- 13: aktivasyon hedefi (ilk cohort sonrası).
- 99: Spark Ads bütçesi; araç maliyetleri.

**Hukuki teyit gereken yerler:** influencer beyanı (08 §0), ticari e-posta/İYS ve soğuk e-posta (09 §0, 12 §0), kurum faturalı satış Apple 3.1.3(c) (05 §6, 09 §0), affiliate vergi (09 §4), web aracında e-posta toplama ve yaş (11 §5), 13 altı puan isteme (eski taslak), karşılaştırmalı reklam (02 §4).

## Kural ihlali riski taşıyan noktalar

- **Cihaz doğruluğu doğrulanmadan aralık testi ana kanca:** ASO Set A, Spark Ads, "Ses aralığımı ölçtüm" hook'u. Kapı geçmezse Set B ve kulak eğitimi önde (03, 08 §0).
- **"Voice type test" anahtar kelimesi ve "bariton sanıyordum tenor çıktım" formatı:** GROWTH_ROADMAP öneriyor, ürün ses tipi atamıyor. Dışarıda bırakıldı; 08'de "aralığımı ölçtüm, şefime sordum" ile değiştirildi.
- **"İlk basamak ücretsiz" dili:** satış ve kilit kapalıyken yanıltıcı. 04'te "bugün tüm çalışmalar ücretsiz" ile ayrıldı; satış açılınca değişir.
- **"10 dakika":** PRODUCT.md "around 10 minutes" diyor, ama günlük süre seçilebilir (3/8/15 dk). Landing ve videolarda "günde 10 dakika" geçiyor; ASO "kısa/birkaç dakika" diyor. Tek ifadeye karar verilmeli.
- **Konservatuvar dili:** "sınava hazırlık" denir; "sınavı geç", okul adıyla resmî eşdeğerlik ve garanti yok. Deneme sınavı "puansız".
- **Ekran görüntüleri:** `design-exports/` örnek veri; mağazaya gerçek build çekimi (Apple 2.3.3). Lig görüntülerinde gerçek ad yok.
- **Plus, AI koç, akor kayıtları:** canlı değil; hiçbir metinde mevcut gibi anlatılmamalı.
- **Koro kayıtları ve koristler:** pazarlamada yalnız ayrı yazılı izinle. Vaka çalışması alıntısı `[DOLDUR]` kalmalı.
- **Reşit olmayanlar:** 18 altı ücretli üretici yok; ücretli hedefleme 18+; 13 altına reklam yok; paywall'da geri sayım/sahte indirim yok; 13–17'ye pazarlama e-postası yok.
- **Rakip adları:** yalnız web karşılaştırma sayfalarında, tarihli; mağaza metadata'sı ve reklam başlıklarında yok.
- **Yorum isteme:** ödül/XP karşılığı yok, olumsuz turdan sonra yok.
- **Rakamlar:** 13'teki yüzdeler GROWTH hedefleri, sonuç değil; hiçbir yerde kullanıcı sayısı, puan, doğruluk oranı veya testimonial yok.
