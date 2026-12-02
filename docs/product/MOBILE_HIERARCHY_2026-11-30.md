# Resonia — Mobil bilgi hiyerarşisi, ilk dilim

## Mevcut ekran ve yol envanteri

| Ekran | Önceki içerik / tekrarlanan yol | Bu dilimdeki karşılığı |
|---|---|---|
| Bugün (`HomeShell` → `PlayTab`) | Selamlama, Bugün/Yarın/Hafta, seans seçimi, adımların altında başlat, son beceri, hızlı egzersizler, seri/hafta/XP, hatırlatma ve koro gündemi | Sıradaki adım + ilerleme + başlat, ardından adım listesi. İkincil yollar metin bağlantısı. Hatırlatma ve koro gündemi korunur. |
| Plan ve çalışma düzeni | Bugün gövdesine dağılmış tercihler, rutin ve kısa yollar | Bugün'den tek bağlantıyla açılır. Bugün/Yarın/Hafta, seans süresi, son beceri, hızlı egzersizler ve çalışma düzeni. Store değişince yeniden çizilir. |
| Egzersizler (`KoroHub`) | Büyük selamlama + haftalık takvim; kategoriler, kaldığın yer, beceri yolları, tekrar, ses aralığı, deneme | Kompakt başlık + kategori seçimi + katalog. Kaldığın yer mevcut belirgin devam yolu; diğerleri liste satırı. |
| Gelişim (`StatsTab`) | Geçmiş, sonuçlar, beceri ve seri ayrıntıları | Bu dilimde değiştirilmedi. Geçmiş/sonuçların ana hedefi olmaya devam eder. |
| 7 günlük plan (`WeekPlanScreen`) | Hem Bugün içi sekmeden hem ayrı bağlantıdan erişim | Ayrı bağlantı korunur; zaman sekmeleri ayrıntı ekranına taşındı. Yarın taslağı hâlâ erişilebilir. |
| Beceri (`SkillScreen`) | Bugün hızlı kart, son beceri, katalog satırı | Katalog ana seçim yolu; mevcut hızlı kartlar ayrıntı ekranında korunur. |
| Ders (`LessonFlow`) | Bugün adımı, katalog devam satırı, beceri yolu | Aynı yönlendirmeler ve eğitim/ölçüm davranışları. |
| Profil / ayarlar | Üst düğmeler | Korundu. |
| Koro | Mod çubuğu ve yaklaşan etkinliğe göre açılış | Bu dilimin dışında; davranış değiştirilmedi. |

## Görsel karar

Mevcut `TC` mavi/beyaz/lacivert belirteçleri ve `TT` tipografisi kullanılır.
`StudyPageHeader` iki ekranın başlığını, `StudyDetailLink` ikincil geçişleri
birleştirir. Küçük maskot avatarı mevcut kullanıcı tercihine bağlı kalır.
Büyük yazıda bağlantı metni ve mod/alt sekme etiketleri sarılır. Ayrıntı ekranındaki zaman
seçicisi de satıra sığmadığında alta geçer; başlıklar kesilmez.
Bugün'ün baskın eylemi sıradaki çalışmayı başlatmak; Egzersizler'in işi
kategoriden çalışma seçmektir. Kataloğa yapay bir ikinci Başla düğmesi eklenmedi.

## Korunan sınırlar

`todaySteps`, `beginTodayRoute`, tamamlanma kontrolleri, seans seçimi,
puan/tolerans, kayıt, izin, katalog açma callback'leri değiştirilmedi.
Kapalı 2/3/4 ses kayıt rotası açılmadı. Veri taşınması/silinmesi, sunucu
yazımı, commit, push veya deployment yok. Gelişim ve koro akışları değişmedi.

## Görsel kanıt ve doğrulama

Görseller `design-exports/mobile-hierarchy-2026-11-30/before/` ve `after/`
altında, Flutter widget render'larıdır. Aynı sabit saat ve örnek Deniz hesabı,
sessiz ses adapter'ı, bellek deposu kullanıldı; gerçek öğrenci verisi değildir.
390×844 ve 320×640 mantıksal piksel, yazı ölçeği 1 ve 2 kontrol edilir.
Başlık ve ilk görünüm dışında sayfaların sonuna kadar kaydırma da test edilir.

Ön kontrolün 320 / 2 ölçekli Bugün ekranında başlat düğmesi henüz oluşturulmuş
widget alanında bulunmadığından test durdu; bu bir taşma tespiti değildir.
Bu kombinasyonun önceki Egzersizler görseli yoktur. Karşılaştırmalar iki
sürümde de mevcut olan 390 / 1 görsellerini kullanır.

Yeni testler boş geçmiş/tekrar listesi ve hazırlığı bitmiş gün durumunu;
başlat düğmesinin devre dışı olmasını, ayrıntı ve katalog erişiminin sürmesini,
yalnız gezinmenin puan veya ders tamamlanması üretmemesini kontrol eder.
Mevcut ders/atlama, seans, tekrar, haftalık plan, gece yarısı güncelleme ve
katalog testleri yeni ayrıntı girişine uyarlandı.

Fiziksel iOS/Android, gerçek mikrofon, VoiceOver/TalkBack ve kullanıcı
kullanılabilirlik pilotu bu çalışma kapsamında doğrulanmadı. Render ve kod
testleri bunların yerine geçmez. Komut sonuçları IMPLEMENTATION_LOG'dadır.

Son kalite kapısı: `dart tool/quality_check.dart` exit 0; 2372 geçti,
9 atlandı; 671 dosya format temiz, statik analiz temiz.
