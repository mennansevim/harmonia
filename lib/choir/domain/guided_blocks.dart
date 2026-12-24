import 'choir.dart';

/// Guided choir blocks (KORO-EX-01 Faz 2a,
/// docs/product/KORO_EGZERSIZ_PLANI_2026-12-09.md §3): short timed steps
/// read off the screen. They are class B: no microphone, no score and
/// nothing stored. Only the part lessons ([partBlock]) sound: their steps
/// have a piano pattern in part_lessons.dart.
///
/// Developer draft written for Vocalart in general vocal-pedagogy terms;
/// every block waits for educator review (EDU-01) before it may drop the
/// draft label. Nothing here diagnoses technique or health.
class GuidedStep {
  const GuidedStep({
    required this.id,
    required this.titleTr,
    required this.titleEn,
    required this.howTr,
    required this.howEn,
    required this.seconds,
    this.skipIfPain = false,
  });
  final String id;
  final String titleTr, titleEn, howTr, howEn;

  /// Suggested time; the singer may move on earlier or later.
  final int seconds;

  /// Movement steps: the page says to skip it with pain or an injury. The
  /// answer is not asked for and not stored.
  final bool skipIfPain;
}

/// Where a block sits in the exercises tab, and its page's heading.
enum BlockArea { prepare, voice, diction, part, rhythm }

class GuidedBlock {
  const GuidedBlock({
    required this.id,
    required this.titleTr,
    required this.titleEn,
    required this.introTr,
    required this.introEn,
    required this.steps,
    this.selfCheck = false,
    this.area = BlockArea.prepare,
  });
  final String id;
  final BlockArea area;
  final String titleTr, titleEn;

  /// What the block needs and is for, shown before the first step.
  final String introTr, introEn;
  final List<GuidedStep> steps;

  /// Ends with the self-check list (class C, self-assessment only).
  final bool selfCheck;

  int get seconds => steps.fold(0, (sum, s) => sum + s.seconds);

  /// Whole minutes, rounded up, for row subtitles.
  int get minutes => (seconds / 60).ceil();
}

const bodyBlock = GuidedBlock(
  id: 'body',
  titleTr: 'Beden',
  titleEn: 'Body',
  introTr:
      'Söylemeden önce bedeni hazırla. Ayakta, rahat bir yerde yap; '
      'hiçbir hareket acıtmamalı.',
  introEn:
      'Get your body ready before you sing. Stand somewhere easy; no '
      'movement should hurt.',
  steps: [
    GuidedStep(
      id: 'posture',
      titleTr: 'Duruş',
      titleEn: 'Posture',
      howTr:
          'Ayaklar kalça genişliğinde, dizler kilitli değil. Baş omurganın '
          'üstünde dengede, omuzlar aşağıda ve geniş. Göğüs zorlamadan açık.',
      howEn:
          'Feet hip-width apart, knees unlocked. Head balanced on the '
          'spine, shoulders low and wide. Chest open without forcing.',
      seconds: 30,
    ),
    GuidedStep(
      id: 'loosen',
      titleTr: 'Omuz, boyun, omurga',
      titleEn: 'Shoulders, neck, spine',
      howTr:
          'Omuzlarını yavaşça kaldır ve bırak, beş kez. Başını yavaşça '
          'sağa ve sola eğ. Sonra omurganı yukarıdan aşağı yuvarla ve '
          'yavaşça geri aç.',
      howEn:
          'Lift your shoulders slowly and let them drop, five times. Tilt '
          'your head slowly left and right. Then roll your spine down from '
          'the top and slowly back up.',
      seconds: 45,
      skipIfPain: true,
    ),
    GuidedStep(
      id: 'face',
      titleTr: 'Çene, dil, dudak',
      titleEn: 'Jaw, tongue, lips',
      howTr:
          'Çeneni kendi ağırlığıyla aşağı bırak. Dilini dişlerinin önünde '
          'yavaşça dolaştır. Esner gibi yap ve damağın arkasının kalktığını '
          'hisset.',
      howEn:
          'Let your jaw drop by its own weight. Run your tongue slowly '
          'around the front of your teeth. Half-yawn and feel the back of '
          'the palate lift.',
      seconds: 45,
    ),
  ],
);

const strawBlock = GuidedBlock(
  id: 'straw',
  titleTr: 'Pipet',
  titleEn: 'Straw',
  introTr:
      'Bir pipet gerekiyor. Ucunu dudaklarınla sar; ses yalnız pipetten '
      'çıksın, yanakların şişmesin. Hafif bir sesle çalış.',
  introEn:
      'You need a drinking straw. Seal your lips around it so the sound '
      'only leaves through the straw, without puffing your cheeks. Keep it '
      'gentle.',
  steps: [
    GuidedStep(
      id: 'straw-hold',
      titleTr: 'Tek perde',
      titleEn: 'One pitch',
      howTr: 'Rahat bir notada "u" sesini pipetten uzat. Üç dört kez tekrarla.',
      howEn:
          'On an easy note, sustain "oo" through the straw. Repeat three or '
          'four times.',
      seconds: 30,
    ),
    GuidedStep(
      id: 'straw-glide',
      titleTr: 'Kayarak çık ve in',
      titleEn: 'Glide up and down',
      howTr:
          'Pesten tize, tizden pese yavaşça kay. Zorlandığın yerde dur ve '
          'geri in.',
      howEn:
          'Glide slowly from low to high and back. Where it gets hard, stop '
          'and come back down.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'straw-tune',
      titleTr: 'Bir ezgi',
      titleEn: 'A tune',
      howTr:
          'Partinden kısa bir yeri ya da bildiğin bir ezgiyi pipetten söyle.',
      howEn:
          'Sing a short bit of your part, or a tune you know, through the '
          'straw.',
      seconds: 45,
    ),
  ],
);

const sirenBlock = GuidedBlock(
  id: 'siren',
  titleTr: 'Siren',
  titleEn: 'Siren',
  introTr:
      'Notalar arasında basamak olmadan, kayarak söyle. Hafif bir sesle, '
      'yalnız rahat bölgende.',
  introEn:
      'Slide between pitches with no steps. Keep it light and inside your '
      'easy range.',
  steps: [
    GuidedStep(
      id: 'siren-up',
      titleTr: 'Yukarı',
      titleEn: 'Up',
      howTr:
          '"ng" sesiyle (dilin arkası damağa değer) pesten tize kayarak çık.',
      howEn:
          'On "ng" (back of the tongue on the palate), slide from low to '
          'high.',
      seconds: 30,
    ),
    GuidedStep(
      id: 'siren-down',
      titleTr: 'Aşağı',
      titleEn: 'Down',
      howTr: 'Aynı sesle tizden pese kayarak in.',
      howEn: 'On the same sound, slide from high to low.',
      seconds: 30,
    ),
    GuidedStep(
      id: 'siren-wave',
      titleTr: 'Dalga',
      titleEn: 'Waves',
      howTr: 'İki üç kez inip çık. Her turda biraz genişlet, ama zorlamadan.',
      howEn:
          'Go down and up two or three times, a little wider each time, '
          'without pushing.',
      seconds: 30,
    ),
  ],
);

const coolDownBlock = GuidedBlock(
  id: 'cooldown',
  titleTr: 'Soğuma',
  titleEn: 'Cool-down',
  introTr: 'Çalışmanın sonunda sesi konuşma sesine geri getir. Sesi küçük tut.',
  introEn:
      'At the end of practice, bring the voice back to speech. Keep it '
      'small.',
  selfCheck: true,
  steps: [
    GuidedStep(
      id: 'cool-siren',
      titleTr: 'İnen siren',
      titleEn: 'Falling siren',
      howTr: 'Hafif bir "u" ile tizden pese yavaşça kayarak in.',
      howEn: 'On a light "oo", slide slowly from high to low.',
      seconds: 45,
    ),
    GuidedStep(
      id: 'cool-hum',
      titleTr: 'Hafif mırıldanma',
      titleEn: 'Light humming',
      howTr:
          'Dudaklar kapalı, konuşma sesine yakın bir notada mırıldan. Sesi '
          'yavaş yavaş konuşmaya bırak.',
      howEn:
          'Lips closed, hum near your speaking pitch, then let it turn into '
          'speech.',
      seconds: 60,
    ),
    GuidedStep(
      id: 'cool-speak',
      titleTr: 'Konuşma sesi',
      titleEn: 'Speaking voice',
      howTr: 'Birkaç cümleyi normal konuşma sesinle söyle. Biraz su iç.',
      howEn:
          'Say a few sentences in your normal speaking voice. Drink some '
          'water.',
      seconds: 30,
    ),
  ],
);

/// One block per part (§3.3). The piano plays each step's pattern
/// (part_lessons.dart); the measured versions wait for device validation
/// (Faz 2b/3).
GuidedBlock partBlock(ChoirPart part) => switch (part) {
  ChoirPart.soprano => const GuidedBlock(
    id: 'part-soprano',
    area: BlockArea.part,
    titleTr: 'Tizde eşit ünlü',
    titleEn: 'Even vowels up high',
    introTr:
        'Ünlü değişse de ses rengi aynı kalsın. Hafif bir sesle, '
        'zorlamadan.',
    introEn:
        'Keep the colour the same when the vowel changes. Light, no '
        'pushing.',
    steps: [
      GuidedStep(
        id: 'sop-vowels',
        titleTr: 'Beş ünlü, tek nota',
        titleEn: 'Five vowels, one note',
        howTr:
            'Rahat bir notada "i, e, a, o, u" ünlülerini art arda uzat. '
            'Ağız şekli değişsin, ses rengi değişmesin.',
        howEn:
            'On an easy note, sustain "ee, eh, ah, oh, oo" in a row. The '
            'mouth shape changes, the colour does not.',
        seconds: 45,
      ),
      GuidedStep(
        id: 'sop-higher',
        titleTr: 'Biraz daha tizde',
        titleEn: 'A little higher',
        howTr: 'Aynısını biraz daha tiz bir notada dene. Zorlanırsan geri in.',
        howEn: 'Try the same a little higher. If it strains, come back down.',
        seconds: 45,
      ),
      GuidedStep(
        id: 'sop-fall',
        titleTr: 'İnen beşli',
        titleEn: 'Falling five',
        howTr: 'Tiz bir notadan 5-4-3-2-1 diye in, ünlüyü değiştirmeden ("a").',
        howEn:
            'From a high note, come down 5-4-3-2-1 without changing the '
            'vowel ("ah").',
        seconds: 45,
      ),
    ],
  ),
  ChoirPart.alto => const GuidedBlock(
    id: 'part-alto',
    area: BlockArea.part,
    titleTr: 'Üst bölgeyi koru',
    titleEn: 'Keep the top open',
    introTr:
        'Alto partisi çoğu zaman orta bölgede kalır; üst bölgeyi de hafifçe '
        'çalıştır.',
    introEn:
        'Alto parts mostly sit in the middle; keep the upper range moving '
        'too, lightly.',
    steps: [
      GuidedStep(
        id: 'alto-fall',
        titleTr: 'İnen beşli',
        titleEn: 'Falling five',
        howTr: 'Rahat bir tiz notadan "mi" hecesiyle 5-4-3-2-1 diye in.',
        howEn: 'From an easy high note, come down 5-4-3-2-1 on "mee".',
        seconds: 45,
      ),
      GuidedStep(
        id: 'alto-siren',
        titleTr: 'Siren',
        titleEn: 'Siren',
        howTr: 'Hafif bir sesle pesten tize kay; üst bölgeye zorlamadan uğra.',
        howEn: 'Slide from low to high, lightly; visit the top without force.',
        seconds: 30,
      ),
      GuidedStep(
        id: 'alto-top',
        titleTr: 'Partindeki en tiz yer',
        titleEn: 'The highest spot in your part',
        howTr:
            'Örneği "u" ile söyle. Sonra partindeki en tiz yeri bul, aynı '
            'hafiflikle dene.',
        howEn:
            'Sing the example on "oo". Then find the highest spot in your '
            'part and try it just as lightly.',
        seconds: 45,
      ),
    ],
  ),
  ChoirPart.tenor => const GuidedBlock(
    id: 'part-tenor',
    area: BlockArea.part,
    titleTr: 'Hafif başla, aşağı taşı',
    titleEn: 'Start light, carry it down',
    introTr:
        'Tiz yerleri hafif bir başlangıçtan aşağı taşı; gücü artırarak '
        'çıkma.',
    introEn:
        'Carry the high notes down from a light start; do not climb by '
        'adding force.',
    steps: [
      GuidedStep(
        id: 'ten-light',
        titleTr: 'Hafif tiz nota',
        titleEn: 'A light high note',
        howTr: 'Tiz bir notada falseto ile hafif bir "u" söyle.',
        howEn: 'Sing a light "oo" in falsetto on a high note.',
        seconds: 30,
      ),
      GuidedStep(
        id: 'ten-down',
        titleTr: 'Yavaşça aşağı',
        titleEn: 'Slowly down',
        howTr:
            'Aynı hafiflikle yavaşça aşağı kay. Ses kırılırsa yavaşla; gücü '
            'artırma.',
        howEn:
            'Slide slowly down with the same lightness. If the voice breaks, '
            'go slower; do not add force.',
        seconds: 45,
      ),
      GuidedStep(
        id: 'ten-part',
        titleTr: 'Partinde dene',
        titleEn: 'Try it in your part',
        howTr:
            'Örneği "u" ile hafifçe söyle. Sonra partindeki tiz bir yeri bu '
            'hafif başlangıçla dene.',
        howEn:
            'Sing the example lightly on "oo". Then try a high spot of your '
            'part from this light start.',
        seconds: 45,
      ),
    ],
  ),
  ChoirPart.bass => const GuidedBlock(
    id: 'part-bass',
    area: BlockArea.part,
    titleTr: 'Basmadan pes',
    titleEn: 'Low without pressing',
    introTr: 'Pes notalarda sesi bastırma; küçük ve açık tut.',
    introEn: 'Do not press on low notes; keep them small and open.',
    steps: [
      GuidedStep(
        id: 'bass-fall',
        titleTr: 'İnen beşli',
        titleEn: 'Falling five',
        howTr: 'Rahat bir notadan "o" ile 5-4-3-2-1 diye in, bastırmadan.',
        howEn: 'From an easy note, come down 5-4-3-2-1 on "oh", no pressing.',
        seconds: 45,
      ),
      GuidedStep(
        id: 'bass-count',
        titleTr: 'Sayarak söyle',
        titleEn: 'Sing the counts',
        howTr:
            'Örneği vuruşları sayarak söyle: "1, 2, 3, 4". Sonra partinden '
            'kısa bir yeri sözler yerine böyle söyle.',
        howEn:
            'Sing the example on the beat counts: "1, 2, 3, 4". Then sing a '
            'short bit of your part this way instead of the words.',
        seconds: 45,
      ),
      GuidedStep(
        id: 'bass-small',
        titleTr: 'Küçük ve açık',
        titleEn: 'Small and open',
        howTr: 'En pes notalarını daha küçük bir sesle, ağzın açık söyle.',
        howEn: 'Sing your lowest notes smaller, with the mouth open.',
        seconds: 45,
      ),
    ],
  ),
};

/// One item of a ready-made routine (§2.1): a guided block, or the breath
/// and warm-up screens that already exist, opened unchanged.
sealed class RoutineItem {
  const RoutineItem();
}

class RoutineBlock extends RoutineItem {
  const RoutineBlock(this.block);
  final GuidedBlock block;
}

class RoutineBreath extends RoutineItem {
  const RoutineBreath(this.seconds);
  final int seconds;
}

class RoutineWarmUp extends RoutineItem {
  const RoutineWarmUp();
}

/// A fixed order, not a schedule: today's plan stays on Today.
class ChoirRoutine {
  const ChoirRoutine({
    required this.id,
    required this.minutes,
    required this.items,
  });
  final String id;
  final int minutes;
  final List<RoutineItem> items;
}

const choirRoutines = [
  ChoirRoutine(
    id: 'routine-5',
    minutes: 5,
    items: [
      RoutineBlock(bodyBlock),
      RoutineBreath(60),
      RoutineBlock(strawBlock),
    ],
  ),
  ChoirRoutine(
    id: 'routine-10',
    minutes: 10,
    items: [
      RoutineBlock(bodyBlock),
      RoutineBreath(120),
      RoutineBlock(strawBlock),
      RoutineBlock(sirenBlock),
      RoutineWarmUp(),
    ],
  ),
];
