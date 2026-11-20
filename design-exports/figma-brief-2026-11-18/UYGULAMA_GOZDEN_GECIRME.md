# Vocalart — mevcut uygulama ekranları: gözden geçirme ve tasarımcıya uyarlama notu

Kaynak: 12 ekran görüntüsü (TestFlight / iPhone), `uygulama-ekranlari/01.jpg` … `12.jpg`.
Sıra, gönderdiğin görsel sırasıyla aynıdır.

Bu belge, Figma'da yapılacak tasarımın **mevcut uygulamadan nereye evrilmesi** gerektiğini anlatır. Brief için: `FIGMA_PROMPT.md`.

---

## 1. Genel değerlendirme (kısa)

**İyi olanlar — korunmalı**
- Koyu lacivert zemin, altın CTA, nane yeşili başarı rengi: Okyanus paletiyle uyumlu ve tutarlı (ekran 2 hariç).
- Büyük, tek, altın birincil buton; alt metinde ikincil eylem. Brief'teki kalıpla birebir.
- Renkli ses çubukları ve nota grafiği (ekran 1, 7): görsel, anlaşılır, "çizgi ve işaret" ilkesine uygun. Asıl güçlü yan bu.
- Çok seslilik ekranı (ekran 12): tek büyük altın ses kutusu + üç büyük sayı butonu. En temiz ekran; diğerleri buna göre sadeleşmeli.
- Egzersiz ilerleme segmentleri (ekran 11): renkli 6 parça progress, anlaşılır.
- Nefes halkası (ekran 4): nokta halkası marka hissi veriyor, maskot sağ üstte küçük ve yerinde.

**Sorunlar — düzeltilmeli**
1. **Açık tema tutarsızlığı (ekran 2):** tek ekran açık lavanta zemin kullanıyor, diğer 11 ekran koyu. Bu ekran koyu temaya çekilmeli. Durum çubuğu saati de açık zeminde okunmuyor.
2. **Yazı yoğunluğu:** sonuç, açıklama ve kurallar ekranlarında paragraflar var (ekran 2, 3, 4, 9, 10). Brief'in "yazı yerine görsel" ilkesi burada ihlal ediliyor. Özellikle ekran 10 (dört kartlık kural listesi) ve ekran 4'teki uzun uyarı metni.
3. **Çakışma ve kırpma:**
   - Ekran 6: nota ikonu "12 alkış · 80 BPM" satırının üstüne biniyor.
   - Ekran 3 ve 9: sonuç kartındaki metin, alttaki CTA'nın altına taşıyor ("erken." kesiliyor).
   - Ekran 5: "Yeni ödev" butonu liste son kartının üstünü kapatıyor; alt sekme ile liste arası boşluk yok.
   - Ekran 8: liste alt çubukla kesiliyor (fade yok, yarım satır görünüyor).
4. **Maskot kullanımı çok düşük:** yalnızca ekran 4'te küçük bir maskot var. Brief'e göre ana ekranlarda (Bugün, Koro, Gelişim, oturum sonu) maskot bulunmalı. Maskot yoksa uygulama "araç" gibi duruyor, "sıkmayan ve sevilen" hissi kaybolur. Maskot poz dosyaları paketteki `gorseller/` klasöründe.
5. **Tab bar tutarsızlığı:** ekran 5'te 5 sekmeli, ince çizgi ikonlu bir alt bar var. Diğer ekranlarda 4 sekme, dolgulu kutu ikonlu. Tek bir alt bar bileşeni olmalı.
6. **Avatar:** ekran 5'te sağ üstte beyaz "M" dairesi ve yeşil nokta; diğer ekranlarda avatar yok. Ya her ana ekranda olsun ya hiçbirinde.
7. **Büyük gri daire placeholder (ekran 3, 6, 9):** alkış ekranındaki gri daire boş görünüyor. Ya bir anlam taşısın (nabız, ritim halkası) ya da kaldırılsın.
8. **Gösterge dili karışık:** nokta (yeşil/sarı/kırmızı), yıldız (ekran 8), onay kutusu, kilit ikonu, çubuk. Tek bir durum sistemi seçilmeli (ör. yeşil = tamam, altın = devam, kırmızı = eksik).
9. **Deneysel ekran (ekran 2) dili:** "Puansız", "Deneysel" etiketi ve üç uzun açıklama paragrafı. Bu içerik uygulamanın dürüst ölçüm dilinin parçası; sadece görsel olarak sadeleşmeli. Metin kısaltılabilir ama anlamı (puan yok, ölçüm değil) silinmemeli.

---

## 2. Ekran bazında karar

| # | Ekran | Durum | Tasarımcıya yapılacak |
|---|---|---|---|
| 01 | Komşu ses — sonuç ("Henüz tam değil") | İyi, sıkışık | Alt açıklamayı tek satıra indir; grafik üstündeki sarı nokta açıklamasız olsun; sonuç kartı ile "Tekrar dinle" arasındaki boşluğu bir kartla doldur (renkli 3'lü özet: zamanında / kaymış / eksik). |
| 02 | Tek ses — dinle ve söyle (deneysel) | **Koyu temaya geç** | Açık lavanta zemini koyu lacivertle değiştir. "Bitirdim" kırmızı; kırmızı yerine altın birincil, "İptal et" çizgili ikincil olsun. "Nasıl çalışır?" açılır bölümünü ikon + tek satır yap. Canlı giriş göstergesi (mor halka) koyu zeminde ses dalgası çubuklarıyla aynı dili konuşsun. |
| 03 | Alkışla ritim — sonuç (kısa senkop) | Yoğun | Üç sayılı özeti (zamanında / kaymış / eksik) koru; "Ritmin %20 kadarını yakaladın…" cümlesini kısalt, altındaki açıklamayı "Ayrıntı" açılır bölümüne taşı. CTA'nın altındaki boşluğu düzelt, metin kesilmesin. Gri daireyi kaldır ya da ritim halkasına çevir. |
| 04 | Nefes hazırla (adım 1/3) | **En iyi ekran, koru** | Nokta halka ve "Al 4 / Tut 2 / Ver 6" chip'leri kalsın. Alttaki uzun uyarı metnini tek satıra indir; tıbbi ayrım bilgisi "Bilgi" ikonuna bağlansın. Maskotu sağ üstten alıp ortaya ya da CTA'nın yanına taşıyabilirsin. |
| 05 | Koro ana ekran (Agora Voice) | Bilgi mimarisi iyi, kompozisyon kötü | "Yeni ödev" butonu alt sekmenin üstüne sabitlensin; liste altına boşluk. Tab bar'ı diğer ekranlarla eşitle. Sarı "Dinleme sırası" kartı tek CTA gibi davranıyor; bu kart "Koro" ekranının ana aksiyonu. Maskot şef pozu ekle. |
| 06 | Alkışla ritim — canlı | Nota ikonu çakışıyor | Nota ikonunu alt başlığın üstünden çıkar; "Sıra sende" kartı ve altındaki "Bir kez daha dinle" tamam. Progress çizgisini ince tut. |
| 07 | Komşu ses — canlı | Güçlü | Grafiği koru. Sağdaki beyaz/sarı nokta (imleç) renk tutarlılığı için tek renk olsun. "Söyle!" kartındaki kısa açıklama tek satır olsun. |
| 08 | Beceriler / nota listesi | İyi | Yıldızları (★★★) ilerleme ile değiştirme; mevcut yıldız dili korunabilir. Kilit/onay ikonları tek sistemde. Alt "Serbest çalışma" butonu ile liste arasına fade ekle. Üst "Sıradaki ders" kartı altın vurgulu kalsın. |
| 09 | Alkışla ritim — sonuç (TestFlight) | Ekran 03 ile aynı | Ekran 03 ile aynı düzeltme. "Ölçüm ayrıntısı" bağlantısı, düz metin değil ikonlu satır olsun. |
| 10 | Dizi tanıma (2/2) | **Yazı ağır, en çok revize** | Dört kartlık metin listesini görsele çevir: bir piyano klavyesi çizimi üzerinde T/Y (tam/yarım ses) işaretleri, bir dizinin adımları görsel olarak. Metin 1 satır başlık + her kart için 3–5 kelime. |
| 11 | Ayırt et (karışık tekrar 6/6) | İyi | Renkli segment progress'i koru. "Dinle" satırlarında tekrar eden metin yerine ses ikonu + harf yeterli. Alt "Bu ses" devre dışı durumu daha açık olsun. "ADIM 3/4 · Sıradaki: Ses" alt bilgisi tek satır. |
| 12 | Çok seslilik — kaç ses | **En iyi örnek, bu dili yay** | Büyük altın ses kutusu ve üç büyük sayı butonu. Bu kalıp diğer "tek soru" ekranlarına taşınsın (ör. Ayırt et'in soru ekranı, Dizi tanıma'nın kartları). |

---

## 3. Tasarımcıya talimatlar (uyarlama)

Bu liste, Figma'da mevcut uygulamayı evrimleştirmek için önceliklidir.

**P0 — hemen**
1. Ekran 02'yi koyu temaya çevir; açık tema dışarıda kalsın.
2. Tab bar'ı tek bileşen yap; 4 sekme (Bugün · Egzersiz · Koro · Gelişim), dolgulu ikon, altın seçili durum.
3. Çakışmaları gider (ekran 03, 05, 06, 08, 09).
4. Dizi tanıma (ekran 10) metnini görsele çevir.

**P1 — bu sürüm**
5. Ana ekranlara maskot ekle (Bugün: kitap, Koro: şef, Gelişim: büyüme, oturum sonu: kupa). Maskot CTA'yı kapatmaz.
6. Durum dili: tek renk + ikon sistemi (tamam / devam / eksik / kilitli).
7. Sonuç ekranlarında yazıyı kısalt, özeti görsel 3'lü kart yap; ayrıntı açılır bölüme taşınsın.
8. Gri daire placeholder'ları kaldır ya da anlamlı hale getir.

**P2 — cila**
9. Avatar kararı (her ana ekranda ya da hiçbirinde).
10. Ekran geçiş ve maskot animasyonu prototipte gösterilsin (giriş zıplaması, sonra yavaş nefes).
11. Tüm ekranlar için kısa "boş durum" ve "hata" varyantı.

**Kurallar (değiştirilmesin)**
- Ölçüm dili aynen kalsın: "Henüz tam değil", "Puansız", "Deneysel", "Ölçülmedi" ve benzeri ifadeler silinmez, yalnız görsel olarak sadeleşir.
- Sayılar örnek/veridir; tasarımda uydurma yüzde ya da puan eklenmez.
- Metin dili Türkçe; Türkçe karakterler bozulmaz.
- Uygulama Flutter ile yapılıyor: component'ler Flutter'da karşılığı olan yapıda (buton, kart, chip, progress, tab bar) çizilsin.

---

## 4. Ne yapılmadı

- Ekranlar tek tek ölçülmedi (kontrast, dokunma alanı); bu tasarımcının kontrolünde.
- Uygulamanın kendi kodu değişmedi; bu belge yalnızca tasarım notudur.
- Ekran görüntüleri TestFlight'a ait; mağaza yayını için ayrıca hazırlanmalı.
