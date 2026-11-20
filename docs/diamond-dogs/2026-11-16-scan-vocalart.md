# Diamond Dogs · Tarama · Vocalart · 2026-11-16

**Amaç:** Konservatuvar/güzel sanatlar lisesi özel yetenek sınavına hazırlanan öğrenciler (13–18) için günlük kulak, ritim, ezgi ve ses pratiği; ikinci kol koro modülü. **Ölçüt:** tanımsız (tarama anında).

**Kapsam:** `ios-kalite-denetimi` dalı (1.0.30; `main` 19 commit geride). lib, supabase, docs, ios, android; build/temp hariç.

## Karne

| Alan | Durum | Bulgu | Kanıt |
|---|---|---|---|
| Amaç–ürün uyumu | 🟡 | Sınav rotası ve 7 istasyonlu prova var; yakın iş büyük ölçüde ekrana bağlanmamış domain katmanlarına (teaching/human_review/social) gitti | `lib/trainer/exam/mock_exam.dart`, `lib/domain/teaching` import edilmiyor |
| Kullanıcı ve çekirdek yolculuk | 🔴 | 2/3/4 sesli tekrar "YAKINDA" placeholder, akor klasöründe 0 ses dosyası; tek ses/ezgi/ritim deneysel | `lib/trainer/koro/koro_hub.dart:261`, `assets/audio/piano/chords/` |
| Hedef kitleye uygunluk (13–18) | 🔴 | Bireysel tarafta yaş/veli onayı yok; koroda yalnız beyan + KVKK rızası; ₺99/ay gençlere uygun | `PRODUCT_SPEC.md:249`, `lib/choir/app/choir_text.dart:658` |
| Pazar ve farklılaşma | 🟡 | Türkçe özel yetenek odaklı rakip doğrulanmadı; "ses koçu" vaadi ölçülemiyor | `COMPETITOR_RESEARCH.md` (belge kaynaklı) |
| Gelir modeli | 🔴 | IAP paketi yok, `gateEnabled = false`, `hasPro` hep false | `lib/trainer/domain/pro_plan.dart:33` |
| Mimari ve sürdürülebilirlik | 🟡 | Ölçüm katmanı deterministik ve testli; `lib/app`+`lib/features` kabuğu yalnız testlerde; ilerleme tek cihaz JSON | `lib/app/resonia_app.dart:25`, `lib/trainer/state/trainer_store.dart:34` |
| Veri, güvenlik, gizlilik | 🟡 | Düz sır yok, RLS + pgTAP, hesap silme var; Google/Apple girişi kodda yok | `lib/choir/online/supabase_choir_backend.dart:28` |
| Yayın, operasyon, maliyet | 🔴 | CI yok, crash raporu yok, dal upstream'siz, origin 25 commit geride | `.github` yok |
| Ölçüm | 🔴 | Olaylar yalnız cihazda ve opt-in; D7/D30 ölçülemez | `lib/application/research_log.dart` |
| Mağaza ve politika | 🟡 | PrivacyInfo + mikrofon metni var; IAP, yaş derecelendirmesi, TestFlight yok | `RELEASE_READINESS.md:71` |
| Odak ve bitmemiş iş | 🟡 | 60 günde 74 commit, koro ~%22, belge yükü yüksek; cihaz/eğitimci/öğrenci kapıları açık | `RELEASE_READINESS.md:31,51-60` |

Koru: dürüst "ölçülmedi" disiplini · koro ödev→kayıt→şef döngüsü (bölüm lideri, kulaklık kapısı) · düşük fiyat + koro başına ödeme
En kritik 3 açık: (1) sınav çekirdeği eksik (akor kayıtları, doğrulanmamış ses puanı) (2) 13–18 yaş için yaş/veli onayı ve KVKK (3) sahaya çıkış altyapısı yok (ödeme, ölçüm, CI, TestFlight)

## Kararlar (kullanıcı, 2026-11-16)

- İlk gerçek kullanıcılar: kullanıcının kendi korosu (~35 korist).
- İlk sürüm davetli kapalı beta; sınav adaylarına açık yayın akor kayıtları, eğitimci onayı ve veli onayı akışı gelene kadar bekler.
- Ölçüm: opt-in anonim telemetri + crash raporu (7. gün dönüşü, haftalık aktif).
- Dağıtım: önce Apple/Google girişi eklenir, sonra TestFlight.
- Yedek: dal push edilir + `tool/quality_check.dart` çalıştıran basit CI.
- Odak: teaching/human_review/social domain işi ve eski `lib/features` kabuğu dondurulur.

## Riskler

- Sınav vaadinin çekirdeği (akor kayıtları, doğrulanmış ses puanı) koro pilotuyla kapanmaz, yalnız ertelenir.
- Sosyal giriş pilotu geciktirebilir; kodda yok, Supabase tarafı ayarı ayrıca doğrulanmalı.

## İlk adım

Dalı push et, quality_check CI kur, ardından Apple/Google girişini koro akışına bağla.
