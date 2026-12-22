# ASTRA-01 kanıt arşivi

`VOCALART_YENILEME_ANALIZI.md` belgesinin dayandığı ölçüm raporları. Bunlar 18.12.2026'da `/tmp` altında üretildi. Belge `/tmp`'nin silinmesiyle kanıtını kaybetmesin diye buraya taşındı.

- `mimari/RAPOR.md`: statik mimari ölçümü. Erişilebilirlik grafiği, büyük dosyalar, `TrainerStore`, iki kit, belirteçler, katmanlar, egzersiz ekranları, yerelleştirme, olaylar ve testler. Tabanı `3fb8dcd baseline`.
- `mimari/trainer_store_members.txt`: `TrainerStore` üye dökümü.
- `mimari/betikler/*.py`: ölçüm betikleri. Yollar sabit yazılmış (`/tmp/astra-arch`, `ROOT=../vocalart-astra`). Yeniden çalıştırmak için `/tmp/astra-arch` altına kopyalayın. Ara JSON çıktıları (≈600 KB) arşive alınmadı, betikler onları yeniden üretir.
- `egitim/RAPOR.md`: eğitim modeli incelemesi.
- `egitim/sim.dart`, `egitim/inventory.dart` ve `*_out.txt`: program merdivenini uygulamanın kendi kodunda çalıştıran salt-okur betikler ve çıktıları. Çalıştırma: `dart --packages=<worktree>/.dart_tool/package_config.json sim.dart`. Simülasyon kuralların sonucudur, öğrenci verisi değildir.

Statik ölçümdür. Sembol eşleşmesi analyzer ile değil ad eşleşmesiyle yapıldı. Uygulama çalıştırılmadı.
