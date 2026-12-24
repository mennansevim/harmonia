import 'dart:math' as math;

import '../../domain/audio/rhythm_imitation.dart';
import '../../domain/content/rhythm_patterns.dart';
import '../../domain/lang.dart';
import '../../domain/models/measurement_provenance.dart';
import 'aksak_patterns.dart';

// The rhythms to clap, their easy-to-hard ladder and the tempo rules a
// clapped answer is compared with. No widgets, sound or microphone.

enum RhythmFamily { western, turkish }

/// A clap comparison can be rendered for diagnostic sources, but only the
/// learner's own capture may unlock levels, streaks or exam completion.
bool isClapProgressEligible(MeasurementSource source) =>
    source.isLearnerMeasurement;

/// One rhythm to clap: onsets in beats at [bpm] beats per minute.
class ClapRhythm {
  const ClapRhythm(
    this.id,
    this.title,
    this.family,
    this.beats,
    this.bpm, {
    this.barBeats,
    this.closing = false,
  });
  final String id;
  final String title;
  final RhythmFamily family;
  final List<double> beats;
  final double bpm;

  /// One bar in beats when the rhythm repeats bar by bar, else null (it is
  /// then never lengthened). [closing]: a last downbeat after the final bar
  /// (the aksak drafts end on the next bar's "one").
  final double? barBeats;
  final bool closing;

  List<int> get onsetsMs => [for (final b in beats) (b * 60000 / bpm).round()];

  /// The tempo in quarter notes: the aksak drafts ([closing]) count eighths.
  double get quarterBpm => closing ? bpm / 2 : bpm;

  /// How long the last clap lasts when the rhythm is drawn: to the end of
  /// its bar, or like the first beat for a closing downbeat. Display only.
  double get lastBeatMs {
    final bar = barBeats;
    final beat = 60000 / bpm;
    if (closing && beats.length > 1) return (beats[1] - beats[0]) * beat;
    if (bar == null || bar <= 0) return beat;
    return (bar - beats.last % bar) * beat;
  }

  factory ClapRhythm.of(
    RhythmPattern p,
    RhythmFamily family, {
    double? barBeats,
    bool closing = false,
  }) => ClapRhythm(
    p.exercise.exercise.id,
    p.title,
    family,
    p.exercise.protocol.rhythmOnsetsBeats,
    p.exercise.protocol.tempoBpm,
    barBeats: barBeats,
    closing: closing,
  );

  List<double> _bars(List<double> one, double bar, int n) => [
    for (var k = 0; k < n; k++)
      for (final b in one) b + k * bar,
    if (closing) n * bar,
  ];

  /// The same rhythm with whole bars added until it has at least
  /// [minClaps] claps. Unchanged when it is long enough, has no bar, or its
  /// claps do not repeat bar by bar (nothing is guessed).
  ClapRhythm extendedTo(int minClaps) {
    final bar = barBeats;
    if (bar == null || bar <= 0 || beats.length >= minClaps) return this;
    final one = [
      for (final b in beats)
        if (b < bar) b,
    ];
    if (one.isEmpty) return this;
    var n = ((closing ? beats.last : beats.last + 1e-9) / bar).ceil();
    if (!_sameBeats(_bars(one, bar, n), beats)) return this;
    var out = beats;
    while (out.length < minClaps && n < 32) {
      out = _bars(one, bar, ++n);
    }
    return ClapRhythm(
      id,
      title,
      family,
      List.unmodifiable(out),
      bpm,
      barBeats: bar,
      closing: closing,
    );
  }

  static bool _sameBeats(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > 1e-9) return false;
    }
    return true;
  }
}

/// Developer drafts, like the patterns they extend; not educator-approved.
/// Western: the rhythm-echo drafts plus tresillo, son clave and a waltz.
/// Turkish: the aksak drafts plus sofyan (düm – te ke).
List<ClapRhythm> get clapRhythms => [
  for (final p in draftRhythmPatterns)
    ClapRhythm.of(p, RhythmFamily.western, barBeats: 4),
  ClapRhythm(
    'draft-clap-tresillo',
    tr('Tresillo (3+3+2)', 'Tresillo (3+3+2)'),
    RhythmFamily.western,
    const [0, 1.5, 3, 4, 5.5, 7],
    90,
    barBeats: 4,
  ),
  ClapRhythm(
    'draft-clap-son-clave',
    tr('Son clave (3-2)', 'Son clave (3-2)'),
    RhythmFamily.western,
    const [0, 1.5, 3, 5, 6],
    100,
    barBeats: 8,
  ),
  ClapRhythm(
    'draft-clap-waltz',
    tr('Vals (3/4)', 'Waltz (3/4)'),
    RhythmFamily.western,
    const [0, 1, 2, 3, 4, 5],
    120,
    barBeats: 3,
  ),
  // Two bars plus the closing downbeat: one bar is half the last onset.
  for (final p in draftAksakPatterns)
    ClapRhythm.of(
      p,
      RhythmFamily.turkish,
      barBeats: p.exercise.protocol.rhythmOnsetsBeats.last / 2,
      closing: true,
    ),
  ClapRhythm(
    'draft-clap-sofyan',
    tr('Sofyan (4/4: düm – te ke)', 'Sofyan (4/4: düm – te ke)'),
    RhythmFamily.turkish,
    const [0, 2, 3, 4, 6, 7],
    90,
    barBeats: 4,
  ),
];

/// A random rhythm, never the same one twice in a row.
ClapRhythm pickClapRhythm(math.Random random, {String? after}) {
  final pool = clapRhythms.where((r) => r.id != after).toList();
  return pool[random.nextInt(pool.length)];
}

/// Easy to hard by what makes a clap rhythm hard to echo: syncopations
/// (off-beat claps with no clap on their beat), then off-beat claps, then the
/// rhythm's length in time (error builds up over a long rhythm even after
/// tempo normalisation), then the shortest gap (faster is harder), then the
/// number of claps. Ties keep the catalog order.
List<ClapRhythm> get clapRhythmsEasyToHard {
  (int, int, int, double, int) key(ClapRhythm r) {
    final onBeat = {
      for (final b in r.beats)
        if (b == b.floorToDouble()) b,
    };
    final off = r.beats.where((b) => b != b.floorToDouble());
    var gap = double.infinity;
    for (var i = 1; i < r.beats.length; i++) {
      gap = math.min(gap, (r.beats[i] - r.beats[i - 1]) * 60000 / r.bpm);
    }
    return (
      off.where((b) => !onBeat.contains(b.floorToDouble())).length,
      off.length,
      r.onsetsMs.last,
      -gap,
      r.beats.length,
    );
  }

  final all = clapRhythms.indexed.toList();
  all.sort((a, b) {
    final ka = key(a.$2), kb = key(b.$2);
    for (final c in [
      ka.$1.compareTo(kb.$1),
      ka.$2.compareTo(kb.$2),
      ka.$3.compareTo(kb.$3),
      ka.$4.compareTo(kb.$4),
      ka.$5.compareTo(kb.$5),
      a.$1.compareTo(b.$1),
    ]) {
      if (c != 0) return c;
    }
    return 0;
  });
  return [for (final e in all) e.$2];
}

/// Fewest claps on ladder level [level] (0-based): the rhythm grows by whole
/// bars until it has this many, and never has fewer than the level before.
int clapLadderMinClaps(int level) => 4 + level ~/ 2;

/// The clap ladder: [clapRhythmsEasyToHard], each rhythm lengthened by whole
/// bars so the clap count grows with the level.
List<ClapRhythm> get clapLadder {
  final out = <ClapRhythm>[];
  var previous = 0;
  for (final (i, r) in clapRhythmsEasyToHard.indexed) {
    final x = r.extendedTo(math.max(clapLadderMinClaps(i), previous));
    out.add(x);
    previous = x.beats.length;
  }
  return out;
}

/// From this ladder level (0-based) on the rhythm is shown without dots:
/// no beat dots while it plays, no reference/you track; ears only.
int clapDotsHiddenFrom(int ladderLength) => ladderLength ~/ 2;

/// Free-tempo claps (no metronome in the learner's turn) drift, so the first
/// clap is the anchor and, when the learner clapped exactly as many times as
/// the rhythm has, the span first→last clap is scaled to the reference span.
/// The ±tolerance and the zero missing / zero extra rule stay as they were.
/// With a different number of claps nothing is scaled (missing or extra
/// claps already fail). Returns onsets on the reference timeline.
List<int> normalizeClapTempo(List<int> reference, List<int> claps) {
  if (claps.isEmpty || reference.isEmpty) return const [];
  final first = claps.first;
  final span = claps.last - first;
  final refSpan = reference.last - reference.first;
  final scale = claps.length == reference.length && span > 0 && refSpan > 0
      ? refSpan / span
      : 1.0;
  return [
    for (final c in claps) ((c - first) * scale).round() + reference.first,
  ];
}

/// Learner span ÷ reference span, or null when it is not meaningful (claps
/// not equal in number to the rhythm, a single clap, or a zero span).
double? clapSpanRatio(List<int> reference, List<int> claps) {
  if (claps.length != reference.length || claps.length < 2) return null;
  final span = claps.last - claps.first;
  final refSpan = reference.last - reference.first;
  if (span <= 0 || refSpan <= 0) return null;
  return span / refSpan;
}

/// A tempo note is shown only when the pace was off by more than this
/// (same hypothesis threshold as the touch rhythm echo).
const clapTempoNoteThreshold = RhythmImitationOutcome.tempoHintThreshold;

/// "Tempo ≈ %N faster/slower", or null when the pace was close enough.
String? clapTempoNote(double? ratio) {
  if (ratio == null || (ratio - 1).abs() <= clapTempoNoteThreshold) return null;
  final pct = ((ratio - 1).abs() * 100).round();
  return ratio < 1
      ? tr('Tempo ≈ %$pct hızlıydı', 'Tempo was ≈ $pct% faster')
      : tr('Tempo ≈ %$pct yavaştı', 'Tempo was ≈ $pct% slower');
}
