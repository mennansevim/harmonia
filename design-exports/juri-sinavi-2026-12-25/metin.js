// Jürinin bütün sözleri ve klip adları burada. Prova da klip listesi de bu dosyayı okur.
// Dosya adı = klip adı: klipler/A01-karsilama.mp4. Yoksa yer tutucu görünür.
const SOZ = {
  // A: karşılayan üye
  'A01-karsilama': 'Merhaba, hoş geldin. Adını alalım.',
  'A02-siralama': 'Teşekkürler. Önce piyanodan sesler duyacaksın, sonra bir ezgi ve ritim.',
  'A03-eser-haberi': 'En sonda hazırladığın eseri dinleyeceğiz.',
  'A04-rahatla': 'Acelemiz yok. Rahat bir duruş al, hazır olunca başlayalım.',
  'A05-ezgiye-gecis': 'Güzel, devam ediyoruz. Bir nefes al, sırada ezgi var.',
  'A05b-ezgiye-gecis-notr': 'Bu bölüm bitti. Bir nefes al, sırada ezgi var.',
  'A06-esere-gecis': 'Güzel, işitme bölümü bitti. Şimdi eserini dinleyelim. Ne söyleyeceksin?',
  'A06b-esere-gecis-notr': 'İşitme bölümü bitti. Şimdi eserini dinleyelim. Ne söyleyeceksin?',
  'A07-esere-basla': 'Teşekkürler. Hazır olunca başla.',
  'A08-eser-yeterli': 'Teşekkürler, bu kadarı yeterli.',
  'A09-eser-bitti': 'Teşekkür ederiz.',
  'A10-kapanis': 'Teşekkür ederiz, sınavın bitti. Geçmiş olsun.',
  // P: piyanodaki üye
  'P01-tek-ses': 'Tek seslerle başlıyorum. Ses bitince “na” ile söyle.',
  'P02-ikincisi': 'İkincisi.',
  'P03-sonuncusu': 'Ve sonuncusu.',
  'P04-tekrar': 'Tabii, bir kez daha çalıyorum.',
  'P05-ezgi': 'Kısa bir ezgi çalacağım. Sonuna kadar dinle, sonra söyle.',
  'P06-ritim': 'Şimdi ritim. Dinle, sonra alkışla.',
  'P07-aksak': 'Bu aksak, beş sekizlik. Dinle, sonra alkışla.',
  'P08-ses-alistirmasi': 'Şimdi kısa bir ses alıştırması. Beş ses çıkıp ineceğiz, benden sonra söyle.',
  'P09-yarim-ses': 'Yarım ses yukarıdan.',
  'P10-daha-pesten': 'Eserinin başını bir de daha pesten söyler misin? Rahat ettiğin yerden başla.',
  'P11-iki-ses': 'Şimdi iki ses birlikte. Önce kalın olanı söyle.',
  'P12-uc-ses': 'Üç ses. Yine kalından inceye.',
  'P13-dort-ses': 'Son olarak dört ses.',
};
// Piyano kayıtları gelene kadar provada kullanılmayanlar.
const SONRA = ['P11-iki-ses', 'P12-uc-ses', 'P13-dort-ses'];

// Sessiz bekleme döngüleri.
const DONGU = {
  'A-dinliyor': ['Seni dinliyor', 'listens attentively and looks at the candidate, small natural blinks, a slow breath'],
  'A-yaziyor': ['Not alıyor', 'looks down and writes a short note on the paper, then keeps writing calmly'],
  'P-dinliyor': ['Seni dinliyor', 'listens calmly and looks at the candidate over the music stand, small natural blinks'],
  'P-caliyor': ['Piyano çalıyor', 'plays the piano calmly, eyes on the keys, only the shoulders move slightly, hands stay hidden behind the music stand'],
};

const KISI = {
  A: { ad: 'Karşılayan üye', tarif: 'a fictional woman in her early fifties, short dark bob with some grey, thin round glasses, navy blazer over a cream blouse, sitting behind a plain wooden table with a few sheets of paper and a pen' },
  P: { ad: 'Piyanodaki üye', tarif: 'a fictional man in his late thirties, short dark hair, trimmed beard, burgundy knit sweater over a white shirt, sitting behind a black piano that faces the camera, music stand in front of the chest' },
};
const ODA = 'Vertical 9:16, locked-off camera at the eye level of a standing candidate about two metres away, waist-up framing, person centred within the middle 60% of the frame, eyes one third down from the top of the frame, table or piano edge two thirds down. Bright, plain conservatory exam room, the same plain light grey wall behind, no window or furniture visible, soft daylight from the left. Photorealistic, natural skin, no text, no logo.';

const sozSuresi = (id) => Math.round((SOZ[id].length / 14 + .7) * 10) / 10; // saniye, yer tutucu için tahmin
function istem(id) {
  const k = KISI[id[0]];
  if (KISI[id]) return `${k.tarif[0].toUpperCase()}${k.tarif.slice(1)}. ${ODA} Still photograph. Neutral, calm expression, mouth closed, looking at the candidate. ${id === 'P' ? 'Hands hidden behind the music stand.' : 'Hands resting on the table.'} Does not resemble any real person.`;
  return SOZ[id]
    ? `${k.tarif[0].toUpperCase()}${k.tarif.slice(1)}. ${ODA} The person looks at the candidate and says in natural Turkish, calm, polite and neutral: "${SOZ[id].replace(/[“”]/g, "'")}" Mouth closed in the first and last half second. Starts and ends in the same neutral pose. Hands ${id[0] === 'P' ? 'hidden behind the music stand' : 'resting on the table'}.`
    : `${k.tarif[0].toUpperCase()}${k.tarif.slice(1)}. ${ODA} The person ${DONGU[id][1]}. Does not speak, mouth closed, no smile and no frown. Seamless loop, the first and last frame are the same neutral pose. No sound.`;
}
