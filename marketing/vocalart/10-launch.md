# 10 — Lansman: TestFlight → mağaza (TR + global aynı gün)

Skill: launch, directory-submissions, public-relations · **Yayın sırası:** TR ve global (EN) mağaza **aynı gün** (kullanıcı kararı, ASO oturumunda teyit; 00-varsayimlar). Tarih: `[DOLDUR: L günü]`.

## 0. Hazırlık kapısı (geçmeden L günü verilmez)

| Kapı | Durum | Sahibi |
|---|---|---|
| Fiziksel cihaz pitch doğruluğu ±20 cent (iPhone + 2 Android) | **Açık.** GROWTH: geçmezse yayın yok | Ürün |
| Mağaza ürünleri + StoreKit/Play sandbox + restore | Açık | Kullanıcı yetkisi |
| `salesEnabled` / `gateEnabled` kararı | Kapalı; satışsız yayın da mümkün | Kullanıcı |
| Analitik sağlayıcı (en azından install → test → kart) | Yok | 13 |
| Kart link/QR (domain, AASA, assetlinks) + `/range` sayfası | Açık | Ürün + site |
| ASO metinleri + gerçek build ekran görüntüleri (03) | Taslak | 03 |
| Gizlilik etiketi, Play Veri güvenliği, yaş derecelendirmesi, Aileler Politikası kararı | Açık (03 §2.6, §3.3) | Kullanıcı + hukuk |
| Veli onayı ve `parent-consent` deploy | Durum `[DOLDUR]` | Kullanıcı |
| Landing (04) yayında, destek e-postası yanıtlanıyor | Açık | |
| Lig/sıralama imzalı e2e testi | Koşmadı | Ürün |

Kapılardan biri açıksa ilgili özellik mağaza metninden ve lansman mesajından çıkar (ör. pitch kapısı açıksa ASO Set B, aralık kartı ana kanca değil).

## 1. Faz planı (launch skill'in 5 fazı)

| Faz | Ne zaman | Ne | Kanal |
|---|---|---|---|
| 1 İç | Şimdi | TestFlight 1.0.5x ekip + aile | — |
| 2 Alfa | L−5 hafta | Agora Voice koristleri (≈35) + 5 hoca; cihaz doğruluk testi | TestFlight, Android kapalı test |
| 3 Beta | L−3 hafta | Bekleme listesi (landing formu) + hocaların öğrencileri (18+ ya da veli onaylı) | TestFlight açık link (sınırlı), Play açık test |
| 4 Erken erişim | L−1 hafta | Beta katılımcılarına "L günü" haberi + beta teşekkürü kodu | E-posta (İYS onaylı), WhatsApp grupları (hoca/şef kendi grubuna) |
| 5 Tam yayın | L | TR + global mağaza, sosyal, PR, dizinler | Aşağıda |

## 2. ORB kanal haritası

| Tür | TR | Global (EN) |
|---|---|---|
| **Sahip olunan** | vocalart.app, bekleme listesi, uygulama içi "Yenilikler", kendi TikTok/IG/Shorts | Aynı site `/en`, X hesabı |
| **Kiralık** | Instagram, TikTok, YouTube, LinkedIn | X, Reddit, TikTok |
| **Ödünç** | Hocalar, şefler, koro dernekleri, müzik YouTuber'ları, TR teknoloji basını | Product Hunt, Reddit toplulukları, müzik eğitimi blog/podcast'leri |

## 3. L günü akışı

| Saat (TR) | Adım |
|---|---|
| 09:00 | Mağazalar yayında doğrula (TR + US vitrin); landing rozetleri açık |
| 09:30 | Bekleme listesine e-posta (TR + EN, onaylı liste) |
| 10:00 | Kurucu LinkedIn (TR) + X (EN) lansman gönderisi |
| 10:30 | Kendi sosyal hesaplar: lansman videosu (maskot + quiz) |
| 11:00 | Hoca/şef ağına kısa not (kendi gruplarında paylaşmak isterlerse; zorlamadan) |
| 12:00 | TR basın e-postaları (önceden bilgilendirilmiş, ambargolu) |
| Gün boyu | Yorumlara cevap, destek e-postası, crash izleme (Sentry DSN varsa) |
| L+1 | Reddit (§5) — her toplulukta kurallara göre, tek gönderi |
| L+7 ile L+14 arası | Product Hunt (§4) |

## 4. Product Hunt

- **Zamanlama:** L+7–14, Salı–Perşembe, 00:01 PT. İlk hafta mağaza hatalarını temizledikten sonra.
- **Başlık:** `Vocalart` · Tagline (60): `Ear, rhythm and voice training that shows what slipped`
- **Açıklama:** "Vocalart is a daily 10-minute aural-skills coach for iOS and Android. You hear a note, interval, rhythm or melody, answer or sing it back, and see which note, octave or beat slipped. It never scores an attempt it can't measure. Includes a vocal range test with a shareable card (a measured range, not a voice-type label) and an invite-only choir module where recordings stay in the choir's own Google Drive. Built in Turkey, Turkish and English."
- **Maker yorumu:** neden + dürüst ölçüm kuralı + ne yapmadığı + geri bildirim sorusu.
- **Görseller:** 03'teki gerçek build ekranları, 1 kısa video.
- Oy istemek yerine "bakıp yorum yaz" daveti (PH kuralları); oy satın alma/oy grubu yok.

## 5. Reddit

Her topluluğun kendi tanıtım kuralı önce okunur; çoğunda haftalık "self-promo" başlığı var. Hesap: kurucunun kendi hesabı, önceden katkısı olan.

| Topluluk | Açı | Biçim |
|---|---|---|
| r/EarTraining | "Uygulamam yanlış oktavı ayrı gösteriyor; geri bildirim arıyorum" | Metin gönderisi, link yorumda |
| r/musictheory | Movable-do ve derece modu tasarımı üzerine tartışma; uygulama ikincil | Tartışma (self-promo kuralına göre) |
| r/singing | Aralık testinin neden ses tipi söylemediği | Tartışma; link istenirse |
| r/choralmusic / r/choir | Koroda evde parti çalışması; pilot şef arıyoruz | Yalnız self-promo kuralı izin verirse |
| r/SideProject, r/IndieDev | Build hikâyesi | Serbest |

Yazılmayacak: "en iyi", kullanıcı sayısı, "%X doğruluk".

## 6. Türkiye toplulukları

- Konservatuvar hazırlık hocalarının Instagram/YouTube hesapları (09 affiliate listesi ile).
- Güzel sanatlar lisesi müzik öğretmenleri: okula değil öğretmene, LinkedIn/e-posta.
- Koro dernekleri ve festivaller `[DOLDUR: liste]`.
- Ekşi Sözlük / Reddit r/Turkey: tanıtım yasak ya da kötü karşılanır; **gönderi yok**, yalnız sorulursa kurucu kendi adıyla cevap.
- Üniversite müzik kulüpleri (18+): kampüs atölyesi teklifi.

## 7. Dizin gönderimleri (directory-submissions)

| Dizin | Neden | Zaman |
|---|---|---|
| Product Hunt | Global görünürlük | L+7–14 |
| AlternativeTo | "EarMaster alternative" aramaları; liste olarak | L+1 |
| SaaSHub / Uneed / BetaList | Erken kullanıcı | BetaList L−3 hafta; diğerleri L+1 |
| Indie Hackers ürün sayfası | Founder hikâyesi | L |
| Webrazzi "girişim" bölümü / Egirişim gönderim formu (TR) | TR teknoloji görünürlüğü | L−1 hafta |
| Eğitim uygulaması listeleri (öğretmen blogları) | Hoca kitlesi | L+2 hafta |

Her gönderimde aynı kısa açıklama (PH metni), aynı logo/ekran seti; uydurma metrik yok.

## 8. Basın (public-relations)

**Hikâye açıları (gerçek olanlar):**
1. Türkçe konservatuvar özel yetenek sınavı hazırlığına odaklanan bir uygulama (boşluk; COMPETITOR_RESEARCH).
2. Amatör koroların WhatsApp ses kaydı kaosuna yerli çözüm; kayıtlar koronun kendi Drive'ında (veri egemenliği).
3. "Ölçemediğine puan vermeyen" uygulama: yapay zekâ çağında dürüst ölçüm kuralı.
4. Çocuk güvenliği: reklamsız, baskısız paywall, veli onayı.

**Hedef listesi (temas edilmedi):**

| Tür | TR | EN |
|---|---|---|
| Teknoloji/girişim | Webrazzi, Egirişim, ShiftDelete.Net, Donanım Haber | Indie Hackers, BetaList |
| Kültür/müzik | Andante, Bant Mag, Kültür Servisi, gazetelerin kültür-sanat servisleri | MusicTech, Music Ally, Hypebot |
| Eğitim | Eğitim haber siteleri, veli blogları | Music teacher blogs/podcasts |
| Yerel | İzmir yerel basını (Agora Voice pilotu, izinle) | — |

**Basın bülteni iskeleti (TR):** Başlık: "Vocalart, kulak ve ses eğitimini günlük 10 dakikalık çalışmaya dönüştürüyor" · Spot · Ne yapar · Neden şimdi (konservatuvar sezonu, koro) · Kurucu sözü `[DOLDUR]` · Ne yapmaz (öğretmenin yerini tutmaz, ses tipi atamaz) · Fiyat (mağazadan) · İletişim. Kurucu ve şehir bilgisi `[DOLDUR: doğrula]`.

Basın kiti: logo, maskot (onaylı pozlar), 6 ekran, kurucu fotoğrafı, tek sayfa bilgi. Rakam yok.

## 9. Lansman sonrası (ilk 30 gün)

- L+3: ilk hata/geri bildirim düzeltmesi + "Yenilikler" (03 şablonu).
- L+7: ilk haftanın gerçek notu (founder gönderisi 10).
- L+14: Product Hunt.
- L+21: ilk A/B testi (13) trafik yeterliyse.
- L+30: 99 planına göre karar kapıları değerlendirmesi.
