# Vocalart — Figma tasarım brief'i (v1, 2026-11-18)

Bu belge, Figma'da ekranları tasarlayacak kişiye verilecek. Görsel referans: `vocalart-ekran-panosu.html` (tek dosya). Maskot pozları: aynı klasördeki `.png` dosyaları (şeffaf arka plan, 420 px yükseklik).

---

## 1. Ürün özeti

Vocalart, sesini geliştirmek isteyen kullanıcılar için mobil (iOS + Android) ses eğitimi uygulamasıdır. Kullanıcı kısa egzersizleri yapar, sesini dinler, sonucunu görür ve bir sonraki adımı bilir. Koro (birlikte söyleme) ve gelişim takibi vardır.

**Hedef:** App Store ve Google Play'de en çok indirilen 10 eğitim/sağlık-fitness uygulamaları seviyesinde görünüm ve akış; tasarım ödülü adaylığı.

**Hissiyat:** basit, kullanışlı, sakin ama profesyonel. Eğlenceli ama çocuksu değil. Maskot duygusal bağ kurar, bilgi taşımaz.

---

## 2. Tasarım ilkeleri (zorunlu)

1. **Görsel önce, yazı sonra.** Her ekranda ana bilgi bir ikon, bir çizgi/grafik, bir sayı veya bir nota işareti ile anlaşılmalı. Paragraf yok. Açıklama en fazla tek satır, alt metin (caption) düzeyinde.
2. **Tek odak.** Her ekranda bir birincil eylem (altın CTA) vardır. İkincil eylemler metin bağlantısı veya ikon olur.
3. **Kompakt ritim.** Kartlar sıkı, boşluklar tutarlı (8 px ızgara). Ekranlar kaydırmadan 2–3 bilgi bloğu gösterir.
4. **Çizgi dili.** Kart kenarları, ayırıcı çizgiler, ince progress barlar, nokta ve çubuk grafikler. Gölge yalnızca basılabilen kartta, hafif.
5. **Maskot sınırlı kullanılır.** Her ekranda en fazla bir maskot. Maskot poz değiştirir (kupa = başarı, kitap = Bugün, kalp = rehber/teşvik, nefes = nefes ekranı, dinle = ses dinleme). Maskot CTA'yı kapatmaz.
6. **Erişilebilirlik.** Metin/zemin kontrastı en az 4.5:1. Dokunma hedefi en az 44×44 pt. Dinamik yazı boyutu ve "hareketi azalt" modu için alternatif durumlar.

---

## 3. Renk sistemi — Okyanus (birincil, onaylı)

| Token | Hex | Kullanım |
|---|---|---|
| `bg/deep` | `#0E1B33` | Ekran zemini |
| `bg/surface` | `#16294A` | Kart zemini |
| `bg/raised` | `#1D3E73` | Seçili kart, vurgulu alan |
| `line` | `#2A4470` | Ayırıcı çizgi, kart kenarı |
| `ink/primary` | `#F4F7FF` | Ana metin |
| `ink/muted` | `#9FB3D1` | İkincil metin |
| `brand/blue` | `#3F7FE8` | Birincil etkileşim, progress |
| `brand/sky` | `#4DA3FF` | Grafik, ses dalgası |
| `cta/sun` | `#FFC96B` | Birincil buton (üstünde metin `#2A1B00`) |
| `accent/mint` | `#6FD3C2` | Başarı, onay, "tamam" |
| `accent/coral` | `#FF8A8A` | Hata, dikkat, seri ateşi |

Alternatif paletler (karar sonrası): Lavanta Gece (koyu/lila + lime vurgu), Çimen, Sıcak Krem, Neon Siyah. Bu brief Okyanus'a göre yazıldı; diğerleri için aynı yapı, yalnız token değerleri değişir.

**Açık tema:** şimdilik yok. Tokenlar açık tema için ayrı setle tanımlanabilir olmalı.

---

## 4. Tipografi

- Başlık: geometrik sans, kalın (örn. Plus Jakarta Sans / Manrope). Ekran başlığı 28–32 px, bölüm başlığı 18–20 px.
- Gövde: 15–16 px, satır aralığı 1.4.
- Sayı/metrik: 32–40 px, tabular figures.
- Küçük etiket (kicker, ör. "AŞAMA 2 · SESİNİ DUY"): 11–12 px, büyük harf, aralıklı, `brand/sky` renginde.
- Türkçe karakterler (ç, ğ, ı, ö, ş, ü) mutlaka destekli olmalı.

---

## 5. Izgara, boşluk, köşe

- Ekran: iPhone 15/16 çerçevesi 393 × 852 pt; Android 412 × 915 dp referansı.
- Yan kenar boşluğu: **16 pt** (sabit).
- Boşluk ölçeği: 4 · 8 · 12 · 16 · 24 · 32.
- Kart köşe yarıçapı: 16 px. Buton: 14 px (pill değil). Chip: pill.
- Alt sekme çubuğu: 5 sekme, 64 pt yükseklik + güvenli alan.

---

## 6. Bileşenler (Figma'da component olarak kur)

1. **Birincil buton** — altın, tam genişlik, 56 px yükseklik, sağda ok ikonu.
2. **İkincil buton** — çizgili (`line`), metin.
3. **Egzersiz satırı** — sol ikon kutusu (40 px, renkli zemin), başlık, tek satır alt metin, sağda chevron veya durum ikonu.
4. **Kart (düz)** — `bg/surface`, 1 px `line` kenar.
5. **Kart (basılabilir)** — yukarıdakiyle aynı + hafif gölge, basınca alta iner (prototipte).
6. **Progress çizgisi** — 4 px yükseklik, yuvarlak uçlu.
7. **Metrik kutusu** — ikon + büyük sayı + küçük etiket.
8. **Sekme çubuğu** — Bugün · Egzersiz · Koro · Gelişim; seçili olan `cta/sun` veya `brand/blue` ile vurgulu.
9. **Maskot kartı** — maskot sağda taşar, sol tarafta tek başlık + tek buton.
10. **Tekrar/kart deste** — üst üste binen kartlar (Gelişim veya Egzersiz kategorileri).
11. **Ses dalgası / nota çubuğu** — kompakt çubuk dizisi; kısa animasyon notu.
12. **Rozet** — 56 px daire, kilitliyse gri + kilit ikonu.
13. **Toast/balon** — maskotun yanında kısa tek cümle, en fazla 2 satır.

---

## 7. Maskot kullanımı

Dosyalar ve kullanım alanları:

| Poz | Dosya | Kullanım |
|---|---|---|
| Kitap okuyan | `kitap.png` | Bugün ekranı, "Sana özel" kartı |
| Şarkı söyleyen (mikrofon) | `sarki.png` | Karşılama, ses hedefi ekranı |
| Stüdyo mikrofonu | `studyo.png` | Şarkı söyleme ekranı |
| Kupa | `kupa.png` | Oturum sonu, başarı |
| Dinleyen (kulaklık, kapalı göz) | `dinle.png` | Ses aralığı, dinleme adımı |
| Nefes (meditasyon) | `nefes.png` | Nefes egzersizi |
| Şef | `sef.png` | Koro, şef yönlendirmesi |
| Büyüme (merdiven/grafik) | `buyume.png` | Gelişim ekranı |
| Kalp (teşvik) | `kalp.png` | Hatırlatma balonu, rehber |

Kurallar:
- Maskot her zaman şeffaf zeminde, ekran zemininin üzerinde kullanılır; kenarlarda beyaz/lekeli kalıntı kontrol edilmeli (bazı pozlarda kenar kalıntısı olabilir).
- Maskotun etrafına kart çerçevesi konmaz.
- Gölge: yalnızca yere basan hafif yumuşak elips.
- Animasyon prototipi: giriş zıplaması, sonra yavaş nefes; "hareketi azalt" açıkken sabit.

---

## 8. Ekran listesi (öncelik sırasıyla)

Her ekran için beklenen: **ana odak**, **en fazla 3 bilgi bloğu**, **tek birincil eylem**.

1. **Karşılama** — maskot (şarkı söyleyen) büyük, marka, 1 başlık, altın CTA "Hadi başlayalım", ikincil "Zaten hesabım var".
2. **Bugün** — selam, iki metrik (seri gün, haftalık adım), "Sana özel" kart (kitap pozu), "Küçük yolculuğun" 2–3 satır, alt sekme.
3. **Ses hedefi / Ses aralığı dinleyen** — maskot (dinle), ses çubukları dikey skala, tek başlık, CTA "Mikrofonu aç", ikincil "Şimdi değil" + küçük not "Kayıtlar cihazdan çıkmaz".
4. **Şarkı söyle (egzersiz)** — üst ince progress + "2/5", hedef nota kartı (örn. "La · 440 Hz" — örnek veri), ses dalgası çubukları, geri bildirim tek cümle ("Çok yakın"), CTA "Dokun ve söyle".
5. **Oturum sonu** — kupa pozu üstte, büyük başlık, haftalık 7 nokta düzeni (tamamlananlar onay ikonu), 2 metrik kutusu, CTA "Devam et".
6. **Nefes** — dairesel ilerleme halkası (4 sn), maskot nefes pozu, tek sayı, "Hazırım" CTA.
7. **Egzersizler** — chip filtre (Tümü · Ses · Ritim · Kulak), 4 egzersiz satırı, sabit alt sekme.
8. **Gelişim** — bar grafik (bu hafta), 2 metrik (seri, çalışma süresi), rozet ızgarası 4'lü (son biri kilitli), maskot büyüme pozu.
9. **Koro** — koro kartı (maskot şef, koro adı, parti chip'leri), son ödev listesi, "Davet dosyasını aç" ikincil.
10. **Rehber balonu** (overlay) — alt köşede maskot kalp pozu + 2 satırlık balon. Ekranın üstüne binen bileşen olarak.

Ekran sayısı: 10 ana ekran + her biri için boş durum ve hata durumu (en az Ses/Mikrofon izni reddi, boş Koro, geçersiz ölçüm).

---

## 9. Akış ve prototip

- Karşılama → Bugün → Egzersiz seçimi → Ses hedefi → Şarkı söyle → Oturum sonu → Bugün (geri).
- Alt sekme ile 4 ana bölüm arasında geçiş.
- Egzersiz satırına tıklanınca detay (alt sayfa).
- Mikrofon reddi: ayrı durum ekranı, net tek eylem ("Ayarları aç").

---

## 10. Veri ve içerik kuralları (tasarımda yanlış beklenti yaratma)

- Görünen sayılar **örnek veridir**. Ölçülmemiş değer için "—" veya "ölçülmedi" durumu tasarlanır; yüzde/puan uydurulmaz.
- "Doğru" ve "yanlış" yerine nötr geri bildirim dili: "Çok yakın", "Biraz yukarı", "Ölçülemedi".
- Yapay zekâ önerisi kendi ayrı kutusunda, "öneri" etiketiyle gösterilir.
- Eğitimci yorumu, AI yorumundan görsel olarak ayrılır.

---

## 11. Teslim beklentileri

- Figma dosyası: sayfalar — Kapaklar, Renk & Tipografi, Bileşenler, Ekranlar (açık + koyu eşleşme yoksa sadece koyu), Prototip, Durumlar.
- Tüm renkler ve yazı stilleri **Variables / Styles** olarak tanımlı olsun (token adları yukarıdaki gibi).
- Maskot pozları ayrı bir "Maskot" sayfasında, her biri 1x/2x/3x olarak dışa aktarılabilir.
- Auto-layout kullanılsın; sabit koordinatla yerleştirme yok.
- Ekran başına kısa not: hangi token, hangi maskot, hangi birincil eylem.

---

## 12. Kabul kriterleri

- Yeni kullanıcı 3 saniyede ekranın amacını anlıyor (göz testi ile doğrulanacak).
- Her ekranda bir birincil eylem, en fazla bir maskot.
- Tüm metin kontrastı ≥ 4.5:1.
- Yazı yerine ikon/çizgi/sayı ile bilgi taşınıyor.
- 393 pt genişlikte yatay kaydırma yok, 200% yazı boyutunda kırılma yok.

---

## 13. Açık sorular (tasarımcıya ve ürün sahibine)

1. Okyanus mu, Lavanta Gece mi nihai palet? (Brief Okyanus'a göre yazıldı.)
2. Açık tema gerekli mi, yoksa yalnız koyu mu?
3. Android için Material 3 ile birebir mi, yoksa iOS tasarımının uyarlaması mı?
4. Maskot animasyonları Figma prototipinde mi gösterilecek, yoksa yalnız statik poz mu teslim edilecek?

---

## 14. Yayın sınırı

Bu brief tasarım içindir; ürün kararı, fiyat, mağaza metni veya gerçek ölçüm verisi içermez. Canlı veri ile gösterilen her sayı tasarımda örnek olarak işaretlenmelidir.
