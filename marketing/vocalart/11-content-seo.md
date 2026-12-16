# 11 — İçerik, SEO, programmatic SEO, ücretsiz araç

Skill: content-strategy, programmatic-seo, ai-seo, free-tools · Site: vocalart.app (bugün statik HTML, `site/`). Arama hacmi verisi **yok**; öncelikler ürün uyumuna ve sezona göre `[DOLDUR: Search Console / Keyword Planner sonrası güncelle]`.

## 1. İçerik sütunları

| Sütun | Kitle | Örnek konu kümeleri | Ürün bağlantısı |
|---|---|---|---|
| Konservatuvar hazırlık | P2, P3 | Özel yetenek sınavı bölümleri, ezgi tekrarı, aralık, ritim, müzikal bellek; sınav takvimi | Konservatuvar rotası, deneme sınavı |
| Kulak eğitimi temelleri | P1 | Aralık tanıma, majör/minör, derece/solfej, movable-do vs fixed-do | Kulak eğitimleri |
| Ses ve aralık | P1, koro | Ses aralığı nasıl bulunur, ısınma, nefes | Aralık testi, nefes |
| Koro | P5 | Evde parti çalışma, ödev, şefin dinleme rutini | Koro modülü |
| Veli rehberi | P3 | Çocuğum müzik sınavına hazırlanıyor, ne yapmalı | Veli bölümü |

## 2. Öncelikli makaleler (ilk 10)

| # | TR başlık | EN karşılığı | Niyet | Not |
|---|---|---|---|---|
| 1 | Konservatuvar özel yetenek sınavı: işitme bölümleri ve evde hazırlık | How music-school aural entrance tests work | Bilgi + ticari | Okul kılavuzlarına link, son kontrol tarihi; okul adıyla resmî eşdeğerlik iddiası yok |
| 2 | Ses aralığı nasıl bulunur? (ve neden ses tipiyle aynı şey değil) | How to find your vocal range | Bilgi | Ücretsiz araca (§5) bağlanır |
| 3 | Aralık tanıma: kulakla aralıkları ayırmanın 6 adımı | Interval recognition step by step | Bilgi | |
| 4 | Movable-do ve fixed-do: Türkiye'de hangisi? | Movable-do vs fixed-do | Bilgi | Eğitimci gözden geçirmesi |
| 5 | Ezgi tekrarı sınavına nasıl çalışılır | How to practise melody echo | Bilgi | |
| 6 | Ritim diktesi: başlangıç rehberi | Rhythm dictation for beginners | Bilgi | |
| 7 | Majör mü minör mü? Kulakla ayırt etmek | Major vs minor by ear | Bilgi | Quiz embed |
| 8 | Koroda evde parti çalışmak için 5 alışkanlık | How choir singers practise parts at home | Bilgi | Şef katkısı (izinle) |
| 9 | Veliler için: çocuğum konservatuvara hazırlanıyor | A parent's guide to music-school exams | Bilgi | |
| 10 | Kulak eğitimi uygulamaları karşılaştırması (dürüst liste) | Ear training apps compared | Ticari | 02 §4 kurallarıyla |

Sezon: 1, 5, 9 Ocak–Mart (erken hazırlık) ve Haziran–Ağustos (sınav öncesi) yeniden güncellenir.

**E-E-A-T:** konservatuvar makaleleri bir müzik eğitimcisi tarafından gözden geçirilir; yazar/gözden geçiren adı ve tarihi görünür `[DOLDUR: eğitimci]`. Eğitimci onayı yoksa "gözden geçirildi" denmez.

## 3. Programmatic SEO

Playbook: "sözlük + araç" (her sayfada gerçek, üretilmiş değer: ses örneği + mini quiz).

| Şablon | URL | Sayfa sayısı | Benzersiz değer | Kapı |
|---|---|---|---|---|
| Aralık sayfaları | `/tr/aralik/{kucuk-ucluk}` · `/en/interval/{minor-third}` | 13 aralık × 2 dil (+ çıkıcı/inici) | Çalan ses örneği, tanıdık ezgi başlangıcı (telifsiz, kamu malı ezgiler), 5 soruluk quiz | Ses örnekleri uygulamanın kendi sentez/piyano örneklerinden; lisans net |
| Akor kaliteleri | `/tr/akor/{majör}` | 4–7 × 2 | Örnek, quiz | Aynı |
| Diziler/modlar | `/tr/dizi/{dorian}` | 7–10 × 2 | Örnek, quiz | Aynı |
| Okul sınav sayfaları | `/tr/sinav/{okul-bolum}` | `[DOLDUR: doğrulanmış kılavuzu olan okullar]` | Kılavuzdaki işitme bölümlerinin özeti, kaynak PDF linki, son kontrol tarihi, "genel işitme denemesi" ile eşleme | **Her sayfa resmî kılavuzla kontrol**, yıllık güncelleme; okulun logosu/markası yok; "resmî" iddiası yok. Doğrulanamayan okul sayfası açılmaz |

Kalite kuralları: ince sayfa yok (her sayfada çalışan quiz), kanonik URL, `hreflang` TR/EN, iç linkleme (aralık → ilgili akor → ilgili makale → uygulama), sitemap. İlk dalga yalnız aralık sayfaları (26), Search Console indeks durumu izlenir; sonra genişler.

Teknik: `site/` statik; şablonlar basit bir üretici betikle (ör. Python + Jinja) HTML'e basılabilir. Site değişikliği ayrı iş, bu pakette yapılmadı.

## 4. AI arama görünürlüğü (ai-seo)

- Her makalenin başında 2–3 cümlelik net cevap kutusu ("Ses aralığı, rahatça söyleyebildiğin en pes ve en tiz nota arasıdır…").
- SSS bölümleri `FAQPage` şeması; uygulama `SoftwareApplication` şeması (puan alanı **boş**; uydurma `aggregateRating` yok).
- Tutarlı varlık bilgisi: "Vocalart, kulak, ritim, hafıza ve ses çalışma uygulaması; iOS ve Android; Türkçe ve İngilizce." Her yerde aynı cümle.
- `llms.txt` (düşük maliyet): ürün özeti, ne yapmaz, linkler.
- Karşılaştırma sorularında (ör. "Türkçe kulak eğitimi uygulaması") alıntılanmak için 10 numaralı dürüst liste sayfası.

## 5. Ücretsiz web aracı: online ses aralığı testi + aralık kulak testi

| Soru | Cevap |
|---|---|
| Problem | "Ses aralığım ne?" ve "Aralıkları duyabiliyor muyum?" |
| Ürüne bitişik mi | Evet; uygulamanın edinim kancasının web versiyonu |
| Kapsam (MVP) | (a) Aralık kulak testi: 10 soru, tarayıcıda ses çalar, sonuç + açıklama; mikrofon yok, ölçüm dokunma. (b) Ses aralığı testi: Web Audio + mikrofon; **ancak** uygulamadaki analizörle aynı mantık ve cihaz/tarayıcı doğrulaması yapılırsa |
| Önce hangisi | **(a)**: mikrofon doğruluğu riski yok, hızlı. (b) uygulamanın cihaz kapısı geçtikten sonra |
| Sonuç | "Uygulamada her gün devam et" + mağaza rozetleri; e-posta isteğe bağlı (İYS onay kutusu, işaretsiz) |
| Gizlilik | Ses tarayıcıda işlenir, sunucuya gitmez; sonuç URL parametresinde yok |
| Çocuklar | Yaş sorulmaz; e-posta formu 13 altı için uygun değil uyarısı `[hukuki teyit]` |
| Ölçüm | Araç kullanımı → mağaza tıklaması (UTM) |
| SEO | `/tr/kulak-testi`, `/tr/ses-araligi-testi`, `/en/ear-test`, `/en/vocal-range-test` |

Puan kartı (free-tools): arama niyeti yüksek, ürünle bitişik, yapım 1–2 hafta (a için), bakım düşük → **yap**, lansmandan sonraki ilk iş.

## 6. Dağıtım

Her makale → 1 kısa video (08 hook bankası) + 1 LinkedIn notu + hocalara "öğrencinle paylaş" e-postası (onaylı liste). Takvim: ayda 4 makale (ilk 3 ay), programmatic dalgalar ayrı.
