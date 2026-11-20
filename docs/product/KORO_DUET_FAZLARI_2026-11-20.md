# Koro düeti — fazlar

**Tarih:** 2026-11-20 · Kullanıcı kararı: "koro düeti ok, fazlandır".
Rakip örneği Smule/StarMaker düeti; Vocalart'ta karşılığı **koro partisini
başka seslerle birlikte söylemek** (FEATURE_BACKLOG F23).

## D0 — Zaten var (kodda, cihazda doğrulanmadı)

- `PartMix`: kendi partin önde, diğer partiler (MIDI) arkada; tempo perdeyi
  değiştirmeden yeniden render.
- Destek merdiveni (`PartStep`): rehber ses adım adım azalır; "partimi tek
  başıma tutabiliyorum" beyanı (ölçüm değil).
- Eşlikli kayıt (`TakeController` + `TakeScreen`): kulaklıkla MIDI eşliğinde
  kayıt, hizalama düzeltmesi, ödev olarak gönderme.

## D1 — Kendinle düet (bu pakette yapıldı)

- Eşlikli bir kaydı dinlerken "Üstüne ikinci parti söyle": ilk kaydın sesi
  aynı hizalamayla eşliğe eklenir (`layerVocal`,
  `TakeController.duetAccompaniment`), ikinci parti onun üstüne kaydedilir.
- Yalnız cihazda: ekranın geçici klasörünün alt klasöründe durur, ekrandan
  çıkınca silinir, **gönderilemez**. "İlk kayda dön" ile ilk kayıt
  gönderilebilir hâlde kalır.
- Kulaklık şartı ilk kayıtla aynı (hoparlörde başlamaz).
- Açık: cihazda gecikme/hizalama denemesi; düet karışımının ses dengesi
  (ilk ses 0,9 kazanç, final karışımda eşlik 0,4) kulakla ayarlanmadı.

## D2 — Şefin parti kayıtlarıyla söyle (sonraki)

- Şefin yüklediği parti başına ses referansları (`ReferenceAsset`,
  `ReferenceKind.audio`) MIDI yerine eşlik olarak çalınır.
- Gerekenler: ses referansını `RenderedPart`'a çevirme (count-in, örnekleme
  hızı), hak beyanı `unknown` olan dosyaların dışarıda kalması (mevcut kural),
  Drive indirme ve önbellek silme politikası.
- Backend değişikliği gerekmeyebilir; Drive okuma yetkisi mevcut kurallarla.

## D3 — Koro arkadaşlarının kayıtlarıyla söyle (kullanıcı/hukuk kararı)

- Üyenin kabul edilmiş kaydının diğer partilere eşlik olarak açılması.
- Gerekenler: kayıt başına açık **rıza** (geri alınabilir), kim dinleyebilir
  kuralı (RLS + Drive), 13–17 yaş veli onayıyla uyum, silme ve rıza geri
  alınınca eşliklerden kaldırma, gizlilik metni güncellemesi.
- Bu faz gizlilik sözünü değiştirir; ayrı kullanıcı kararı ve hukuk
  incelemesi olmadan başlanmaz.

## D4 — Sanal koro karışımı (yayın kararı)

- Şef, kabul edilmiş kayıtlardan bir karışım oluşturur; koro içinde dinlenir.
- Dışarı paylaşım/yayın ayrı yetki ister (AGENTS: yayın/dış paylaşım).
- Gerekenler: hizalama kalitesi, ses düzeyi dengesi, telif (eser hakkı),
  karışımın silinmesi.

## Kapsam dışı

Ses efekti/auto-tune (hatayı gizler), puanlama (ölçüm kapısı), herkese açık
düet akışı (sosyal ağ; moderasyon ve yaş kuralları).
