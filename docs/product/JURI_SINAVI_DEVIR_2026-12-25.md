# SINAV-JURI-01 · Devir notu (25 Aralık 2026)

Bu not, işi önceki sohbeti görmeden sürdürecek kişi ya da model içindir. Önce `AGENTS.md`, sonra bu not,
sonra `JURI_SINAVI_ONERI_2026-12-25.md` okunmalı.

## 1. Durum

- Araştırma, öneri ve tarayıcıda çalışan tıklanabilir prova hazır. **Uygulama kodu yazılmadı.**
- Kullanıcı uygulamadaki ilk sürüm için "Başla" dedi, kod yazılmadan "beklet şimdilik" dedi. İş beklemede;
  kaldığı yer aşağıdaki tasarım (bölüm 4).
- Klipler kullanıcıda: jüriyi yapay zekâ araçlarıyla kendisi üretecek. `klipler/` klasöründe henüz klip yok.
- **Dosyalar yerel `main` dalına commit edildi**; GitHub'a gönderilip gönderilmediğini `git status -sb` gösterir.
  Gönderilmeden başka bir bilgisayar ya da yeni bir `git clone` bunları görmez.

## 2. Fikir (kullanıcının isteği)

Öğrenci iki kişilik, çok gerçekçi bir jürinin önüne çıkar. Jüri ne isteneceğini anlatır; piyanodan tek ses,
iki, üç ve dört ses, ezgi, ritim ve aksak ritim sorar. Sonra öğrencinin seçtiği eseri dinler, eserin başını daha
pesten isteyebilir. Arada kısa, sakinleştirici sözler söyler.

## 3. Kararlar

| Konu | Durum |
|---|---|
| Jüri nasıl yapılacak | **Karar:** yapay zekâ klipleri, kullanıcı üretir; o zamana kadar yer tutucu |
| Kadraj | **Karar:** ikisi yan yana, hep öğrencinin karşısında |
| Jürinin sözleri | **Onaylandı**, değiştirilmez. Tek kaynak: `design-exports/juri-sinavi-2026-12-25/metin.js` |
| "Güzel, devam ediyoruz" | **Karar:** yalnız bölüm aralarında, yanıttan bağımsız |
| "Daha pesten söyler misin?" | **Karar:** ses genişliğinden sonra, sabit istek; eğitimci görüşü açık |
| Hangi sınav temel | Açık. Öneri: konservatuvar ilk aşaması, müzik öğretmenliği ve GSL'nin ortak bölümü |
| Tekrar hakkı | Açık. Öneri: her soruda bir kez |

Son iki öneri kullanıcıya "aksini söylemezsen böyle ilerlerim" diye sunuldu; itiraz etmeden "Başla" dedi.

## 4. Uygulamadaki ilk sürüm: hazır tasarım

Kullanıcı istemeden koda başlanmaz. Bu bölüm tasarımdır, denenmiş kod değildir.

**Yer.** Yeni klasör `lib/trainer/exam/jury/`; `MockExamScreen` listesinin başında "Jüri karşısında" kartı.
Bugünkü istasyonlar ve Premium girişi (`openMockExam`) olduğu gibi kalır.

**Parçalar.** Onaylı sözler (`metin.js` ile bir kez karşılaştırılır; İngilizcesi `tr()` için taslaktır), adım listesi,
akışı yöneten denetleyici, mikrofon arayüzü, oda çizimi, ekran.

**Adımlar**

| Bölüm | Sözler | Öğrenci |
|---|---|---|
| Kapı | – | "İçeri gir"; mikrofon izni burada istenir |
| Karşılama | A01 | Adını söyler (mikrofon kapalı) |
| | A02, A03, A04 | "Hazırım" |
| Tek ses ×3 | P01, P02, P03 | Söyler |
| Ezgi | A05, P05 | Söyler |
| Ritim | P06 | Alkışlar |
| Aksak 5/8 | P07 | Alkışlar |
| Eser | A06 | Eserin adını söyler (mikrofon kapalı) |
| | A07, sonra A09 ya da süre dolunca A08 | Eserini söyler (mikrofon kapalı) |
| Ses genişliği ×3 | P08, P09, sözsüz | Beş sesi çıkıp iner, her seferinde yarım ses yukarıdan |
| Daha pesten | P10 | Eserin başını söyler (mikrofon kapalı) |
| Kapanış | A10 | Özet |

Tekrar istenirse P04 söylenir. A05b ve A06b kullanılmayan nötr seçeneklerdir. P11–P13 kayıtları bekler.

**Kurallar**
- **Hiçbir şey ölçülmez ve saklanmaz:** puan, doğru/yanlış, XP, geçmiş kaydı yok. `readRecording` ve analiz çağrılmaz.
- **2/3/4 ses kapalı:** kapıda ve özette "piyano kayıtları bekleniyor" yazar. Sentetik akor ya da tek seslerden
  karışım kullanılmaz (`AGENTS.md`).
- **Mikrofon** yalnız tek ses, ezgi, ritim ve ses genişliğinde, piyano bittikten yaklaşık yarım saniye sonra
  açılır. İki işi var: ışık ve cevabın bittiğini anlamak. "Mikrofon açık" yazısı ancak gerçekten açılınca çıkar.
- **Özet:** yapılan bölümler, kaç tekrar istendiği, öğrencinin "Zorlandım" işaretleri ve ilgili çalışmaya geçiş.
- "Bitirdim" düğmesi hep durur. İzin verilmezse sınav mikrofonsuz tamamlanır.
- Kesilince (arama, kulaklık, uygulamadan çıkış) sınav durur; "Devam et" aynı soruyu baştan sorar ve tekrar
  hakkını yemez. Bluetooth yüzünden sürekli kesilirse diye "Mikrofonsuz devam et" de olur.
- Jüri kurgusaldır; klipler gelince "yapay zekâ" bilgisi girişte ve ekranda küçük bir işaretle görünür.
- Video paketi (`video_player`) klipler gelene kadar eklenmez; jüri yeri klip adıyla anahtarlanır.

**Müzik içeriği.** Yükseklik `echoRange` + `placeMelody` ile öğrencinin aralığına konur. Ezgi `echoLevels`'ın beş
sesli düzeyinden, düz ritim `rhythmLadderPatterns`'ın başından, 5/8 `draftAksakPatterns`'ın ilkinden gelir.
Hepsi eğitimci onayı bekleyen taslaktır. Çalma: `TrainerAudio.play(recordedPiano: true, evenLevels: true)`.

**Koddan çıkan tuzaklar**
- `PluginAudioLabBackend(livePcm: true)` yaklaşık 44 saniyede dolar ve hata verir; eser bu yüzden mikrofonsuzdur.
- Bütün sınavda tek bir mikrofon nesnesi: her sırada `startCapture`, sonra `discardCapture`; çıkışta `close`.
- `TrainerAudio.play` hatayı yutar. Çalmanın bittiğinin tek kanıtı `onPresented`; gelmezse mikrofon açılmaz,
  "Yeniden çal" sunulur. `TrainerAudio.silent()` bunu hiç çağırmaz, testte sahte oynatıcı gerekir.
- `recordedPiano: true`, kayıt yoksa sessizce sentetiğe döner. Bütün aralıklarda kayıttan çaldığı test edilmeli.
- `PatternGuide` olduğu gibi kullanılmaz: her ses oturumu olayında ve izin penceresinde durur.
- Telefonların ses düzeyi ayarlı değildir: "bitti" algısı oda sessizliğine göre göreli olmalı, ses duyulmadan
  asla bitirmemeli, alkışta daha uzun sessizlik beklemeli.
- Provadaki süreler (4,5–6,5 sn, eserde 25 sn) örnektir; uygulamada daha geniş tutulmalı.

**Test edilecekler.** Kapıdan özete tam geçiş; jüri ya da piyano konuşurken ve çalma başarısızken mikrofonun
açılmaması; tek tekrar; izinsiz tamamlanma; sıra ortasında çıkınca kaydın atılması; 320 piksel ve iki kat yazı,
açık ve koyu tema. Sonra `dart tool/quality_check.dart`, simülatör, `CURRENT_ROADMAP.md` ve `IMPLEMENTATION_LOG.md`.

## 5. Dosyalar

| Yol | İçerik |
|---|---|
| `docs/product/JURI_SINAVI_ONERI_2026-12-25.md` | Öneri: bulgular, akış, kararlar, adımlar |
| `docs/research/research_notes/Konservatuvar jüri sınavı simülasyonu/` | Dört araştırma notu, kaynaklarıyla |
| `design-exports/juri-sinavi-2026-12-25/index.html` | Tıklanabilir prova |
| `design-exports/juri-sinavi-2026-12-25/klipler.html` | Klip listesi ve kopyalanabilir istemler |
| `design-exports/juri-sinavi-2026-12-25/klipler/BENIOKU.md` | Kliplerin nasıl konacağı |
| `design-exports/koro-jole-2026-12-24/kayitlar.js`, `ses.js` | Provanın piyano sesleri; prova bunlarsız çalışmaz |

Provayı açmak için depo kökünde şu komut çalıştırılır, sonra `http://localhost:8766/juri-sinavi-2026-12-25/` açılır:

```bash
python3 -I -m http.server 8766 --directory design-exports
```

## 6. Kullanıcıdan beklenenler

1. `A.png` ve `P.png` (iki jürinin hareketsiz görüntüsü), sonra üç deneme klibi: `A-dinliyor`, `P-caliyor`,
   `A01-karsilama`. Beğenilirse prova için gereken 26 klibin kalanı. Dosya adı klip adıyla aynı olmalı.
2. İki, üç ve dört ses için piyano kayıtları.
3. Eğitimci görüşü ve gerçek telefon denemesi.
4. 2020 (`vpl8hSe2omU`) ve 2021 (`35VH67Rlwss`) YouTube sınav canlandırmalarını birinin dinlemesi.

## 7. Bilinmeyenler ve denenmeyenler

- Gerçek konservatuvar jürisi kaydı bulunamadı; videoların sesi duyulmadı. Kılavuzlarda iki kişilik jüri ve
  jürinin eseri bir oktav pesten istemesi görülmedi (ses alıştırması belgeli). MEB 2026 GSL ana kılavuzu okunmadı.
- Google'ın video modelleri, 18 yaş altının erişebileceği uygulamalarla ilgili şart netleşmeden kullanılmaz.
- Prova tarayıcıda baştan sona geçti; piyano sesi kulakla dinlenmedi, gerçek telefonda açılmadı.
- Uygulamada Bluetooth kulaklık, hoparlör ve mikrofon geçişi ile "bitti" algısı ancak gerçek telefonda anlaşılır.

## 8. İzin gerektirenler

Ücretli servis, commit, push, TestFlight ve dış mesaj için kullanıcının açık onayı gerekir. Klip üretilmez,
onaylı sözler değiştirilmez.

## 9. Yeni hesapta ilk mesaj

> `docs/product/JURI_SINAVI_DEVIR_2026-12-25.md` dosyasını oku ve jüri sınavının uygulamadaki ilk sürümünü
> kodlamaya başla. Klipler gelene kadar yer tutucu kullan. Commit yapma.
