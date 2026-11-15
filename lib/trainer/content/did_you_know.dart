import 'dart:math' as math;

import '../../domain/lang.dart';

/// One short launch-screen fact about voice, ear or rhythm. General music
/// knowledge only: no health promise and nothing about this learner.
class DidYouKnow {
  const DidYouKnow(this._tr, this._en);
  final String _tr, _en;
  String get text => tr(_tr, _en);
}

const didYouKnowFacts = <DidYouKnow>[
  DidYouKnow(
    'Ses telleri konuşurken saniyede yaklaşık 100–250 kez titreşir; tiz bir soprano notasında bu sayı 1000\'i geçer.',
    'The vocal folds vibrate about 100–250 times a second in speech; on a high soprano note that passes 1000.',
  ),
  DidYouKnow(
    'La4 notası 440 Hz\'dir. Bir oktav yukarısı tam iki katıdır: 880 Hz.',
    'The note A4 is 440 Hz. One octave up is exactly double: 880 Hz.',
  ),
  DidYouKnow(
    'Bir oktav 12 yarım sese, her yarım ses 100 cent\'e bölünür.',
    'An octave divides into 12 semitones, and each semitone into 100 cents.',
  ),
  DidYouKnow(
    'Tam beşli aralığında iki sesin frekans oranı yaklaşık 3:2\'dir.',
    'In a perfect fifth the two notes\' frequencies are in a ratio of about 3:2.',
  ),
  DidYouKnow(
    'Majör akor, kök sesin üstüne bir büyük üçlü ve bir tam beşli koyarak kurulur.',
    'A major chord stacks a major third and a perfect fifth on its root.',
  ),
  DidYouKnow(
    'Diyafram nefes alırken aşağı iner. Şarkıcıların "karından nefes" dediği şey budur.',
    'The diaphragm moves down as you breathe in. That is what singers call "breathing from the belly".',
  ),
  DidYouKnow(
    'Kendi sesimizi kayıtta farklı duyarız, çünkü konuşurken sesimizi kafatası kemiklerinden de duyarız.',
    'Our recorded voice sounds different because, while speaking, we also hear ourselves through the bones of the skull.',
  ),
  DidYouKnow(
    'İçtiğin su ses tellerine değmez; ama vücudun susuz kalmaması onların rahat titreşmesine yardım eder.',
    'The water you drink never touches the vocal folds, but staying hydrated helps them vibrate freely.',
  ),
  DidYouKnow(
    'Fısıldamak sesi sanıldığı kadar dinlendirmez. Yorgun ses için en iyisi sessizliktir.',
    'Whispering does not rest the voice as much as people think. Silence is best for a tired voice.',
  ),
  DidYouKnow(
    'Mutlak kulak nadirdir; müzisyenlerin asıl kullandığı göreli kulak ise çalışarak gelişir.',
    'Absolute pitch is rare; the relative pitch musicians really rely on grows with practice.',
  ),
  DidYouKnow(
    'Kısa ve sık çalışmak, uzun ve seyrek çalışmaktan daha kalıcı öğrenme sağlar.',
    'Short, frequent practice sticks better than long, rare sessions.',
  ),
  DidYouKnow(
    'İnsan kulağı yaklaşık 20 Hz ile 20.000 Hz arasını duyar; üst sınır yaşla birlikte düşer.',
    'The human ear hears roughly 20 Hz to 20,000 Hz; the upper limit drops with age.',
  ),
  DidYouKnow(
    'Piyanoda 88 tuş vardır; en pes La sesi 27,5 Hz\'dir.',
    'A piano has 88 keys; its lowest A sounds at 27.5 Hz.',
  ),
  DidYouKnow(
    'Do-re-mi hece adları, 11. yüzyılda Guido d\'Arezzo\'nun bir ilahinin dize başlarından kurduğu sisteme dayanır.',
    'The do-re-mi syllables go back to Guido of Arezzo, who took them from the line openings of a hymn in the 11th century.',
  ),
  DidYouKnow(
    'Metronomu 1815\'te Johann Maelzel patentledi. Beethoven tempo işaretlerinde onu ilk kullanan bestecilerdendi.',
    'Johann Maelzel patented the metronome in 1815. Beethoven was among the first composers to mark tempos with it.',
  ),
  DidYouKnow(
    'Türk müziğindeki 9/8\'lik aksak ölçü çoğunlukla 2+2+2+3 diye sayılır.',
    'The 9/8 aksak metre of Turkish music is usually counted 2+2+2+3.',
  ),
  DidYouKnow(
    'Senkop, vurgunun beklenen güçlü vuruştan zayıf zamana kaymasıdır.',
    'Syncopation is an accent moved from the expected strong beat to a weak one.',
  ),
  DidYouKnow(
    'Vibrato çoğunlukla saniyede 5–7 dalgalanma hızındadır.',
    'Vibrato usually moves at about 5–7 waves a second.',
  ),
  DidYouKnow(
    'Bir koronun dört temel ses grubu soprano, alto, tenor ve bastır.',
    'The four basic voice groups of a choir are soprano, alto, tenor and bass.',
  ),
  DidYouKnow(
    '"A cappella" İtalyanca "kilise usulü" demektir: çalgı eşliği olmadan söylemek.',
    '"A cappella" is Italian for "in chapel style": singing with no instruments.',
  ),
  DidYouKnow(
    'Araştırmalar, birlikte şarkı söyleyen koristlerin nefes ve kalp ritimlerinin eşzamanlanma eğiliminde olduğunu gösteriyor.',
    'Studies show that choir singers\' breathing and heart rhythms tend to fall into step as they sing together.',
  ),
  DidYouKnow(
    'Ünison herkesin aynı sesi söylemesidir; temiz bir ünison koronun en zor işlerinden biridir.',
    'Unison means everyone sings the same note; a clean unison is one of the hardest things a choir does.',
  ),
  DidYouKnow(
    '"Allegro" İtalyanca "neşeli" demektir; müzikte hızlı ve canlı tempoyu anlatır.',
    '"Allegro" is Italian for "cheerful"; in music it marks a fast, lively tempo.',
  ),
  DidYouKnow(
    'Birkaç dakikalık hafif ısınma, sesi çalışmaya hazırlar; tıpkı koşudan önce esnemek gibi.',
    'A few minutes of gentle warm-up readies the voice for work, much like stretching before a run.',
  ),
  DidYouKnow(
    'Bir sesi iki katı frekansta söylersen aynı notanın bir oktav tizini söylemiş olursun.',
    'Sing a sound at double its frequency and you sing the same note an octave higher.',
  ),
  DidYouKnow(
    'Erkek sesleri ergenlikte yaklaşık bir oktav kalınlaşır; kız sesleri de birkaç ses pesleşir.',
    'Boys\' voices drop by about an octave at puberty; girls\' voices lower by a few notes too.',
  ),
  DidYouKnow(
    'Dakikada 60 vuruşluk tempoda her vuruş tam bir saniye sürer.',
    'At a tempo of 60 beats a minute, each beat lasts exactly one second.',
  ),
  DidYouKnow(
    'Batı müziğindeki 12 ses eşit aralıklıdır; Türk makam müziği ise bir tam sesi daha küçük parçalara, komalara ayırır.',
    'The 12 notes of Western music are evenly spaced; Turkish makam music splits a whole tone into smaller steps called commas.',
  ),
];

/// A launch fact; [after] is never repeated straight away.
DidYouKnow pickDidYouKnow(math.Random random, {DidYouKnow? after}) {
  final pool = [
    for (final f in didYouKnowFacts)
      if (!identical(f, after)) f,
  ];
  return pool[random.nextInt(pool.length)];
}
