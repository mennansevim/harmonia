# 14 — vocalart.app yeniden tasarım: rotori.app + Envato araştırması

**Tarih:** 2026-12-05 · Envato'dan hiçbir dosya indirilmedi; yalnız önizlemelerdeki kalıplar alındı, görsel/metin kopyalanmadı.

## 1. rotori.app'ten alınan yapı

| Rotori | Vocalart karşılığı |
|---|---|
| Sabit üst çubuk: logo, TR/EN anahtarı, "İndir" | Logo + maskot, TR/EN, "Beta listesi" |
| İki satırlık iri başlık, ikinci satır renk geçişli ("Sürpriz yok. / Plan var.") | "Dinle. Söyle. / Neyin kaçtığını gör." |
| Güven işaretleri satırı (Sign in with Apple, konum cihazda) | Reklam yok · 13 altı hesapsız · Puanı yapay zekâ vermez · Türkçe + English |
| Elde telefon + etrafında yüzen bildirim kartları | HTML telefon (Bugün rotası) + yüzen kartlar (aralık, oktav, tekrar, koro ödevi) ve maskot |
| Sırayla yer değiştiren "metin + arayüz kartı" bölümleri (fiyat okut, yemek) | Hatanı gör · Aralık kartı · Konservatuvar · Koro |
| "Gerisi de cebinde" özellik ızgarası | Dört eksen + nefes, dikte, aralıklı tekrar, lig |
| SSS, kapanış CTA'sı, sade alt bilgi | Aynı |
| Kaydırınca beliren içerik | Aynı; Reduce Motion'da kapalı, JS yoksa içerik görünür |

## 2. Envato taraması (Graphics Templates › Websites, sıralama: Trending/All time)

| Arama | Öne çıkanlar (yazar) | Görülen kalıp |
|---|---|---|
| music | Music Template (uicreativenet), Born for music (Fami_Themes), Music Dashboard (Vktr__Supply), Rythm (niskala_std) | Koyu zemin, konser fotoğrafı, oynatıcı arayüzü |
| music school | Toney (SelarasWP), Music School & Guitar Online Lessons App UI Kit (Nagaredesignstudio), AmusicA (slabdsgn), Tecord (SelarasWP), FareMony (peterdraw), Rythme (creedcreatives) | Ya koyu-editoryal (Toney, Tecord) ya da renkli-oyunbaz (AmusicA, FareMony); eğitmen fotoğrafı, ders kartları, istatistik satırı |
| singing / vocal coaching | Eloquent – Vocal Coaching (creedcreatives), Karaoke & Sing App UI Kit (Nagaredesignstudio) | Koyu zemin + altın vurgu, "Find your true voice" tarzı vaat |
| music learning app | Music, Guitar & Piano Learning App UI (Nagaredesignstudio) | Telefon ekranlı ders akışı |
| app landing page | App Landing Page (uicreativenet), App Showcase (DigitalHeaps) | Telefon mockup'ı, özellik ızgarası, rozetler |

**Sonuç:** Müzik eğitimi için Envato'daki popüler web şablonları stok fotoğraf ve koyu "konser" estetiğine dayanıyor; Vocalart'ın açık gökyüzü/lacivert kart destesi dili (DESIGN.md) ve maskotuyla çelişiyor. Aldıklarımız yalnız kalıp:
- Müzik okulu şablonlarındaki **piyano tuşu şeridi** ve renkli nota vurgusu → DESIGN.md solfej renkleri (`note-do` … `note-si`), dekoratif; cevap seçenekleriyle bağlanmaz.
- Renkli/oyunbaz şablonlardaki **maskotlu hero** enerjisi → mevcut onaylı maskot pozları.
- Ders kartı ızgarası → özellik ızgarası.

**Alınmayanlar:** istatistik satırı ("10K+ öğrenci" gibi; uydurma olur), eğitmen fotoğrafları, "Find your true voice" vaadi (ses tipi iddiası), koyu/altın palet, testimonial blokları.

## 3. Görsel kaynaklar

- Renk/yazı: `DESIGN.md` belirteçleri (action-blue `#2458BB`, navy-ink `#121F3D`, sky-canvas `#F3F7FC`, solfej renkleri), Manrope (OFL, repo'da).
- Maskot: `assets/mascot/launch_hello.png`, `sarki.png`, `sef.png`, `kitap.png` (onaylı pozlar).
- Telefon ve kartlar HTML/CSS ile çizildi (örnek görünüm). `design-exports/ekranlar-2026-11-22` eski (yeşil) tasarımı gösterdiği için kullanılmadı.
