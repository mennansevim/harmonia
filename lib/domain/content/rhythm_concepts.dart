import '../models/exercise.dart';
import '../models/exercise_protocol.dart';
import '../lang.dart';
import 'rhythm_patterns.dart';

/// The programme's rhythm concept ladder (2026-12-09 revision, replacing
/// the 2026-11-15 length ladder inside the levels only; free practice keeps
/// the length ladder). One concept per level: rests, long values, the
/// off-beat entry, the dotted quarter, 3/4, sixteenths, 6/8, syncopation,
/// the aksak groupings and triplets. Each is a tap pattern: the echo scores
/// onsets only, so a rest is a missing tap and a long value a long gap.
/// The scored reference is not accented. An optional teaching prefix is
/// separate from the rhythm and never scored. Drafts, NOT educator-approved.
RhythmPattern _concept(
  String id,
  String title,
  String description,
  List<double> beats, {
  required int difficulty,
  double bpm = 80,
  int meter = 4,
  int unit = 4,
  bool showsBeats = true,
  int maxReferencePlays = 3,
}) => RhythmPattern(
  title: title,
  description: description,
  showsBeats: showsBeats,
  exercise: ConfiguredExercise(
    exercise: Exercise(
      id: id,
      skill: Skill.rhythm,
      title: title,
      difficulty: difficulty,
      contentVersion: 'draft-concept-1',
    ),
    protocol: ExerciseProtocol(
      mode: ExerciseMode.learning,
      notes: const [],
      rhythmOnsetsBeats: beats,
      tempoBpm: bpm,
      meterNumerator: meter,
      meterDenominator: unit,
      maxReferencePlays: maxReferencePlays,
    ),
  ),
);

/// Eighth notes per minute for the 6/8 and aksak patterns: their onsets
/// are counted in eighths, one tap at the start of each group.
const conceptEighthBpm = 220.0;

/// Opening bar only. The 7/8 preview starts 2+2+3; its later variation
/// remains part of the reference rhythm, not the count-in.
const aksakPreviewGroups = <String, List<int>>{
  'concept-aksak-5-8': [2, 3],
  'concept-aksak-7-8': [2, 2, 3],
  'concept-aksak-9-8': [2, 2, 2, 3],
};

const changingMeterConceptId = 'concept-changing-two-three';
const changingMeterBars = [2, 3, 2, 3];
const masterConcept12 = 'concept-master-mixed-12';
const masterConcept14 = 'concept-master-mixed-14';
const masterConcept16 = 'concept-master-mixed-16';
const masterConceptIds = {masterConcept12, masterConcept14, masterConcept16};

/// Quarter-note indices where a new bar starts; the final boundary is silent.
Set<int> get changingMeterAccents {
  final starts = <int>{};
  var onset = 0;
  for (final bar in changingMeterBars) {
    starts.add(onset);
    onset += bar;
  }
  return starts;
}

final _conceptsByLang = <String, List<RhythmPattern>>{};

/// Built once per wording language: descriptions are part of the pattern.
List<RhythmPattern> get rhythmConceptPatterns =>
    _conceptsByLang[Lang.code] ??= _buildConcepts();

List<RhythmPattern> _buildConcepts() => List.unmodifiable([
  // Seviye 2: the quarter rest.
  _concept(
    'concept-rest-a',
    tr('Dörtlük sus', 'Quarter rest'),
    tr(
      'Üçüncü ve yedinci vuruşta ses yok: o vuruşta dokunma.',
      'Beats three and seven are silent: do not tap there.',
    ),
    [0, 1, 3, 4, 5, 7, 8],
    difficulty: 2,
  ),
  _concept(
    'concept-rest-b',
    tr('Susla başlayan ölçü', 'A bar that starts with a rest'),
    tr(
      'İkinci ve sekizinci vuruş sus; aradaki vuruşları say.',
      'Beats two and eight are rests; count the beats between.',
    ),
    [0, 2, 3, 4, 5, 6, 8, 9],
    difficulty: 2,
  ),
  _concept(
    'concept-rest-c',
    tr('Sus ve sekizlik', 'Rests and eighths'),
    tr(
      'Susların yanında iki sekizlik çifti.',
      'Two eighth-note pairs beside the rests.',
    ),
    [0, 1, 1.5, 3, 4, 5, 5.5, 7, 8],
    difficulty: 3,
  ),
  // Seviye 3: halves and the whole note.
  _concept(
    'concept-long',
    tr('İkilik ve birlik', 'Half and whole notes'),
    tr(
      'Uzun sesler: iki ve dört vuruş bekle, sonra dokun.',
      'Long notes: wait two and four beats, then tap.',
    ),
    [0, 2, 3, 4, 8, 9, 10, 12],
    difficulty: 3,
  ),
  // Seviye 4: the entry between beats, a longer line than the draft.
  _concept(
    'concept-offbeat',
    tr('Vuruş arası giriş', 'Entry between beats'),
    tr(
      'Bir giriş vuruşa değil, iki vuruşun arasına düşer.',
      'One entry lands between two beats, not on one.',
    ),
    [0, 1, 1.5, 2, 3, 4, 5.5, 6, 7, 8],
    difficulty: 4,
  ),
  // Seviye 5: the dotted quarter.
  _concept(
    'concept-dotted',
    tr('Noktalı dörtlük', 'Dotted quarter'),
    tr(
      'Uzun–kısa: bir buçuk vuruş, sonra yarım vuruş.',
      'Long–short: one and a half beats, then half a beat.',
    ),
    [0, 1.5, 2, 3, 4, 5.5, 6, 7, 8],
    difficulty: 5,
  ),
  // Seviye 6: 3/4, carried by half–quarter figures.
  _concept(
    'concept-three-four',
    tr('3/4 · uzun–kısa', '3/4 · long–short'),
    tr(
      'Üçlü ölçü: ikilik ve dörtlük, üçer vuruşluk gruplar.',
      'Triple metre: half and quarter, groups of three beats.',
    ),
    [0, 2, 3, 5, 6, 7, 8, 9, 11, 12],
    difficulty: 6,
    meter: 3,
  ),
  // Seviye 7: sixteenth groups, a little slower.
  _concept(
    'concept-sixteenths',
    tr('On altılıklar', 'Sixteenth notes'),
    tr(
      'Bir vuruşta dört hızlı dokunuş, sonra sekizlik ve iki on altılık.',
      'Four quick taps in one beat, then an eighth and two sixteenths.',
    ),
    [0, 1, 1.25, 1.5, 1.75, 2, 3, 4, 4.5, 4.75, 5, 6],
    difficulty: 7,
    bpm: 70,
  ),
  // Seviye 8: 6/8, two big beats of three eighths.
  _concept(
    'concept-six-eight',
    tr('6/8 · iki büyük vuruş', '6/8 · two big beats'),
    tr(
      'Bileşik ölçü: her büyük vuruş üç sekizlik; uzun–kısa ve noktalı.',
      'Compound metre: three eighths per big beat; long–short and dotted.',
    ),
    [0, 2, 3, 5, 6, 9, 12, 14, 15, 17, 18],
    difficulty: 8,
    bpm: conceptEighthBpm * 0.8,
    meter: 6,
    unit: 8,
  ),
  // Seviye 9: syncopation (eighth–quarter–eighth), by ear from here.
  _concept(
    'concept-syncopation',
    tr('Senkop', 'Syncopation'),
    tr(
      'Kısa–uzun–kısa: vurgu vuruşun arasına kayar. Yalnız kulağınla.',
      'Short–long–short: the weight moves between beats. By ear only.',
    ),
    [0, 0.5, 1.5, 2, 3, 4, 4.5, 5.5, 6, 7, 8],
    difficulty: 9,
    showsBeats: false,
  ),
  // Seviye 10–12: aksak groupings, named by grouping, not by usul.
  _concept(
    'concept-aksak-5-8',
    '5/8 · 2+3',
    tr(
      'Kısa–uzun grup: her grubun başında bir dokunuş. Yalnız kulağınla.',
      'Short–long groups: one tap at the start of each. By ear only.',
    ),
    [0, 2, 5, 7, 10, 12, 15, 17, 20],
    difficulty: 10,
    bpm: conceptEighthBpm,
    meter: 5,
    unit: 8,
    showsBeats: false,
  ),
  _concept(
    'concept-aksak-7-8',
    '7/8 · 2+2+3 · 3+2+2',
    tr(
      'İki ölçü kısa–kısa–uzun, sonra bir ölçü uzun–kısa–kısa. Yalnız kulağınla.',
      'Two bars short–short–long, then one bar long–short–short. By ear only.',
    ),
    [0, 2, 4, 7, 9, 11, 14, 17, 19, 21],
    difficulty: 11,
    bpm: conceptEighthBpm,
    meter: 7,
    unit: 8,
    showsBeats: false,
  ),
  _concept(
    'concept-aksak-9-8',
    '9/8 · 2+2+2+3',
    tr(
      'Üç kısa grup ve bir uzun grup, iki kez. Yalnız kulağınla.',
      'Three short groups and one long group, twice. By ear only.',
    ),
    [0, 2, 4, 6, 9, 11, 13, 15, 18],
    difficulty: 12,
    bpm: conceptEighthBpm,
    meter: 9,
    unit: 8,
    showsBeats: false,
  ),
  // Seviye 13: triplets.
  _concept(
    'concept-triplets',
    tr('Üçleme', 'Triplets'),
    tr(
      'Bir vuruşa üç eşit dokunuş, dörtlüklerin arasında. Yalnız kulağınla.',
      'Three even taps in one beat, between quarters. By ear only.',
    ),
    [0, 1, 4 / 3, 5 / 3, 2, 3, 4, 13 / 3, 14 / 3, 5, 6],
    difficulty: 13,
    bpm: 72,
    showsBeats: false,
  ),
  _concept(
    changingMeterConceptId,
    tr('Değişen ölçü · 2/4 → 3/4', 'Changing metre · 2/4 → 3/4'),
    tr(
      'Tiz ses yeni ölçüyü başlatır: iki, üç, iki, üç. Her sese '
          'dokun; vurgunun gücü puanlanmaz.',
      'Each higher sound starts a new bar: two, three, two, three. '
          'Tap every sound; accent strength is not scored.',
    ),
    List.generate(
      changingMeterBars.reduce((a, b) => a + b),
      (i) => i.toDouble(),
    ),
    difficulty: 14,
    // The protocol's denominator sets the quarter-note timing unit;
    // the per-bar sequence above, not this leading numerator, defines metre.
    meter: 2,
    showsBeats: false,
  ),
  _master(
    masterConcept12,
    15,
    tr('Sus, noktalı ve senkop.', 'Rests, dotted rhythm and syncopation.'),
    [0, 0.5, 2, 3, 3.5, 4, 5.5, 6, 6.5, 7.5, 8.25, 9],
  ),
  _master(
    masterConcept14,
    16,
    tr(
      'Uzun değer, on altılık ve vuruş arası giriş.',
      'Long values, sixteenths and off-beat entries.',
    ),
    [0, 2, 2.5, 2.75, 3, 3.5, 4, 4.25, 4.5, 5, 5.5, 6.5, 7, 8],
  ),
  _master(
    masterConcept16,
    17,
    tr(
      'Üçleme, sus, noktalı ve senkop.',
      'Triplets, rests, dotted rhythm and syncopation.',
    ),
    [0, 1, 4 / 3, 5 / 3, 2, 3.5, 4, 4.5, 5, 6, 19 / 3, 20 / 3, 7, 7.5, 9, 10],
  ),
]);

RhythmPattern _master(
  String id,
  int level,
  String description,
  List<double> onsets,
) => _concept(
  id,
  tr(
    'Usta ritim · ${onsets.length} vuruş',
    'Master rhythm · ${onsets.length} beats',
  ),
  description,
  onsets,
  difficulty: level,
  showsBeats: false,
  maxReferencePlays: 1,
);
