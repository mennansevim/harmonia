# 12 — Yaşam döngüsü: e-posta ve push (baskısız)

Skill: emails, churn-prevention · Kaynak: ENGAGEMENT_RESEARCH §4.2/4.4, ADR-043 (deneme), CONSENT-01.

## 0. Kurallar

- **İzin:** push için sistem izni + uygulama içi açık ayar; pazarlama e-postası için **İYS'ye kayıtlı açık onay** (6563, ticari elektronik ileti) `[hukuki teyit]`. İşlemsel e-postalar (veli onayı, deneme bitişi, makbuz) ayrı.
- **13 yaş altı:** hesap yok → e-posta yok. Yerel bildirim yalnız cihazda, açık izinle.
- **13–17:** pazarlama e-postası gönderilmez; yalnız işlemsel. Veliye pazarlama e-postası yalnız velinin kendi onayıyla.
- **Ton:** suçlama yok ("Seriyi kaybettin!" yok), FOMO yok, sahte aciliyet yok, maskot üzgün/ağlayan pozda değil. Günde en fazla 1 push; sessiz saatler 21:30–09:00 (yerel).
- **Seri:** affedici (ENGAGEMENT §4.4); sessiz gün hakkı anlatılır; seri kaybı ücretli kurtarmaya bağlanmaz.
- Konu satırlarında uzun tire yok.

## 1. Hoş geldin (hesap açan, pazarlama onayı veren yetişkin)

| # | Zaman | Konu TR | Konu EN | İş |
|---|---|---|---|---|
| 1 | Hesap açılınca | Vocalart'a hoş geldin | Welcome to Vocalart | Bugünkü rotaya tek buton; hesabın açtığı şeyler (koro, Premium) |
| 2 | +1 gün | Hatanı nasıl gösteriyoruz | How Vocalart shows what slipped | Nota/oktav/vuruş açıklaması örneği |
| 3 | +3 gün | Ses aralığını ölçtün mü? | Have you measured your range? | Ölçmediyse aralık testi; ölçtüyse kart paylaşma |
| 4 | +6 gün | İlk haftan | Your first week | Gerçek çalışma günleri (kendi verisi); düşükse "kısa da olsa sayılır" |
| 5 | +10 gün | Hedefine göre bir sonraki adım | Your next step | Hedef = sınav → konservatuvar rotası; koro → koro; genel → seviye yıldızları |

Örnek gövde (1, TR): "Merhaba {ad}, hesabın açıldı; artık koroya katılabilir ve Premium'u kullanabilirsin. Kişisel çalışmaların yine telefonunda kalır. Bugünkü rotan 10 dakika: [Rotaya git]. Soruların için bu e-postayı yanıtlaman yeterli."
EN: "Hi {name}, your account is ready, so you can join a choir and use Premium. Your personal practice still stays on your phone. Today's route takes 10 minutes: [Open today's route]. Just reply to this email with any questions."

## 2. Deneme (yıllık plan, 7 gün; satış açılınca)

| Zaman | Kanal | TR | EN |
|---|---|---|---|
| Başlangıç | E-posta (işlemsel) | Denemen başladı. {tarih} tarihine kadar ücretsiz; sonra ₺599,99/yıl. İptal: mağaza ayarları. | Your trial has started. Free until {date}, then {price}/year. Cancel in your store settings. |
| +2 gün | Push | Premium'da açılan bir ders seni bekliyor: {ders adı} | A Premium lesson is waiting: {lesson} |
| +5 gün (bitişe 2 gün) | E-posta + push | Denemen 2 gün sonra bitiyor. Devam etmek istemezsen mağaza ayarlarından iptal edebilirsin. | Your trial ends in 2 days. If you don't want to continue, cancel in your store settings. |
| Ödeme | E-posta | Teşekkürler. Yıllık planın açık; yenileme tarihi {tarih}. | Thanks. Your yearly plan is on; it renews on {date}. |

Hatırlatma "dönüşüm optimizasyonu" için kaldırılmaz; güven ve iade/şikâyet riskini azaltır.

## 3. Alışkanlık ve aralıklı tekrar (push, yerel)

| Tetik | TR | EN |
|---|---|---|
| Kullanıcının seçtiği saatte, bugün çalışmadıysa | Bugünkü 10 dakikan hazır. | Your 10 minutes are ready for today. |
| Tekrar günü (14/30/60/120 gün) | {seviye} seviyesi kısa bir tekrar istiyor. Yıldızını korumak için 3 dakika. | {level} is due for a quick review. 3 minutes keeps its star. |
| Haftalık yeniden test | Sesin değişti mi? Bir dakikada ölç. | Has your voice changed? Measure in a minute. |
| Sessiz gün kullanıldı | Bugün dinlenme günün. Yarın görüşürüz. | Today is your rest day. See you tomorrow. |
| Seri kırıldı (ertesi gün, 1 kez) | Yeni bir seri bugün başlayabilir. | A new streak can start today. |
| Koro ödevi son tarihine 2 gün | {eser} ödevinin son günü {tarih}. | {piece} is due on {date}. |

Frekans: kullanıcı 3 bildirimi üst üste açmazsa sıklık yarıya iner; 7 gün açmazsa haftalık özete düşer (otomatik kapanma, baskı yok).

## 4. Geri kazanma

| Segment | Zaman | Kanal | TR | EN |
|---|---|---|---|---|
| Ücretsiz, 14 gün pasif | +14 | E-posta (onaylı) | Kaldığın yer: {beceri} {basamak}. Bir ders 5 dakika. | You left off at {skill} {stage}. One lesson takes 5 minutes. |
| Ücretsiz, 30 gün pasif | +30 | E-posta | Yeni neler var: {son 2 özellik} | What's new: {two latest features} |
| İptal eden Premium | İptalde | Uygulama içi (çıkış anketi) | Neden ayrılıyorsun? Sınav bitti · Fiyat · Zaman yok · Eksik özellik · Diğer | Why are you leaving? Exam's over · Price · No time · Missing feature · Other |
| İptal "sınav bitti" | +60 gün | E-posta | Yeni sezon için çalışmaların hâlâ hesabında. | Your practice history is still here for the new season. |
| İptal "fiyat" | Kurtarma teklifi **yok** başlangıçta | — | — | — |

Churn-prevention notu: iptal akışı mağazada; uygulama içi anket isteğe bağlı ve iptali zorlaştırmaz. Kurtarma indirimi lansman sonrası veri görülünce (Van Westendorp + iptal nedenleri) değerlendirilir. "Sınav bitti" iptalleri mevsimsel churn'dür; sınav dönemi paketi (05 §5) için sinyal.

Ödeme hatası (dunning): mağaza yönetir (grace period açık olmalı `[DOLDUR: App Store/Play ayarı]`); kullanıcıya tek sade bildirim: "Ödemen alınamadı; mağaza ayarlarından kontrol edebilirsin. Premium {n} gün açık kalır."

## 5. Veli iletişimi

Yalnız işlemsel (06 §5) + velinin kendi onayıyla aylık "çalışma özeti" `[ürün kararı; öğrencinin rızası da]`: çalışılan gün sayısı, bitirilen dersler. Puan, kayıt, hata listesi gönderilmez.

## 6. Altyapı

E-posta sağlayıcı: Supabase auth SMTP Resend üzerinden çalışıyor (koro kurulumu notu); pazarlama e-postası için ayrı liste + İYS entegrasyonu gerekir `[DOLDUR: araç]`. Push: yerel bildirim (plugin kararı ENGAGEMENT §4.2); uzak push yok.
