import '../models/exercise.dart';
import '../models/exercise_protocol.dart';
import '../lang.dart';

/// Educator sign-off state. Drafts may appear only with a visible label and
/// never as exam content (EDU-01).
enum ContentReviewStatus { draftAwaitingEducator, educatorApproved }

class RhythmPattern {
  RhythmPattern({
    required this.title,
    required this.description,
    required this.exercise,
    this.review = ContentReviewStatus.draftAwaitingEducator,
    this.showsBeats = true,
  }) {
    if (exercise.exercise.skill != Skill.rhythm) {
      throw ArgumentError('Rhythm pattern must bind a rhythm exercise');
    }
    if (review != ContentReviewStatus.educatorApproved &&
        exercise.exercise.mode == ExerciseMode.recallExam) {
      throw ArgumentError('Unreviewed content cannot be exam content');
    }
  }
  final String title;
  final String description;
  final ConfiguredExercise exercise;
  final ContentReviewStatus review;

  /// False on the upper ladder levels: no beat dots while listening or
  /// tapping (echo by ear), scored with the slightly wider blind windows.
  final bool showsBeats;
}

RhythmPattern _draft(
  String id,
  String title,
  String description,
  List<double> beats, {
  double bpm = 80,
  int difficulty = 1,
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
      contentVersion: 'draft-1',
    ),
    protocol: ExerciseProtocol(
      mode: ExerciseMode.learning,
      notes: const [],
      rhythmOnsetsBeats: beats,
      tempoBpm: bpm,
      maxReferencePlays: maxReferencePlays,
    ),
  ),
);

/// Developer drafts for the code path only; NOT educator-approved content.
/// Built once per wording language: titles are part of the pattern.
final _draftByLang = <String, List<RhythmPattern>>{};

List<RhythmPattern> get draftRhythmPatterns =>
    _draftByLang[Lang.code] ??= _buildDraftRhythm();

List<RhythmPattern> _buildDraftRhythm() => List.unmodifiable([
  _draft(
    'draft-rhythm-quarters',
    tr('Dört dörtlük', 'Four quarters'),
    tr('Eşit aralıklı dört vuruş.', 'Four evenly spaced beats.'),
    [0, 1, 2, 3],
  ),
  _draft(
    'draft-rhythm-eighths',
    tr('Sekizlik çifti', 'Eighth-note pair'),
    tr('Üçüncü vuruşta iki hızlı vuruş.', 'Two quick taps on the third beat.'),
    [0, 1, 2, 2.5, 3],
  ),
  _draft(
    'draft-rhythm-syncopation',
    tr('Kısa senkop', 'Short syncopation'),
    tr('Vuruş arasına düşen bir giriş.', 'An entry that falls between beats.'),
    [0, 1.5, 2, 3],
    difficulty: 2,
  ),
]);

/// Rhythm echo ladder (user decision 2026-11-15): one level per beat count,
/// 4 to 16 beats, easy to hard, then a single-listen master round. Beat dots show up to the middle level
/// ([rhythmLadderLastGuidedBeats] beats); above it the screen stays empty.
/// Developer drafts like the rest: NOT educator-approved content. The first
/// two levels are the existing drafts, so earlier history still applies.
const rhythmLadderLastGuidedBeats = 10;

final _ladderByLang = <String, List<RhythmPattern>>{};

List<RhythmPattern> get rhythmLadderPatterns =>
    _ladderByLang[Lang.code] ??= _buildLadder();

const _ladderBeats = <List<double>>[
  [0, 1, 2, 2.5, 3, 4],
  [0, 0.5, 1, 2, 2.5, 3, 4],
  [0, 1, 1.5, 2, 3, 4, 4.5, 5],
  [0, 0.5, 1, 2, 3, 3.5, 4, 5, 6],
  [0, 1, 1.5, 2, 2.5, 3, 4, 5, 5.5, 6],
  [0, 1, 1.5, 2.5, 3, 4, 4.5, 5, 6, 6.5, 7],
  [0, 0.5, 1, 2, 2.5, 3.5, 4, 5, 5.5, 6, 7, 8],
  [0, 1, 1.5, 2, 3, 3.5, 4.5, 5, 6, 6.5, 7, 7.5, 8],
  [0, 0.5, 1, 1.5, 2, 3, 3.5, 4, 5, 5.5, 6.5, 7, 8, 9],
  [0, 1, 1.5, 2.5, 3, 4, 4.5, 5, 5.5, 6, 7, 7.5, 8.5, 9, 10],
  [0, 0.5, 1, 2, 2.5, 3.5, 4, 5, 5.5, 6, 6.5, 7, 8, 8.5, 9.5, 10],
];

/// Master round after the 16-beat level: 10 to 16 beats again, denser
/// off-beat entries, no dots and a single listen.
const _masterBeats = <List<double>>[
  [0, 0.5, 1.5, 2, 3, 3.5, 4.5, 5, 6, 7],
  [0, 1, 1.5, 2.5, 3, 3.5, 4.5, 5, 5.5, 6.5, 7],
  [0, 0.5, 1.5, 2, 2.5, 3.5, 4, 5, 5.5, 6.5, 7, 8],
  [0, 1, 1.5, 2.5, 3, 3.5, 4, 5, 5.5, 6.5, 7, 7.5, 8],
  [0, 0.5, 1, 2, 2.5, 3.5, 4, 4.5, 5.5, 6, 7, 7.5, 8.5, 9],
  [0, 1, 1.5, 2.5, 3, 3.5, 4.5, 5, 5.5, 6, 7, 7.5, 8.5, 9, 10],
  [0, 0.5, 1.5, 2, 2.5, 3.5, 4, 4.5, 5.5, 6, 6.5, 7.5, 8, 8.5, 9.5, 10],
];

List<RhythmPattern> _buildLadder() {
  final drafts = draftRhythmPatterns;
  return List.unmodifiable([
    drafts[0],
    drafts[1],
    for (final beats in _ladderBeats)
      _draft(
        'ladder-rhythm-${beats.length}',
        tr('${beats.length} vuruş', '${beats.length} beats'),
        beats.length <= rhythmLadderLastGuidedBeats
            ? tr(
                'Dörtlük ve sekizlik karışık ${beats.length} vuruş.',
                '${beats.length} beats mixing quarters and eighths.',
              )
            : tr(
                'Noktasız: ${beats.length} vuruşu yalnız kulağınla tekrar et.',
                'No dots: echo ${beats.length} beats by ear alone.',
              ),
        beats,
        // After the two drafts (difficulty 1), so the easy→hard order is
        // the beat count.
        difficulty: beats.length,
        showsBeats: beats.length <= rhythmLadderLastGuidedBeats,
      ),
    for (final beats in _masterBeats)
      _draft(
        'ladder-rhythm-master-${beats.length}',
        tr('Usta · ${beats.length} vuruş', 'Master · ${beats.length} beats'),
        tr(
          'Tek dinleme, noktasız: senkoplu ${beats.length} vuruş.',
          'One listen, no dots: ${beats.length} syncopated beats.',
        ),
        beats,
        difficulty: 100 + beats.length,
        showsBeats: false,
        maxReferencePlays: 1,
      ),
  ]);
}

/// Deterministic easy→hard key, derived only from the pattern's own data:
/// the authored difficulty tag, then syncopated entries (an off-beat onset
/// whose beat has no onset), then off-beat subdivisions, then the shortest
/// gap between onsets in ms (shorter is harder), then the onset count.
/// A content-ordering heuristic, not a measured difficulty or a rubric.
class RhythmPatternDifficulty implements Comparable<RhythmPatternDifficulty> {
  RhythmPatternDifficulty.of(RhythmPattern p)
    : authored = p.exercise.exercise.difficulty,
      syncopations = _syncopations(p.exercise.protocol.rhythmOnsetsBeats),
      offBeats = p.exercise.protocol.rhythmOnsetsBeats
          .where((b) => b != b.floorToDouble())
          .length,
      shortestGapMs = _shortestGapMs(p.exercise.protocol),
      onsets = p.exercise.protocol.rhythmOnsetsBeats.length;

  final int authored, syncopations, offBeats, onsets;
  final double shortestGapMs;

  static int _syncopations(List<double> beats) {
    final onBeats = {
      for (final b in beats)
        if (b == b.floorToDouble()) b,
    };
    return beats
        .where(
          (b) => b != b.floorToDouble() && !onBeats.contains(b.floorToDouble()),
        )
        .length;
  }

  static double _shortestGapMs(ExerciseProtocol protocol) {
    final beats = protocol.rhythmOnsetsBeats;
    final bpm = protocol.tempoBpm;
    if (beats.length < 2) return double.infinity;
    var gap = double.infinity;
    for (var i = 1; i < beats.length; i++) {
      final d = beats[i] - beats[i - 1];
      if (d < gap) gap = d;
    }
    return gap * 60000 / bpm;
  }

  @override
  int compareTo(RhythmPatternDifficulty o) {
    for (final c in [
      authored.compareTo(o.authored),
      syncopations.compareTo(o.syncopations),
      offBeats.compareTo(o.offBeats),
      o.shortestGapMs.compareTo(shortestGapMs),
      onsets.compareTo(o.onsets),
    ]) {
      if (c != 0) return c;
    }
    return 0;
  }
}

/// [patterns] from easy to hard; ties keep their catalog order.
List<RhythmPattern> orderedEasyToHard(List<RhythmPattern> patterns) {
  final indexed = [
    for (final (i, p) in patterns.indexed)
      (i, p, RhythmPatternDifficulty.of(p)),
  ];
  indexed.sort((a, b) {
    final c = a.$3.compareTo(b.$3);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return List.unmodifiable([for (final e in indexed) e.$2]);
}
