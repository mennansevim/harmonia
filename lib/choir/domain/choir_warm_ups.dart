import '../../trainer/prepare/sung_pattern.dart';
import 'guided_blocks.dart';
import 'guided_practice_blocks.dart';

/// The choir's sung warm-up (KORO-REF-01 F1, plan §6). The pattern model,
/// the player and the first shapes are the personal warm-up's; only what it
/// does not have is added here. Single notes only, so the piano recordings
/// play all of it. Developer draft: every pattern and order waits for a
/// conductor or educator (EDU-01).

final SungPattern lipTrill = warmUpPatterns.firstWhere(
  (p) => p.id == 'lip-trill',
);
final SungPattern fiveNotes = warmUpPatterns.firstWhere(
  (p) => p.id == 'five-note',
);

const ngToAh = SungPattern(
  id: 'ng-ah',
  titleTr: 'Mırıltıdan ünlüye',
  titleEn: 'From hum to vowel',
  howTr:
      'Her notaya "ng" ile başla, aynı notada "a"ya aç. Ses kesilmesin, '
      'yalnız ağzın açılsın.',
  howEn:
      'Start each note on "ng" and open to "ah" on the same note. Keep the '
      'sound going; only the mouth opens.',
  syllable: 'ng · a',
  steps: [4, 4, 2, 2, 0, 0],
  noteSeconds: 0.7,
  syllables: ['ng', 'a', 'ng', 'a', 'ng', 'a'],
  easierTr: 'Zor gelirse "ng" yerine "mmm" de.',
  easierEn: 'If it is hard, use "mmm" instead of "ng".',
  focus: [
    ('"ng"den "a"ya geçerken ses kesilmesin', 'No break from "ng" to "ah"'),
    ('Çene kendiliğinden açılsın', 'Let the jaw drop by itself'),
    ('"a" küçük ve rahat', 'A small, easy "ah"'),
  ],
);

const vowelCircle = SungPattern(
  id: 'vowel-circle',
  titleTr: 'Mi-me-ma-mo-mu',
  titleEn: 'Mee-meh-mah-moh-moo',
  howTr:
      'Hepsi aynı notada, tek nefeste. Ünlü değişir; nota ve gürlük '
      'değişmez.',
  howEn:
      'All on one note, in one breath. The vowel changes; the note and the '
      'volume do not.',
  syllable: 'mi me ma mo mu',
  steps: [0, 0, 0, 0, 0],
  noteSeconds: 0.8,
  syllables: ['mi', 'me', 'ma', 'mo', 'mu'],
  easierTr: 'Zor gelirse yalnız "mi-ma-mu" söyle.',
  easierEn: 'If it is hard, sing only "mee-mah-moo".',
  focus: [
    ('Ünlü değişirken gürlük aynı', 'Same volume as the vowel changes'),
    ('"m"ler kısa, ünlüler uzun', 'Short "m", long vowel'),
    ('Yanındakinin ünlüsüne uy', 'Match your neighbour\'s vowel'),
  ],
);

const fiveNotesShort = SungPattern(
  id: 'five-note-short',
  titleTr: 'Beş nota, kesik',
  titleEn: 'Five notes, short',
  howTr:
      'Her notada kısa ve hafif bir "ha". Karnın gevşek kalsın, notaların '
      'arası sessiz.',
  howEn:
      'A short, light "ha" on every note. Keep your belly loose, with '
      'silence between the notes.',
  syllable: 'ha',
  steps: [0, 2, 4, 5, 7, 5, 4, 2, 0],
  noteSeconds: 0.45,
  soundSeconds: 0.22,
  easierTr: 'Zor gelirse 1-2-3-2-1 ile yetin.',
  easierEn: 'If it is hard, stay with 1-2-3-2-1.',
  focus: [
    ('Kısa ama sert değil', 'Short, not hard'),
    ('Omuzlar kıpırdamasın', 'Shoulders still'),
  ],
);

/// The numbers a singer may leave out of [silentNumber], as semitones.
const silentChoices = {2: 2, 3: 4, 4: 5, 5: 7};

const silentNumber = SungPattern(
  id: 'silent-number',
  titleTr: 'Sessiz sayı',
  titleEn: 'Silent number',
  howTr:
      'Notaları sayıyla söyle. Seçilen sayı çalmaz ve söylenmez; onu '
      'içinden duy, sıradaki notaya tam yerinde gir.',
  howEn:
      'Sing the notes as numbers. The chosen number is not played and not '
      'sung; hear it inside and come in on time on the next one.',
  syllable: '1 2 3 4 5',
  steps: [0, 2, 4, 5, 7, 5, 4, 2, 0],
  noteSeconds: 0.5,
  syllables: ['1', '2', '3', '4', '5', '4', '3', '2', '1'],
  silentStep: 4,
  easierTr: 'Zor gelirse sessiz sayıyı fısılda.',
  easierEn: 'If it is hard, whisper the silent number.',
  focus: [
    ('Sessiz sayıda vuruş kaymasın', 'Keep the beat through the silence'),
    ('Sonraki nota tam yerinde', 'Land exactly on the next note'),
  ],
);

/// One step of a warm-up, run in order on one screen.
sealed class WarmUpStep {
  const WarmUpStep();
}

/// Read off the screen (body, bridge to the piece): no sound.
class TalkStep extends WarmUpStep {
  const TalkStep(this.block);
  final GuidedBlock block;
}

/// The breath guide, in its own unchanged screen.
class BreathStep extends WarmUpStep {
  const BreathStep(this.seconds);
  final int seconds;
}

class SungStep extends WarmUpStep {
  const SungStep(this.pattern);
  final SungPattern pattern;
}

class ChoirWarmUp {
  const ChoirWarmUp(this.id, this.minutes, this.steps);
  final String id;

  /// What the row says; the steps never take longer (tested).
  final int minutes;
  final List<WarmUpStep> steps;
}

/// A singer's orders, at home.
final singerWarmUps = [
  ChoirWarmUp('warmup-5', 5, [
    const TalkStep(bodyBlock),
    const BreathStep(60),
    SungStep(lipTrill),
    SungStep(fiveNotes),
  ]),
  ChoirWarmUp('warmup-10', 10, [
    const TalkStep(bodyBlock),
    const BreathStep(120),
    SungStep(lipTrill),
    const SungStep(ngToAh),
    const SungStep(vowelCircle),
    SungStep(fiveNotes),
    const SungStep(fiveNotesShort),
    const SungStep(silentNumber),
  ]),
];

/// The conductor's order in rehearsal. Breathing is led by the conductor;
/// the short five notes are a choice on the five-note step.
final rehearsalWarmUp = ChoirWarmUp('rehearsal', 12, [
  const TalkStep(bodyBlock),
  SungStep(lipTrill),
  const SungStep(ngToAh),
  const SungStep(vowelCircle),
  SungStep(fiveNotes),
  const SungStep(silentNumber),
  const TalkStep(textRhythmBlock),
]);

/// Pause for a breath after the choir has sung a key back.
const breathBetweenKeys = 1.2;

/// Between the piano's last note and the singer's first on the singer's own
/// screens: time to see that the jellies are hollow now, and to breathe in.
const turnSeconds = 0.6;

/// How long "next: ..." stands between two steps.
const stepChangeSeconds = 2.5;

/// One key: the piano, the singers, a breath.
double keyRoundSeconds(SungPattern p) =>
    2 * sungKeySeconds(p) + breathBetweenKeys;

/// Where the rehearsal patterns start: C4 to G4 for women, an octave lower
/// for men. Up to five notes above, this fits every part's range in the
/// app. The keys never walk past the top by themselves; the conductor may.
const rehearsalRoots = (60, 67);
