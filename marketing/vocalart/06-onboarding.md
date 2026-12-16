# 06 — Onboarding: ilk 60 saniye, aktivasyon, veli onayı

Skill: onboarding, signup · Kaynak: `lib/trainer/onboarding/onboarding_flow.dart`, ADR-044, GROWTH F2, `site/veli-onayi.html`.

## 1. Bugünkü akış (kodda)

1. Karşılama: maskot "Merhaba! Ben ses rehberin. Önce tanışalım." / "Hi! I'm your voice guide. Let's meet first."
2. Dil.
3. Ad (isteğe bağlı, "Adın yalnız bu cihazda kalır").
4. Hedef: "Ne için çalışıyorsun?" (çoklu; ilki ana hedef; "Bir korodayım ya da koro yönetiyorum" seçeneği Koro sekmesini açar).
5. Seviye: "Bildiklerini tekrar ettirmeyeyim; nereden başladığını söyle." + "Biliyorsan kısa bir testle ileri atla."
6. Günlük süre: "Az ama her gün, çok ama seyrekten iyidir."
7. Hesap: Apple / Google / e-posta / **Hesapsız başla** (guest-first).
8. Hazır: "Hazırsın, {ad}!" Birincil eylem **aralık testi** (ADR-044); mikrofon izni yalnız testte "Başla"ya basınca.

**Açık:** aralık testi henüz ilk 60 saniye içinde değil (GROWTH G1 kapısı); 7 adım var.

## 2. Hedef akış (öneri, ürün kararı gerekir)

Amaç: ilk "aha" anı **60 saniye içinde**, hesap istemeden.

| Saniye | Ekran | TR | EN |
|---|---|---|---|
| 0–5 | Karşılama | Merhaba! Ben ses rehberin. Bir dakikada ses aralığını ölçelim mi? | Hi! I'm your voice guide. Shall we measure your range in a minute? |
| 5–10 | Hedef (tek dokunuş) | Ne için buradasın? Kulağım · Sınavım · Sesim · Koro | What brings you here? My ear · An exam · My voice · Choir |
| 10–15 | Kulaklık | Kulaklık takarsan sonuç daha güvenilir olur. | Headphones make the result more reliable. |
| 15–20 | Mikrofon ön açıklaması (sistem izninden önce) | Sesini yalnız bu ölçüm için dinleriz; kayıt telefonda kalır. | We listen only for this measurement; nothing leaves your phone. |
| 20–45 | Aralık testi | Rahat bir sesten başla, aşağı in… şimdi yukarı çık. | Start somewhere comfortable, go low… now go high. |
| 45–60 | Sonuç + kart | Aralığın: {low} – {high}. Bu ölçülen aralık; ses tipi değil. | Your range: {low} – {high}. A measured range, not a voice type. |
| 60+ | Kısa kurulum | Süre ve seviye (atlanabilir) → ilk 3 dk rota | Time and level (skippable) → first 3-minute route |

**Mikrofon reddi / sessiz ortam:** "Sorun değil. Kulak eğitimiyle başlayalım; aralığı istediğin zaman ölçebilirsin." / "No problem. Let's start with ear training; you can measure your range any time." → dokunmalı nota tanıma turu (ölçülmüş, mikrofonsuz). Aha anı yine kurulur.

**Hedef "Sınavım" seçildiyse:** aralık testi yerine (veya sonrasında) 5 soruluk aralık tanıma turu + "Konservatuvar rotan hazır" ekranı. Sınav adayı için aha anı "hatamı gösterdi"dir, kart değil.

**Hedef "Koro" seçildiyse:** aralık testi → "Partini şefin belirler; bu aralık ona yardımcı bir bilgi." → davet kodu girişi.

## 3. Aktivasyon tanımı

| Seviye | Tanım | Neden |
|---|---|---|
| **Aha** | İlk oturumda en az bir geçerli ölçüm sonucu (aralık testi tamamlandı **veya** 5 dokunmalı soru bitti) | Ürün değerini gösterir |
| **Aktive** | İlk 7 gün içinde **3 farklı günde** geçerli çalışma (düşük doğru oranı da çalışmadır; açılış/demo sayılmaz) | Alışkanlık sinyali; COMMERCIAL_BENCHMARK deney 1 |
| **Paylaşım aktivasyonu** | Kart açıldı → paylaşım istendi | Viral döngü (07) |

Geçersiz denemeler (mock, synthetic, unverified) aktivasyona sayılmaz (AGENTS kuralı).

## 4. Hesap (signup) ilkeleri

- Guest-first korunur: "Pratik hesapsız da çalışır; koro ve Premium hesap ister." (mevcut metin)
- Hesap ilk kez gerektiğinde istenir: koroya katılma, Premium, arkadaş/lig, cihazlar arası yedek.
- Hesap ekranı başlığı TR: "Koro ve Premium için hesap" / EN: "An account for choir and Premium". Not: gizlilik politikasına göre kişisel çalışma yalnız telefonda kalır; hesap bugün ilerleme yedeği **değildir**, bu fayda vaat edilmez.
- Doğum yılı beyanı hesap açılışında; 13 altı → hesap açılmaz, hesapsız devam.

## 5. Veli onayı (13–17) metinleri

**Uygulama içi (genç kullanıcıya):**

| Adım | TR | EN |
|---|---|---|
| Bilgi | Koro ve Premium için velinin onayı gerekiyor. Velinin e-posta adresini yaz; ona bir onay bağlantısı gönderelim. | Choir and Premium need a parent's consent. Enter a parent's email and we'll send them a link. |
| Gönderildi | Bağlantı gönderildi. Onay gelene kadar çalışmaya devam edebilirsin. | Link sent. You can keep practising while you wait. |
| Bekliyor | Velin henüz onaylamadı. Bağlantıyı yeniden gönder? | Not confirmed yet. Send the link again? |
| Onaylandı | Velin onayladı. Koro ve Premium artık açık. | Your parent confirmed. Choir and Premium are open. |

**Veliye e-posta (işlemsel, pazarlama değil):**

- Konu TR: `Çocuğunuzun Vocalart hesabı için onayınız` · EN: `Your consent for your child's Vocalart account`
- Gövde TR: "Merhaba, çocuğunuz Vocalart'ta (kulak, ritim ve ses çalışma uygulaması) hesap açtı. Onayınızla çevrimiçi bir koroya katılabilir ve Premium satın alabilir. Hesap e-posta adresini, koroda görünen adı, partiyi, koroya gönderilen kayıtları ve yorumları, doğum yılını ve abonelik durumunu işler. Hesapsız çalışma telefonda kalır. Uygulamada reklam yoktur. [Onaylıyorum] Bu e-postayı beklemiyorsanız bir şey yapmanız gerekmez."
- Gövde EN: mirror of `site/veli-onayi.html` EN text + "There are no ads in the app. If you weren't expecting this email, you don't need to do anything."
- Not: `site/veli-onayi.html` metni "şan ve koro çalışma uygulaması" diyor; ADR-047 sonrası "kulak, ritim ve ses çalışma uygulaması" olarak güncellenmesi önerilir (site değişikliği ayrı iş).

## 6. Takılan kullanıcı

| Sinyal | Tepki |
|---|---|
| Aralık testi yarıda bırakıldı | Bugün ekranında tek kart: "Aralığını bir dakikada ölç" (1 kez) |
| İlk gün sonrası 2 gün yok | Yerel bildirim (izin verdiyse): 12 §3 |
| Hep aynı beceri | 15 dk seans önerisi: zayıf beceri adımı |

## 7. Ölçüm

Adım bazlı terk oranı (analitik sağlayıcı gerekir, 13): karşılama → hedef → izin → test bitti → kart görüldü → ilk rota bitti. Karar kapısı: testi bitiren / install > %70 (GROWTH); tutmazsa adım azalt.
