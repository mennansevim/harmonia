# vocalart.app

`site/` yayımlanan klasördür; içindeki her dosya herkese açık olur.

- `index.html`, `en.html`, `destek.html`, `support.html` ve `404.html` **buradan üretilir**. Metni
  `tool/site/*.html` içinde değiştir, sonra `python3 -I tool/site/build.py` çalıştır.
  `[[Türkçe||English]]` çifti iki dili yan yana tutar. `--check` dosyaların güncel olduğunu denetler.
- `gizlilik.html`, `privacy.html`, `drive.html`, `veli-onayi.html` elle tutulur. Adlarını değiştirme:
  uygulama ve Supabase fonksiyonları bu adreslere bağlanır.
- `style.css` ortak görünüm, `landing.css` ana sayfa, `scenes.js` sahne çizimleri, `site.js` ses ve oyunlar.
  Bunları değiştirince de `build.py` çalıştır; adreslerdeki `?v=` özetten üretilir.
- Aile renkleri `lib/app/ui/stage_tone.dart`, seviye adları `lib/trainer/domain/learning_package.dart` ile
  aynı olmalı. Seviye ve çalışma sayısı da oradan gelir.
- Kullanıcının piyano ve koro kayıtları `site/` altına konmaz. Sayfadaki ses tarayıcıda üretilir.

Ekran görüntüleri (gerçek ekranlar, örnek veri):

```bash
flutter test --no-pub test/site/site_shots_test.dart --dart-define=SITE_SHOTS=/tmp/site
flutter test --no-pub test/trainer/screenshot_tour_test.dart --dart-define=TOUR_DIR=/tmp/tur   # TOUR_LANG=en
```

`today_*` ve `range_card_*` ilkinden, `lesson_*` ikincisinin `lesson_wrong` karesinden gelir;
`cwebp -q 84 -resize 780 0 girdi.png -o çıktı.webp` ile çevrilir (kart 720, ders özgün boyda).
Paylaşım görselinin kaynağı `og/og.html`.
