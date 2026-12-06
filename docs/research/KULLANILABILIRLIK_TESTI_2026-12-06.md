# Vocalart — son kullanıcı anlaşılırlık testi (2026-12-06)

Method: design review only (detector not applicable, native platform)

**Kapsam:** iPhone 17 Pro simülatörü (iOS 26.5), debug build, temiz kurulum, Türkçe arayüz.
**Araçlar:** impeccable critique (Nielsen 10 sezgisi), cihaz etkileşimi (simülatör kontrolü), onboarding bakışı.
**Bu ne değildir:** Gerçek kullanıcı testi, gerçek cihaz/mikrofon testi ya da pilot değil. Ses kalitesi,
zorluk ve kulak ölçümü yargılanmadı (simülatörde sesi duyamıyorum; dinleme cevapları tahmindi).
AGENTS.md'deki cihaz, insan ve pilot kapıları açık kalıyor.

## Yürünen akış

Açılış → giriş seçenekleri (Hesapsız başla) → isim → hedef → seviye → dakika → plan özeti →
ilk ders (İki sesin yönünü bul, 2/4) → sonuç → Nefes → Bugün → Egzersizler (yol + serbest pratik) →
Gelişim → Profil/Ayarlar → Ses aralığı (giriş, izin reddi, dinleme, "Ölçülemedi", La3 tutma) →
Koro modu → geri. Ek kontroller: büyük Dynamic Type, karanlık tema, mikrofon izni ver/reddet.

## Nielsen puanı: 26/40

| # | Sezgi | Puan | Kısa gerekçe |
|---|---|---|---|
| 1 | Sistem durumunun görünürlüğü | 3 | Cevap geri bildirimi ve kontur çizgisi çok iyi. Öte yandan aynı anda iki sayaç var (1/4 ve ADIM 1/2) ve Kulak ekseninin ne zaman ölçüleceği söylenmiyor |
| 2 | Gerçek dünyayla uyum | 2 | Jargon: paket, XP, La3, tiz/pes, tam ses, Yürüyüşler, Araştırma ölçümü, "Sesin yönü ve temel vuruş" |
| 3 | Kullanıcı kontrolü ve özgürlük | 2 | "Şimdilik bitir" durmuyor, sıradaki adıma geçiyor. Nefes kendiliğinden başlıyor. Nefes ekranında 5 ayrı çıkış/durdurma kontrolü var |
| 4 | Tutarlılık ve standartlar | 2 | Profil sekmesi push edilen bir ekran açıp alt çubuğu gizliyor. 5 ile 6 çalışma çelişiyor. Davet "dosyası" ile "kodu" karışıyor. Aynı eyleme üç giriş noktası var |
| 5 | Hata önleme | 3 | Dinlemeden cevap verilemiyor (iyi) ama bu açıklanmıyor; düğmeler sessizce tepkisiz kalıyor |
| 6 | Hatırlamak yerine tanıma | 3 | Ay ve takvim ikonlarının etiketi yok. "İlk seçtiğin ana hedefin olur" kuralı gizli |
| 7 | Esneklik ve verimlilik | 3 | Serbest pratik ve orta düğme deneyimliye hızlı yol veriyor |
| 8 | Estetik ve sade tasarım | 3 | Görsel sistem tutarlı ve sakin. Bugün ekranı kalabalık, Nefes ekranında kontrol fazlalığı var |
| 9 | Hatadan kurtulma | 3 | Mikrofon reddi ve "Ölçülemedi" ekranları örnek nitelikte. Başarısız ilk dersin sonucu ise soğuk |
| 10 | Yardım ve belgeler | 2 | "Nasıl çalışır?" Ayarlar'ın en altında kalıyor. İlk kez görülen ekranlarda ne yapılacağı az anlatılıyor |

## Öncelikli sorunlar

### P1: doğrudan güven ya da kontrol kaybı

1. **"Bugünkü paket çalışması tamam" + yeşil tik, ilk ders geçilemedikten hemen sonra.**
   `packageDoneToday` bugün yapılan *herhangi* bir turu sayıyor (`trainer_store.dart` ~L467). Mantık bilinçli
   (günde bir tur), ama metin "başardın" diye okunuyor. Dürüstlük ilkesiyle çelişiyor.
   Öneri: "Bugünkü tur yapıldı · yarın tekrar" gibi sonucu değil, yapılmış olmayı söyleyen bir metin.
   Komut: `/impeccable clarify home_shell`
2. **"Şimdilik bitir" bitirmiyor.** `listen_choice_screen.dart` L478 `pop(true)` döndürüyor; bu da "Tamam"
   ile aynı sonuç. Paket akışında kullanıcı Nefes adımına taşınıyor. Etiket ile davranış aynı olmalı:
   ya gerçekten paketten çıksın ya da etiket "Sonraki adıma geç" olsun.
   Komut: `/impeccable harden package_flow`
3. **İlk dersin sonuç ekranı cezalandırıcı bir tonda.** "Ölçüt bu turda karşılanmadı", "Ölçüt (taslak)" ve ilk
   denemede "En iyin: 2/4" art arda geliyor; teşvik yok. Yeni başlayan biri burada uygulamayı bırakabilir.
   Ölçüt ve eşik değişmeden yalnız metin ve ton değişmeli (ör. "İlk tur bitti. Kulak ısınıyor; yarın tekrar
   deneyeceğiz").
   Komut: `/impeccable clarify listen_choice_screen`
4. **Nefes ekranı.** Kullanıcı başlatmadan başlıyor. Geri, Erken bitir, Duraklat, Şimdilik bitir ve Atla ve
   bitir olmak üzere 5 kontrolün anlamları çakışıyor. Öneri: "Başla" ile başlasın; kontroller Duraklat + Bitir
   olarak ikiye insin.
   Komut: `/impeccable distill breath_screen`

### P2: anlamayı yavaşlatan sürtünmeler

5. **İlk ders düzeni.** Örnek düğmeleri ("inceldi/kalınlaştı") neredeyse aynı görünen cevap düğmelerinin hemen
   üstünde duruyor. Dinlemeden cevap verilemiyor ama bu söylenmiyor. Örnekler gizlenince disk yer değiştiriyor.
   Öneri: örnekleri "Önce örnekleri dinle" başlıklı ayrı bir blokta göster; cevapları dinlemeden önce
   pasif görünümde ve açıklamalı göster.
   Komut: `/impeccable layout listen_choice_screen`
6. **Jargon.** paket, XP, La3, "Tizde sınırım bu, pese geç", "Aralarında bir tam ses var", Yürüyüşler,
   "Araştırma ölçümü", "Sesin yönü ve temel vuruş". Yeni başlayana ilk görüşte tek satırlık açıklama ya da
   gündelik karşılık gerekiyor (ör. tiz → ince, pes → kalın; La3 → "rahat bir orta nota").
   Komut: `/impeccable clarify`
7. **Onboarding'de tekrar ve gizli kural.** "Yeni başlıyorum" hem hedef hem seviye adımında soruluyor ve bu
   tekrar plan özetinde de görünüyor. Hedef adımında 6+ seçenek var; "ilki ana hedefin olur" kuralı görünmüyor.
   İsim adımında, isim yazılmadan önce ana mavi düğme "Şimdilik atla" oluyor.
   Komut: `/impeccable onboard onboarding_flow`
8. **Görsel hata: "Ana" rozeti hedef kartında alt yazının üstüne biniyor** ("ön bilgi" kırpılıyor).
   Komut: `/impeccable polish onboarding_flow`
9. **Sayı çelişkisi.** Yol kartında "0/5 çalışma geçildi · sonunda kontrol" (`level_path.dart` L234), paket
   akışında "Bu seviyedeki 6 çalışmayı gör" (`package_flow.dart` L1500). Birini seçmeli ya da "5 çalışma +
   1 kontrol" diye açık yazmalı.
   Komut: `/impeccable clarify level_path`
10. **Navigasyon tutarsızlığı.** Profil sekmesi geri oklu bir "Ayarlar" sayfası açıp alt çubuğu gizliyor;
    diğer sekmeler bunu yapmıyor. Profil kartında kullanıcının adı yerine "Vocalart" yazıyor.
    Komut: `/impeccable harden settings_tab`
11. **Bugün ekranı.** Aynı eyleme üç giriş var (Devam et · Nefes, orta oynat düğmesi, Şimdi hapı).
    2 dakikalık Nefes'in yanında "~10 dk" yazıyor. Ay ve takvim ikonları etiketsiz. Kaydırınca içerik durum
    çubuğunun altına giriyor ("Bugün 2 adım" saatle çakışıyor).
    Komut: `/impeccable distill home_shell`
12. **Büyük yazı boyutu (Dynamic Type, erişilebilirlik büyük).** Metin ölçekleniyor, ancak Bugün satırları
    ("Bugünkü paket ç…", "adım adı…") ile Seri ve Egzersiz seç kartlarının başlıkları kesiliyor.
    Komut: `/impeccable adapt home_shell`
13. **Koro boş durumu.** Gövde metni "davet dosyasını açarak" diyor, düğme "Davet kodum var" diyor.
    Komut: `/impeccable clarify`

### P3: küçük notlar

14. "Çalışma aralığım" ile "Ses aralığım" isimleri çok benziyor; farkları ilk bakışta anlaşılmıyor.
15. Ses aralığı girişinde "Biliyor musunuz?" başlığı (`first_time_tip.dart` L80) hem "siz" diye hitap ediyor
    hem de nasıl yapılır adımlarına uymuyor. "Nasıl yapılır" ya da "Başlamadan önce" daha uygun.
16. Kilit ve "?" ikonları mavi zemin üstünde koyu çizgiyle çiziliyor; kontrast düşük.
17. Logodaki koli bantlı nota "sessize alınmış" diye okunabilir.
18. Karşılama ekranında ilk ~4 saniye değer cümlesi görünmüyor; parçacık kelimeler var, vaat yok (debug build
    açılış süresi de buna ekleniyor).
19. Dil sistem dilinden geliyor (İngilizce sistemde İngilizce açılıyor). Doğru davranış, ama Türkçe pazar için
    karşılama ekranında dil seçimi düşünülebilir.
20. Uygulama karanlık temada sistem ayarını izlemiyor, kendi düğmesini kullanıyor. Karanlık palet iyi
    görünüyor.
21. Gelişim'de 4 kulak sorusundan sonra bile tüm eksenler "ölçülmedi". Bu dürüst ve doğru, ama "Kulak ekseni
    X turdan sonra ölçülür" gibi bir ipucu eksik.

## Güçlü yanlar (korunmalı)

- Cevap geri bildirimi: kontur çizgisi, "Doğrusu: Kalınlaştı", net yeşil/kırmızı.
- İsim çipleri, dakika kadranı ve "Planın kuruldu" özeti sıcak ve anlaşılır.
- Mikrofon izni reddi ekranı: neden, Ayarları aç, Tekrar dene. Örnek bir kurtarma ekranı.
- Ses aralığı "Ölçülemedi" durumu dürüst ve iki net çıkış sunuyor. Dinleme ekranındaki "Yalnız gösterge; ses
  kalitesi ölçümü değildir." notu doğru beklenti kuruyor.
- Ölçüldü/ölçülmedi ve Taslak etiketleri tutarlı. Kaldırılmamalı; yalnız ifadeleri sadeleşebilir.
- Görsel sistem tutarlı; Koro modu ayrı ve net bir kabuk olarak ayrışıyor.

## Persona yürüyüşleri

- **Jordan (ilk kez kullanan, acelesi var):** Onboarding'i geçiyor. İlk derste örnek ve cevap düğmelerini
  karıştırıyor, 2/4 alıyor, soğuk sonuç ekranını görüyor. "Şimdilik bitir"e basınca Nefes'e düşüyor, sonra
  ana ekranda "tamam ✓" görüyor. Kafası karışıyor: geçtim mi, kaldım mı?
- **Casey (dikkatli, her şeyi okuyan):** "paket", "XP", "Araştırma ölçümü", "tam ses" gibi terimlere takılıyor.
  5/6 çelişkisini fark ediyor. Profil'in alt çubuğu gizlemesine şaşırıyor.
- **Konservatuvar adayı:** Serbest pratikteki yol sayıları ve Seviyemi bul işine yarıyor. Ana ekrandaki tekrar
  eden giriş noktaları hızını kesiyor.
- **Günlük alışkanlık kuran öğrenci:** Seri, hatırlatma kartı ve dakika kadranı işine yarıyor. Ancak "tamam"
  mesajı yanlış başarı hissi verip ertesi günün motivasyonunu bozabilir.

## Bilişsel yük ve duygu yolculuğu

Onboarding'de yük düşük ve ton sıcak. İlk derste yük ani yükseliyor (örnek/cevap ayrımı, iki sayaç). Duygu
eğrisinin en düşük noktası ilk sonuç ekranı + Nefes'in kendiliğinden başlaması. Ana ekranda yanlış bir "tamam"
rahatlığı geliyor. Kritik an ilk 3 dakika: düzeltmelerin çoğu buraya yoğunlaşmalı.

## Test edilmedi

Seviyemi bul, dikte, meydan okuma, sınav, Planı gör, üyelik/ödeme duvarı, e-posta/Apple/Google girişi,
İngilizce arayüz, Türkçe karakterli isim girişi (simülatörde ASCII yazıldı), Koro davet/kurma akışı,
bildirim izni, gerçek cihazda ses çalma ve mikrofon ölçümü, gerçek insanlarla görev testi.

## Sınırlar

Bu, tek bir değerlendiricinin simülatörde yaptığı sezgisel incelemedir. Gerçek kullanıcıların nerede
takıldığını ancak 5–6 kişilik moderasyonlu bir görev testi (ör. "ilk dersi bitir ve bugün ne yaptığını
anlat") doğrular. Bu raporun hiçbir bulgusu cihaz, mikrofon, eğitimci ya da pilot kapısını kapatmaz.
