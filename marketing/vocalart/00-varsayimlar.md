# 00 — Varsayımlar ve kararlar

## Kullanıcı kararları (2026-12-05, ASO turu)

| Soru | Karar |
|---|---|
| İlk pazar | TR + global aynı gün (kullanıcı ikinci kez teyit etti, 2026-12-05; "önce TR" cevabının yerine geçer); TR (tr) ve EN (en-US) sayfaları ikisi de tam ASO alır |
| Mağaza kategorisi | Birincil Eğitim, ikincil Müzik (Play'de tek kategori: Eğitim) |
| Yayın kapsamı | Koro modülü "davetle" anlatılır; satış kapalı, metinde fiyat/abonelik/IAP yok |

## Varsayımlar (doğrulanana kadar)

- Yayında görünecek özellikler: aralık/akor/dizi/progresyon tanıma, derece
  modu, tek ses, alkış ritmi, ritim/ezgi yankısı, ezgi/ritim dikte, nefes,
  deneme sınavı, aralıklı tekrar + seviye yıldızları, günün meydan okuması,
  haftalık lig, arkadaşlar/sıralama. Biri yayın build'inde kapalıysa mağaza
  metninden çıkarılır.
- Aralık testi + 9:16 kart ancak cihaz pitch kapısı (±20 cent) geçerse
  mağazanın ana kancası olur (Set A). Geçmezse Set B (kulak eğitimi önde).
- Apple Türkiye vitrini English (U.K.) anahtar kelime alanını da tarar
  (üçüncü taraf ASO kaynakları; resmî doğrulama bekliyor).
- Arama hacmi verisi yok; kelime seçimi ürün uyumuna dayanıyor.
- Store id `com.mennansevim.vocalart`, destek `destek@vocalart.app`, gizlilik
  sayfaları `vocalart.app/gizlilik.html` ve `/privacy.html`.
- "Vocalart" adının her iki mağazada müsait/rezerve olduğu varsayıldı.

## Tam paket oturumunun kararları ve varsayımları (01–13, 99)

Kullanıcı cevapları (2026-12-05, tam paket turu):

| Konu | Karar |
|---|---|
| Global fiyat (çalışma varsayımı) | $39.99/yıl + $6.99/ay; 7 gün deneme yalnız yıllıkta. ADR değil, mağaza basamaklarıyla doğrulanacak |
| İlk 30 gün UGC bütçesi | ₺15–25 bin: 5–8 ücretli mikro üretici; 20–30 kişilik havuz 2. aya yayılır |
| Founder içeriği | Kurucunun kendi adı ve yüzüyle; metinlerde `[DOLDUR: kurucu adı]` |
| Yayın sırası | Bu turda "önce TR" seçilmişti; ASO turundaki "aynı gün" teyidi geçerli (üstteki tablo). 01–13 ve 99 aynı güne göre yazıldı |

Repo'dan bağlayıcı olanlar:

- ADR-047, GROWTH G0/G1'in eski varsayımlarını geçersiz kılar: "Find your voice type" ana konum değil; "$4.99/hafta, 3 gün deneme" ve Superwall varsayımı geçersiz.
- ADR-042/043: TR ₺99/ay, ₺599,99/yıl; koro paketi koro başına, fiyatsız (₺399 ve ₺999 yalnız hipotez); Plus fiyatsız.
- Satın alma `in_app_purchase` + Supabase `verify-subscription`; RevenueCat yalnız observer (commit `37fb4ec`). Ürün analitiği sağlayıcısı yok.

Bu turun varsayımları: UGC video başı ₺1.500–3.000 + bonus; Plus yalnız bekleme listesi; koro pilotu ücretsiz; konservatuvar sezonu Ağustos–Eylül; ücretli reklam hedeflemesi 18+; ücretsiz web aracı önce mikrofonsuz aralık kulak testi. `site/index.html` değişmedi; commit yok; dış temas yok.
