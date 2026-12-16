# VoiceOver kontrol listesi: dogfood düzeltmeleri (2026-12-07)

Bu liste, 1.0.52 dogfood raporundaki düzeltmeleri gerçek bir iPhone'da
VoiceOver ile denemek için. Widget testleri ve simülatör bu denemenin
yerine geçmez. Yaklaşık 10 dakika sürer.

## Hazırlık

1. **Kurulum** (birini seç):
   - **TestFlight:** Bu değişiklikleri içeren yeni derleme yüklendikten
     sonra. Yükleme için ayrıca izin gerekiyor.
   - **Doğrudan:** iPhone bağlıyken (kablolu ya da aynı ağda) repo kökünde
     `flutter run --release -d 00008110-000574E00E8A401E` komutunu çalıştır.
     Dikkat: Bu kurulum TestFlight sürümünün yerine geçer. İmza farklıysa
     iOS eski uygulamayı verisiyle birlikte silebilir.
2. **Temiz başlangıç:** Uygulamayı silip yeniden kur. Dil olarak Türkçe'yi
   seç, sonra "Hesapsız başla"ya dokun.
3. **VoiceOver'ı aç:** Ayarlar → Erişilebilirlik → VoiceOver. Erişilebilirlik
   Kısayolu'na VoiceOver'ı eklersen yan tuşa üç kez basarak açıp
   kapatabilirsin.

VoiceOver hareketleri:

- **Sağa/sola kaydır:** sonraki/önceki öğe
- **Çift dokun:** odaktaki öğeyi etkinleştir
- **Tek parmakla yukarı/aşağı kaydır:** ayarlanabilir kontrolün değerini
  değiştir
- **İki parmakla yukarı kaydır:** ekranı baştan okut

## 1. Hedef ekranı (kurulum 2/4)

- [ ] "Sesimi hazırlamak" kartına odaklan. Duyman gereken: "Sesimi
      hazırlamak, Nefes, isteğe bağlı ısınma, nota dersi ve ses adımı,
      **düğme**". **"Anahtar" (switch) ya da "devre dışı" duymamalısın.**
- [ ] Çift dokun. Kart seçilmeli ve "**Seçili**" ile "Ana hedef"
      okunmalı. Kartın içindeki "Rotadaki ses ısınması taslak: eğitimci
      onayı bekliyor…" notu da okunmalı.
- [ ] Tekrar çift dokun. Seçim kalkmalı, "Seçili" okunmamalı.
- [ ] "Bir korodayım…" kartı da "düğme" olarak okunmalı ve çift dokununca
      seçilmeli. Bu kartın seçimini kaldır.
- [ ] Son olarak "Sesimi hazırlamak"ı seçili bırak ve "Devam"a dokun.

## 2. Seviye ve süre (3/4 ve 4/4)

- [ ] "Yeni başlıyorum" kartı "düğme" olarak okunmalı. Çift dokununca
      "Seçili" okunmalı ve "Devam" etkinleşmeli.
- [ ] Süre olarak "10 dk"yı seç ve "Devam"a dokun.

## 3. Plan özeti

- [ ] Özette "Isınma: İsteğe bağlı · taslak, eğitimci onayı bekliyor"
      satırı okunmalı.
- [ ] "Ana sayfaya git"e çift dokun.

## 4. Bugün ekranı

- [ ] Liste başlığı "Bugün 3 adım · 1 isteğe bağlı" diye okunmalı.
- [ ] Listede "Ses ısınması. İsteğe bağlı · taslak, eğitimci onayı
      bekliyor" satırı olmalı.
- [ ] Alttaki iki kısayola sırayla odaklan ve **çift dokun**:
  - [ ] "Seri: …" Seri takvimini açmalı. Geri dön.
  - [ ] "Hızlı pratik: Kulak, ses, ritim, sınav" okunmalı; "Hızlı pratik"
        iki kez okunmamalı. Egzersizler açılmalı. Bugün'e dön.
- [ ] Alt sekmeler (Bugün, Egzersizler, Hemen çalış, Gelişim, Profil) ve
      sağ üstteki "Plan ve çalışma düzeni" düğmesi çift dokunmayla
      açılmalı.
- [ ] Seviye şeridine ("Seviye 1 · Yön ve vuruş…") çift dokun.
      Seviyeler ekranı açılmalı.

## 5. Rota: ders, nefes ve ısınma

- [ ] Ana karttaki düğmeyle rotayı başlat. "Tekrar dinle", "Daha tiz" ve
      "Daha pes" düğmelerine çift dokunarak 4 soruyu bitir. Sonra
      "Şimdilik bitir"e çift dokun.
- [ ] Ana karttan nefese devam et. "Başla"ya dokun, ~15 sn bekle, sonra
      "Erken bitir"e dokun. Duyman gereken: "**Erken bitirildi, 1 döngü**"
      ve saat için "**Çalışılan süre 00:1x**". "Tamamlandı" ya da "00:00"
      duymamalısın.
- [ ] "Bitir"e dokun. Sıradaki adım olarak **Ses ısınması** açılmalı.
- [ ] Isınmada bir kalıbı çal ve sonuna kadar dinle (istersen birlikte
      söyle). Kalan kalıpları "Bu adımı atla" ile geçerek bitiş sayfasına
      ulaş.
- [ ] Bugün'e dön. Erken bitirdiğin için nefes adımı **yapılmamış**
      görünmeli. Ses ısınması **tamamlandı** (✓) olarak görünmeli.
- [ ] İsteğe bağlı, yeni bir kurulumda: ısınmayı açıp hiç kalıp çalmadan
      atlayarak bitir. Isınma ✓ almamalı.

## 6. Gelişim

- [ ] Gelişim sekmesinde "Kulak" satırına in. Duyman gereken: "Ders
      soruların haftaya sayıldı · kulak ölçümü dinleme alıştırmalarından
      gelir, ÖLÇÜM YOK". "Henüz cevap yok" duymamalısın.
- [ ] "Bu hafta" kutusundaki soru sayısı yalnız son 7 günün sorularını
      saymalı.

## 7. Egzersizler: Seviyeler

- [ ] "Seviyeler" kontrolüne odaklan. Duyman gereken: "Seviyeler, Seviye
      1/17: Şu an, **ayarlanabilir**". 17 seviyenin hepsi tek seferde
      okunmamalı.
- [ ] Tek parmakla **yukarı** kaydır. "Seviye 2/17: …" okunmalı ve
      gösterilen kart değişmeli. **Aşağı** kaydırınca Seviye 1'e dönmeli.
- [ ] Sağa kaydırarak gösterilen seviye kartına geç. Kart tek başına
      "düğme" olarak okunmalı. Çift dokununca, parmakla dokununca açılan
      ekran açılmalı.

## Sonuçları bildirme

Başarısız olan her madde için şunları yaz:

- Maddenin numarası
- VoiceOver'ın tam olarak ne okuduğu
- Mümkünse bir ekran kaydı (Denetim Merkezi → Ekran Kaydı; VoiceOver'ın
  sesi de kayda girer)

Bunları paylaştığında düzeltmeleri yapar ve cihaz sonucunu
`IMPLEMENTATION_LOG.md`'ye işlerim.

Bu listenin kapsamı dışında kalanlar: büyük yazı boyutu, Android TalkBack
ve gerçek sesle ölçüm doğruluğu.
