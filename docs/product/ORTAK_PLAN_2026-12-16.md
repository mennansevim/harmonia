# Vocalart ortak plan (ChatGPT analizi + Claude incelemesi)

16 Aralık 2026 · Durum: **öneri, onay bekliyor** · Üretim kodu değişmedi.

Girdi: `VOCALART_YENILEME_ANALIZI.md` (ChatGPT, 16.12.2026; repoda yok, kullanıcının
Downloads klasöründe). Tasarım yönleri A/B/C, ortak egzersiz iskeleti ve tema
toparlama kullanıcı kararıyla kapsam dışı. Mevcut görünüm kalıyor.

## 1. Hemfikir olduklarımız

| Konu | Kanıt |
|---|---|
| İlk derste hata anı öğretmiyor: yalnız aynı soru yeniden dinleniyor, seçilen yönle karşılaştırma yok | `listen_choice_screen.dart` (`replayAfterAnswer`) |
| "%50" doğruluk oranı sanılabilir; aslında "iki günden biri tamam" | `package_flow.dart:1836`, `stepPercent` |
| "Paket adımıyla başla" iç dil | `home_shell.dart:1111` |
| İlk ses; karşılama, isim, hedef, düzey ve süreden sonra geliyor | `onboarding_flow.dart:47` |
| 9–12 aylık sınav kursu denemez; plan tahmini 10–13 hafta | `PAKET_PROGRAMI_2026-12-03.md` |
| Asıl eksik insan ve cihaz kanıtı: 355 satırın 354'üne bakılmamış | öğretmen çıktısı, 15.12 |
| Büyük dosyaları bölmek ve ulaşılmayan kodu silmek şimdi öncelik değil | – |

## 2. ChatGPT'nin kaçırdıkları

**2.1 Program açıkken egzersiz kataloğuna ve Konservatuvar denemesine giriş yok.**
Egzersizler yalnız programı gösteriyor. Kataloğu açan tek kod, program tamamen bitince
çıkan ekranda (`package_flow.dart:1404`); deneme sınavı da yalnız katalogda. "Serbest
pratik" satırı 6 Aralık'ta `d3b490f` ile bilerek kaldırıldı. Günlük, kataloğun Bugün ve
hafta planından açılacağını söylüyor, ama kodda o girişler yok: hafta planındaki ad düz
metin. Tek tek beceriler hâlâ açılabiliyor (Gelişim önerisi 10 cevaptan sonra, Bugün'ün
zayıf beceri adımı). Program herkeste kendiliğinden açık; kataloğa tek yol "Programı bırak".

**2.2 Programdaki melodik dersler sinüs tonuyla çalıyor.** Yön, ezgi şekli, aralık,
derece, dizi, karma tur ve ezgi diktesi `renderTonePair` / `renderToneSequence`
üzerinden saf sinüs üretiyor (`pcm16_wav.dart:105`). İzinli piyano kayıtları (31 nota,
Mi1–Sol5) uygulamada var ve eski ders yolunda kullanılıyor.

**2.3 Türkçe sınav uygulamaları artık var.** Apple'ın açık arama servisi, TR vitrini,
16.12.2026. Dönüş sırası telefondaki arama sırası değildir. Özellikler geliştirici
beyanıdır, denenmedi.

| Uygulama | İlk yayın | Değerlendirme | Beyan |
|---|---|---:|---|
| [KulakApp](https://apps.apple.com/tr/app/id6761266705) | 07.04.2026 | 15 | 480 soru, 1–4 ses tekrarı, GSL ve konservatuvar |
| [Solfexa](https://apps.apple.com/tr/app/id6785537671) | 19.08.2026 | 3 | Solfej, bona, öğretmen ödevi |
| [Kulak Eğitimi — Yetenek Sınavı](https://apps.apple.com/tr/app/id6814007853) | 23.09.2026 | 0 | Tek ses, çift ses, akor, ezgi ve ritim belleği |
| [Müzik Prova](https://apps.apple.com/tr/app/id6793330523) | 01.11.2026 | 1 | Sınav biçiminde puanlama |
| [Müzik 101](https://apps.apple.com/tr/app/id6819754452) | 03.11.2026 | 2 | Bir–dört ses, ezgi, ritim, deneme sınavı |

`COMPETITOR_RESEARCH.md:28` ve `marketing/vocalart/02-competitors.md:43` içindeki
"Türkçe sınav uygulaması doğrulanamadı" bilgisi eskidi. Alan boş değil ama çok yeni.
"Konservatuvar hazırlık" aramasında yalnız iki uygulama döndü. Arama hacmi bilinmiyor.
"Konservatuvar" aramasında dönen Müzik Dersim, Akoria ve Kulak Testi (17, 17, 81
değerlendirme) incelenmedi.
Tablodakilerin en az ikisi çok sesli tekrarı öne çıkarıyor. Bizde o bölüm kayıt beklediği için kapalı.

**2.4 Ölçüm olaylarının çoğu hiç üretilmiyor.** Kayda geçenler: açılış, kurulum bitişi,
günlük adım bitişi, aralık kartı ve ödeme ekranı. `exerciseStarted` ve
`exerciseFinished` tanımlı ama çağrılmıyor. Kayıt yalnız izin verenin telefonunda kalıyor.

**2.5 Kod, cihaz testinden hızlı birikiyor.** Yol haritasındaki 120 Aralık kaydının
yaklaşık 50'si cihaz kontrolü açık diye bitiyor. 13–15 Aralık'taki 12 kod işinden 5'i,
yayındaki uygulamadan açılmayan ses laboratuvarı ve akor tanısına gitti.

**2.6 Sonuç metni ikinci günü söylemiyor.** "Bu adımı geçmek için bir turda ölçüte
ulaşman yeterli" (`listen_choice_screen.dart:613`) diyor. Sonraki adıma geçmek için doğru, ama
adımın bitmesi için ikinci temiz gün gerektiği burada yazmıyor.

## 3. ChatGPT'den ayrıldığım yerler

- **"İncelip kalınlaşma" yönergesi:** 9 Aralık kararıyla ekranda yalnız tiz/pes var.
  Öneri: "Sesin ne kadar gür olduğuna değil, ikinci notanın tiz mi pes mi olduğuna
  kulak ver."
- **"Konservatuvar hazırlık" aramasını ertelemek:** Doğrudan rakipler tam orada ve az.
  Yalnız çalışan özellikleri söyleyerek şimdiden hedefleyelim. Sınava yeterlilik sözü yok.
- **"Solfej" ikinci hedef olmasın:** Bu aramada 1.067 değerlendirmeli bir nota okuma
  uygulaması dönüyor, bizde nota okuma yok. Öneri: "kulak eğitimi", "yetenek sınavı
  müzik", "konservatuvar hazırlık".
- **Testler:** ChatGPT çalıştıramamıştı. Commit'lenmemiş mevcut hâlde kalite kontrolü
  16.12'de geçti: 3081 test, 10 atlanan, 0 hata; biçim ve analiz temiz.

## 4. Plan

| Dilim | İş | Kim | Bitti sayılır |
|---|---|---|---|
| **0 · Zemin** | Bekleyen işi konularına göre yerelde commit'le: 100 değişen dosya ve yeni kaynak, test, `web/` ve `assets/today/` dosyaları. Dışarıda kalır: `client_secret_*.json`, `.mcp.json`, `.claude/`, `.agents/`, `generated_images/`, büyük görsel, PDF ve zip dosyaları. `client_secret_*.json` dosyasını `.gitignore`'a ekle. Codex otomasyonunu duraklat | Claude; otomasyon kullanıcıda | Temiz bir kopyada testler yeşil |
| **1 · Serbest çalışma** | Kataloğa ve Konservatuvar denemesine giriş ver; yeri karar 1'e bağlı. Program seçimi ve ilerleme değişmesin | Claude | Program açıkken iki dokunuşta deneme sınavı; testi var |
| **2 · İlk ders** | (a) tiz/pes yönergesi (b) yanlıştan sonra doğru ve seçilen yön arka arkaya, puansız (c) "%50" yerine "1/2 gün tamam" ve ikinci günü de söyleyen sonuç metni (d) "Sıradaki dersin" (e) ilk turda sade sonuç, karar 2'ye bağlı | Claude | TR/EN, açık/koyu, 320/390 px; puan aynı |
| **3 · Öğretmen dinlemesi** | Aynı ilk ders üç hâlde: bugünkü, piyanolu, daha yavaş ve geniş aralıkla başlayan. İnceleme panosunda yan yana. Pano henüz yalnız bu Mac'te açılıyor; internete koymak ayrı izin ister | Claude hazırlar, öğretmen dinler | En az iki öğretmenin yazılı notu |
| **4 · Dersin sesi** | Öğretmen onaylarsa programı piyanoya geçir. Geçilen adımlar ve seviyeler kalır. Yeni sesle ölçülen sonuçlar ayrı içerik sürümüyle tutulur, eskilerle karıştırılmaz | Claude | Eski kaydın açıldığını gösteren test |
| **5 · Cihaz günü** | Biriken cihaz maddelerini tek, kısa listeye indir. iPhone ve Android'de perde, alkış, kesinti | Claude listeler, kullanıcı dener | Her madde geçti/kaldı |
| **6 · Ölçüm** | Ders başladı/bitti olaylarını üret. Onaylı gönderim karar 4'e bağlı | Claude; canlı veritabanı izni ayrı | İlk gerçek D1/D7 |
| **7 · Mağaza** | Rakip belgelerini güncelle, adı ve anahtar kelimeleri sınav aramasına göre yaz, herkese açık yayına hazırlan | Birlikte | Yayın kararı |

0–2 birbirini izler ve başka kimseyi beklemez. 3 ve 5 aynı anda yürüyebilir.

## 5. Kullanıcının kararları

1. **Katalog girişi nerede olsun?** Öneri: Egzersizler'de seviye listesinin altında
   "Serbest çalışma" satırı. Diğer yol 6 Aralık niyetini tamamlamak: giriş Bugün ve hafta
   planından.
2. **İlk turda "Doğruluk ve süre / Sıralamaya katıl" kartı gizlensin mi?** Sıralama
   onaylı bir özellik. Öneri: yalnız ilk turda ve ölçüte ulaşılmayan turlarda gizle.
3. **Açılışta önce ses, sonra sorular?** Akışı değiştiriyor. Öneri: 2. dilim
   denendikten sonra karar ver.
4. **Kullanım ölçümü nereye gitsin?** Öneri: Rotori'deki gibi kendi Supabase'iniz;
   açık onayla, ses, isim ve serbest metin olmadan. Yeni tablo ayrıca izin ister.
5. **2/3/4 sesli kayıtlar ne zaman?** Kural değişmiyor, bölüm kayıt gelene kadar kapalı.
   Sınav kitlesi öncelikse en değerli içerik bu. Liste hazır:
   `AKOR_KAYIT_LISTESI_2026-11-15.md`.

## 6. Yapmıyoruz

Yeni tasarım, yeni paket, yeni durum yönetimi, toplu kod silme, puan veya tolerans
değişikliği, satışın açılması, 9–12 aylık sınav vaadi.

## 7. Sınırlar

Kod okundu ve testler çalıştı. Uygulama bu incelemede cihazda veya simülatörde
açılmadı. ChatGPT'nin mağaza fiyatları yeniden kontrol edilmedi. Sinüs sesin öğrenmeyi
zorlaştırdığı kanıtlanmadı, bu yüzden 3. dilim öğretmene soruluyor.
