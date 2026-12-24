# Karşılama sesi (KARSILAMA-01)

`welcome.mp3`: kullanıcının verdiği koro kaydı ve altında kendi piyanosu, 9 sn.
`welcome_short.mp3`: aynı kaydın ikinci "uzak" sözü, 3,5 sn; günün sonraki
açılışlarında çalar. Aşağıdaki kurallar ikisi için de geçerlidir.

Eser, icra ve kayıt için yazılı izin gelene kadar:

- dosya git dışındadır (`.gitignore`); yoksa uygulama sessiz açılır,
- ses yalnız debug derlemelerinde ve iOS beta kanalında
  (`RESONIA_CHANNEL=beta`, TestFlight) bulunur; `tool/welcome_gate` öbür yayın
  derlemelerine boş dosya koyar,
- **beta paketi App Store incelemesine gönderilmez**: içinde ses vardır.

İzin gelince `pubspec.yaml` içindeki `--permission=pending` değeri `granted`
yapılır, izin belgesinin yeri buraya yazılır ve dosya git'e eklenir.
