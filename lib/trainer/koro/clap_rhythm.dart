import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../application/koro_round_history.dart';
import '../../domain/audio/audio_capture.dart';
import '../domain/skill_axes.dart';
import '../../domain/audio/clap_onset_detector.dart';
import '../../domain/audio/event_rhythm_analyzer.dart';
import '../../domain/audio/rhythm_analyzer.dart';
import '../../domain/audio/rhythm_imitation.dart';
import '../../domain/content/rhythm_patterns.dart';
import '../../domain/lang.dart';
import '../../domain/models/koro_round_result.dart';
import '../../domain/models/measurement_provenance.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../../infrastructure/audio/pcm16_wav.dart';
import '../../infrastructure/audio/plugin_audio_lab_backend.dart';
import '../../app/theme/resonia_theme.dart';
import '../app/scope.dart';
import '../ui/applause_burst.dart';
import '../ui/clap_bird.dart';
import '../ui/exercise_header.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';
import '../ui/rhythm_track.dart';
import '../ui/round_streak.dart';
import 'aksak_patterns.dart';
import 'clap_stage.dart';
import 'your_turn.dart';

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

/// One synthesised hand clap (no recorded samples), modelled on how a real
/// clap sounds: three or four very short noise bursts a few milliseconds
/// apart as the palms meet, then a short body, band-passed around 1.2 kHz
/// where the cupped palms resonate, with a little air on top and two faint
/// room reflections. Ends silent within 200 ms.
List<double> renderClap({int sampleRateHz = 48000}) {
  final rate = sampleRateHz;
  final n = (0.2 * rate).round();
  final noise = math.Random(11);
  // RBJ band-pass at 1.2 kHz, Q 0.9.
  final w0 = 2 * math.pi * 1200 / rate, alpha = math.sin(w0) / (2 * 0.9);
  final a0 = 1 + alpha, a1 = -2 * math.cos(w0), a2 = 1 - alpha;
  var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0, hp = 0.0;
  const bursts = [
    (0.0, 0.85, 0.0022),
    (8.0, 0.7, 0.0025),
    (16.0, 1.0, 0.0028),
    (24.0, 0.55, 0.045),
  ];
  final dry = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    final t = i / rate;
    var env = 0.0;
    for (final (ms, gain, decay) in bursts) {
      final d = t - ms / 1000;
      if (d >= 0) env += gain * math.exp(-d / decay);
    }
    final white = noise.nextDouble() * 2 - 1;
    final band = (alpha * white - alpha * x2 - a1 * y1 - a2 * y2) / a0;
    x2 = x1;
    x1 = white;
    y2 = y1;
    y1 = band;
    final air = white - hp;
    hp = white;
    dry[i] = env * (band * 2.2 + air * 0.25);
  }
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    out[i] = dry[i];
    for (final (ms, gain) in const [(19, 0.18), (37, 0.1)]) {
      final j = i - ms * rate ~/ 1000;
      if (j >= 0) out[i] += dry[j] * gain;
    }
  }
  final fade = (0.04 * rate).round();
  for (var i = 0; i < fade; i++) {
    out[n - 1 - i] *= i / fade;
  }
  final peak = out.fold(0.0, (m, v) => math.max(m, v.abs()));
  return [for (final v in out) v / peak * 0.9];
}

/// The recorded clap, mono PCM16 WAV (converted from the user-supplied
/// `assets/audio/post-punk-clap.wav`). If it cannot be read
/// [loadClapSample] returns null and the synthesised [renderClap] plays.
const clapSampleAsset = 'assets/audio/clap/clap.wav';

/// The recorded clap at [sampleRateHz], peak-normalised to 0.9 and trimmed
/// to 400 ms, or null when it is missing or unreadable.
Future<List<double>?> loadClapSample({
  AssetBundle? bundle,
  int sampleRateHz = 48000,
}) async {
  try {
    final data = await (bundle ?? rootBundle).load(clapSampleAsset);
    final wav = Pcm16Wav.decode(data.buffer.asUint8List());
    return prepareClapSample(wav, sampleRateHz: sampleRateHz);
  } catch (_) {
    return null;
  }
}

/// Peak of a prepared clap: headroom so a choked overlap (see
/// [renderClapTrack]) never reaches full scale.
const clapSamplePeak = 0.8;

/// Resamples (linear) [wav] to [sampleRateHz], removes DC, drops leading
/// silence so the transient lands on the onset (with a 0.5 ms fade-in, so
/// the cut is not a click), trims to 400 ms with a 30 ms fade-out and
/// normalises the peak to [clapSamplePeak].
List<double>? prepareClapSample(Pcm16Wav wav, {int sampleRateHz = 48000}) {
  final src = wav.samples;
  if (src.isEmpty) return null;
  final ratio = wav.sampleRateHz / sampleRateHz;
  final n = (src.length / ratio).floor();
  final out = List<double>.generate(n, (i) {
    final x = i * ratio;
    final j = x.floor();
    final f = x - j;
    final a = src[j.clamp(0, src.length - 1)];
    final b = src[(j + 1).clamp(0, src.length - 1)];
    return a + (b - a) * f;
  });
  if (out.isEmpty) return null;
  final dc = out.fold(0.0, (m, v) => m + v) / out.length;
  for (var i = 0; i < out.length; i++) {
    out[i] -= dc;
  }
  final peak = out.fold(0.0, (m, v) => math.max(m, v.abs()));
  if (peak < 1e-4) return null;
  final start = math.max(
    0,
    out.indexWhere((v) => v.abs() >= peak * 0.05) - sampleRateHz ~/ 2000,
  );
  final keep = math.min(out.length - start, (0.4 * sampleRateHz).round());
  final clip = out.sublist(start, start + keep);
  final fadeIn = math.min(clip.length, sampleRateHz ~/ 2000);
  for (var i = 0; i < fadeIn; i++) {
    clip[i] *= i / fadeIn;
  }
  final fade = math.min(clip.length, (0.03 * sampleRateHz).round());
  for (var i = 0; i < fade; i++) {
    clip[clip.length - 1 - i] *= i / fade;
  }
  return [for (final v in clip) v / peak * clapSamplePeak];
}

/// How long a clap's tail takes to die when the next clap arrives.
const clapChokeMs = 6;

/// Claps on [onsetsMs], mixed from [clap] (a recorded sample) or, without
/// one, from [renderClap].
///
/// Back-to-back claps never pile up: like a drum machine's choke group,
/// each new clap fades the previous one's tail out over [clapChokeMs], so
/// at most two voices overlap and only for those few milliseconds. The
/// track runs until the last clap has fully rung out (at least [tailMs]),
/// and if the mix still peaks above 0.95 the whole track is scaled down
/// instead of clipped, so nothing ever crackles.
Pcm16Wav renderClapTrack(
  List<int> onsetsMs, {
  int sampleRateHz = 48000,
  int tailMs = 300,
  List<double>? clap,
}) {
  if (onsetsMs.isEmpty) throw ArgumentError('Clap track needs onsets');
  final voice = clap ?? renderClap(sampleRateHz: sampleRateHz);
  final starts = [
    for (final ms in onsetsMs) (ms * sampleRateHz / 1000).round(),
  ];
  final length = math.max(
    starts.last + voice.length,
    ((onsetsMs.last + tailMs) * sampleRateHz / 1000).ceil(),
  );
  final choke = math.max(1, clapChokeMs * sampleRateHz ~/ 1000);
  final samples = List<double>.filled(length, 0);
  for (var k = 0; k < starts.length; k++) {
    final start = starts[k];
    final next = k + 1 < starts.length ? starts[k + 1] : null;
    for (var i = 0; i < voice.length && start + i < length; i++) {
      var g = 1.0;
      if (next != null && start + i >= next) {
        final f = start + i - next;
        if (f >= choke) break;
        g = 1 - f / choke;
      }
      samples[start + i] += voice[i] * g;
    }
  }
  final peak = samples.fold(0.0, (m, v) => math.max(m, v.abs()));
  final gain = peak > 0.95 ? 0.95 / peak : 1.0;
  return Pcm16Wav(
    sampleRateHz: sampleRateHz,
    samples: [for (final s in samples) s * gain],
  );
}

/// Count-in: [beats] woodblock-like ticks at [bpm], the first one accented.
Pcm16Wav renderCountIn(double bpm, {int beats = 4, int sampleRateHz = 48000}) {
  final step = 60000 / bpm;
  final length = ((step * beats) * sampleRateHz / 1000).ceil();
  final samples = List<double>.filled(length, 0);
  for (var b = 0; b < beats; b++) {
    final start = (b * step * sampleRateHz / 1000).round();
    final hz = b == 0 ? 1760.0 : 1320.0;
    for (var i = 0; i < 0.05 * sampleRateHz && start + i < length; i++) {
      final t = i / sampleRateHz;
      samples[start + i] +=
          (b == 0 ? 0.6 : 0.45) *
          math.exp(-t / 0.012) *
          math.sin(2 * math.pi * hz * t);
    }
  }
  return Pcm16Wav(sampleRateHz: sampleRateHz, samples: samples);
}

/// Hears the learner's claps. [start] resolves once the microphone is
/// really open; [onClap] gets ms since then.
abstract interface class ClapListener {
  MeasurementSource get source;
  Future<bool> requestPermission();
  Future<void> start(void Function(int ms) onClap);
  Future<void> stop();
  Future<void> close();
}

/// Optional device interruption stream; a reported route or focus change
/// invalidates the turn, never masquerades as a learner's missed claps.
abstract interface class ClapInterruptionSource {
  Stream<AudioLabInterruption> get interruptions;
}

class MicClapListener implements ClapListener, ClapInterruptionSource {
  final _backend = PluginAudioLabBackend(livePcm: true);
  StreamSubscription<List<double>>? _samples;

  @override
  MeasurementSource get source => MeasurementSource.microphone;

  @override
  Stream<AudioLabInterruption> get interruptions => _backend.interruptions;

  @override
  Future<bool> requestPermission() => _backend.requestMicrophonePermission();

  @override
  Future<void> start(void Function(int ms) onClap) async {
    final detector = ClapOnsetDetector(onClap: onClap);
    await _samples?.cancel();
    _samples = _backend.liveSamples.listen(
      (chunk) => detector.add(chunk, _backend.liveSampleRateHz),
    );
    await _backend.startCapture();
  }

  /// Nothing is kept: the claps were the only thing read from the audio.
  @override
  Future<void> stop() async {
    await _samples?.cancel();
    _samples = null;
    await _backend.discardCapture();
  }

  @override
  Future<void> close() async {
    await _samples?.cancel();
    await _backend.close();
  }
}

enum _Step { ready, listening, countIn, yourTurn, result, denied }

/// Silence before the reference's first clap (one clap windup, ~290 ms),
/// so the hands close into the first clap instead of snapping shut at 0. Playback only: answers are still judged against the rhythm's
/// own onsets.
final int clapLeadInMs = clapTiming.windupMs.ceil();

/// Clap-back training: hear a rhythm (hands clap with it), get a count-in at
/// its tempo, then clap it back while the microphone listens. Both rhythms
/// are compared beat by beat with the shared rhythm matcher (±120 ms); the
/// first clap anchors the answer, so device latency and a late start do not
/// count. A clean echo opens the next, harder rhythm. It never reaches XP or
/// mastery; eligible microphone rounds enter shared history as
/// device-unverified indicators with no overall score.
class ClapRhythmScreen extends StatefulWidget {
  const ClapRhythmScreen({
    super.key,
    this.player,
    this.listener,
    this.random,
    this.onRoundFinished,
    this.lessonRhythmId,
  });

  /// A phrase lesson's step: this one rhythm; the clap level does not move.
  final String? lessonRhythmId;

  /// Called once when a round ends with claps heard (a round was done, not
  /// necessarily passed). Used by the exam route's echo step.
  final VoidCallback? onRoundFinished;
  final ReferenceClipPlayer? player;
  final ClapListener? listener;
  final math.Random? random;
  @override
  State<ClapRhythmScreen> createState() => _ClapRhythmScreenState();
}

class _ClapRhythmScreenState extends State<ClapRhythmScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final List<ClapRhythm> _ladder = clapLadder;
  late int _level;
  late ClapRhythm _rhythm;
  final ClapCue _cue = ClapCue();

  List<double>? _sample;
  Ticker? _ticker;
  ReferenceClipPlayer? _player;
  ClapListener? _ear;
  StreamSubscription<AudioLabInterruption>? _earInterruptions;
  _Step _step = _Step.ready;
  int _next = 0;
  int _hit = -1;
  int _count = 0;
  final List<int> _claps = [];
  Timer? _finish;
  Completer<void>? _referenceAnimation;
  Future<void>? _earOpening;
  Future<void>? _earStopping;
  Future<bool>? _permissionOpening;
  Future<void>? _interruptCleanup;
  bool _cleanupFailed = false;
  bool _permissionPending = false;
  bool _active = true;
  bool _judging = false;
  RhythmAnalysisResult? _result;
  double? _spanRatio;
  int _run = 0;
  int _cheers = 0;

  /// Times the current rhythm was played this round (the aksak screen's
  /// "reference plays"); reset when the rhythm changes.
  int _plays = 0;
  bool _playbackFailed = false;
  bool _details = false;
  final RoundStreak _streak = RoundStreak();

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _active = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    _level = 0;
    _rhythm = _ladder.first;
    loadClapSample().then((s) => _sample = s);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_step == _Step.ready && _result == null && _run == 0) {
      _level = TrainerScope.read(
        context,
      ).store.clapLevel.clamp(0, _ladder.length - 1);
      _rhythm = _ladder[_level];
      if (widget.lessonRhythmId case final id?) {
        for (final (i, r) in _ladder.indexed) {
          if (r.id == id) {
            _level = i;
            _rhythm = r;
          }
        }
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // An OS permission prompt can briefly inactivate the app.
    if (state == AppLifecycleState.inactive && _permissionPending) return;
    _active = state == AppLifecycleState.resumed;
    if (!_active) _interruptTurn();
  }

  void _interruptTurn() {
    if (!mounted || _interruptCleanup != null) return;
    if (!_permissionPending &&
        (_step == _Step.ready ||
            _step == _Step.denied ||
            _step == _Step.result)) {
      return;
    }
    ++_run;
    _ticker?.dispose();
    _ticker = null;
    _finish?.cancel();
    _completeReferenceAnimation();
    setState(() {
      _step = _Step.ready;
      _playbackFailed = true;
      _claps.clear();
      _plays = 0;
      _hit = -1;
      _result = null;
      _judging = false;
    });
    _beginCleanup();
  }

  void _beginCleanup() {
    if (_interruptCleanup != null) return;
    _interruptCleanup = _stopInterruptedTurn()
        .catchError((Object _) {
          _cleanupFailed = true;
        })
        .whenComplete(() {
          _interruptCleanup = null;
          if (mounted) setState(() {});
        });
  }

  void _completeReferenceAnimation() {
    final animation = _referenceAnimation;
    if (animation != null && !animation.isCompleted) animation.complete();
    _referenceAnimation = null;
  }

  Future<void> _stopInterruptedTurn() async {
    try {
      await _player?.stop();
    } finally {
      await _stopEar();
    }
  }

  Future<void> _stopEar() => _earStopping ??= _stopEarOnce().whenComplete(() {
    _earStopping = null;
  });

  Future<void> _stopEarOnce() async {
    try {
      await _permissionOpening;
      await _earOpening;
    } catch (_) {
      // A failed native start may still have acquired resources.
    }
    await _ear?.stop();
  }

  Future<void> _closeEar() async {
    try {
      await _stopEar();
    } finally {
      await _ear?.close();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _earInterruptions?.cancel().ignore();
    _run++;
    _ticker?.dispose();
    _finish?.cancel();
    _completeReferenceAnimation();
    _cue.dispose();
    _player?.close().ignore();
    final cleanup = _interruptCleanup ?? Future<void>.value();
    cleanup.then((_) => _closeEar()).ignore();
    super.dispose();
  }

  bool get _sound =>
      TrainerScope.read(context).liveAudio || widget.player != null;

  Future<PlaybackHandle?> _playWav(List<int> bytes) async {
    if (!_sound) return PlaybackHandle(Future<void>.value());
    try {
      _player ??=
          widget.player ??
          JustAudioClipPlayer(
            requireNaturalCompletion: true,
            naturalCompletionTimeout: const Duration(seconds: 40),
          );
      final handle = await _player!.playWav(bytes);
      handle.completed.ignore();
      return handle;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _completed(PlaybackHandle? handle) async {
    if (handle == null) return false;
    try {
      await handle.completed;
      return true;
    } catch (_) {
      return false;
    }
  }

  void _rejectPlayback(int run) {
    if (!mounted || run != _run) return;
    _beginCleanup();
    setState(() {
      _step = _Step.ready;
      _playbackFailed = true;
      _hit = -1;
    });
  }

  void _bang() => _cue.strike();

  Future<void> _pickStyle() async {
    final store = TrainerScope.read(context).store;
    final picked = await showClapStylePicker(
      context,
      current: ClapStyle.named(store.clapLook),
    );
    if (picked == null || !mounted) return;
    setState(() => store.clapLook = picked.name);
    store.save();
  }

  /// Listen → count-in → your turn, as one run.
  Future<void> _go() async {
    if (!_active ||
        _permissionPending ||
        _interruptCleanup != null ||
        _cleanupFailed) {
      return;
    }
    final run = ++_run;
    _judging = false;
    _ticker?.dispose();
    _finish?.cancel();
    final ear = _ear ??= widget.listener ?? MicClapListener();
    if (ear is ClapInterruptionSource) {
      _earInterruptions ??= (ear as ClapInterruptionSource).interruptions
          .listen(
            (_) => _interruptTurn(),
            onError: (Object _) => _interruptTurn(),
          );
    }
    bool granted;
    _permissionPending = true;
    try {
      granted = await (_permissionOpening = ear.requestPermission());
    } catch (_) {
      granted = false;
    } finally {
      _permissionPending = false;
      _permissionOpening = null;
    }
    if (!mounted || run != _run) return;
    if (!granted) {
      setState(() => _step = _Step.denied);
      return;
    }
    final onsets = [for (final o in _rhythm.onsetsMs) o + clapLeadInMs];
    setState(() {
      _playbackFailed = false;
      _details = false;
      _step = _Step.listening;
      _next = 0;
      _hit = -1;
      _result = null;
      _claps.clear();
    });
    final reference = await _playWav(
      renderClapTrack(onsets, clap: _sample).encode(),
    );
    if (!mounted || run != _run) return;
    if (reference == null) {
      _rejectPlayback(run);
      return;
    }
    final completed = _completed(reference);
    final done = _referenceAnimation = Completer<void>();
    _ticker = createTicker((elapsed) {
      final ms = elapsed.inMilliseconds;
      var hit = false;
      while (_next < onsets.length && ms >= onsets[_next]) {
        _next++;
        hit = true;
      }
      if (hit) {
        _bang();
        // The hands start closing into the next clap before it lands.
        if (_next < onsets.length) {
          _cue.expect(Duration(milliseconds: onsets[_next] - ms));
        }
        setState(() => _hit = _next - 1);
      }
      if (ms >= onsets.last + 500) {
        _ticker?.stop();
        _completeReferenceAnimation();
      }
    })..start();
    await done.future;
    if (!mounted || run != _run) return;
    final heard = await completed;
    if (!mounted || run != _run) return;
    if (!heard) {
      _rejectPlayback(run);
      return;
    }
    _plays++;
    final counted = await _countIn(run);
    if (!mounted || run != _run) return;
    if (!counted) {
      _rejectPlayback(run);
      return;
    }
    await _listen(run);
  }

  Future<bool> _countIn(int run) async {
    final step = Duration(milliseconds: (60000 / _rhythm.bpm).round());
    setState(() => _step = _Step.countIn);
    final completed = _playWav(
      renderCountIn(_rhythm.bpm).encode(),
    ).then(_completed);
    for (var b = 1; b <= 4; b++) {
      if (!mounted || run != _run) return false;
      setState(() => _count = b);
      await Future<void>.delayed(step);
    }
    return completed;
  }

  Future<void> _listen(int run) async {
    final ear = _ear ??= widget.listener ?? MicClapListener();
    // The hand-over: a felt and heard "go" before the microphone opens, so
    // the cue itself is never taken for a clap.
    HapticFeedback.heavyImpact();
    final cue = await _playWav(renderGoCue().encode());
    if (!await _completed(cue)) {
      _rejectPlayback(run);
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted || run != _run) return;
    try {
      final opening = _earOpening = ear.start((ms) {
        if (!mounted || run != _run || _step != _Step.yourTurn || _judging) {
          return;
        }
        _bang();
        setState(() => _claps.add(ms));
        // Every clap is in: judge now, so a sound after the last clap
        // (an echo, a stray clap) is never counted as extra.
        if (_claps.length >= _rhythm.onsetsMs.length) {
          _judge(run);
        } else {
          _armFinish(run);
        }
      });
      await opening;
    } catch (_) {
      if (mounted && run == _run) _rejectPlayback(run);
      return;
    } finally {
      _earOpening = null;
    }
    if (!mounted || run != _run) return;
    // No clock yet: the turn waits for the learner, and the first clap
    // starts the timing (see [_armFinish]).
    setState(() => _step = _Step.yourTurn);
  }

  /// Ends the turn after a pause once the learner has started: the rhythm's
  /// longest gap plus the match window once every clap is in, otherwise
  /// 2.5 s. Before the first clap nothing runs; "I am done" still ends it.
  void _armFinish(int run) {
    _finish?.cancel();
    if (_claps.isEmpty) return;
    final onsets = _rhythm.onsetsMs;
    var longest = 0;
    for (var i = 1; i < onsets.length; i++) {
      longest = math.max(longest, onsets[i] - onsets[i - 1]);
    }
    final wait = _claps.length >= onsets.length
        ? Duration(
            milliseconds: math.max(
              600,
              longest + RhythmAnalysisDefaults.toleranceMs,
            ),
          )
        : const Duration(milliseconds: 2500);
    _finish = Timer(wait, () => _judge(run));
  }

  Future<void> _judge(int run) async {
    _finish?.cancel();
    if (!mounted || run != _run || _step != _Step.yourTurn || _judging) return;
    _judging = true;
    if (!await _stopForResult(run)) return;
    if (!mounted || run != _run) return;
    final reference = _rhythm.onsetsMs;
    final result = _claps.isEmpty
        ? null
        : await EventRhythmAnalyzer().analyze(
            RhythmAnalysisRequest(
              expectedOnsetsMs: reference,
              userOnsetsMs: normalizeClapTempo(
                reference,
                _claps.take(256).toList(),
              ),
            ),
          );
    if (!mounted || run != _run) return;
    final passed = _passed(result);
    final progressEligible =
        _ear != null && isClapProgressEligible(_ear!.source);
    if (result != null && progressEligible) {
      widget.onRoundFinished?.call();
      final id = newKoroRoundId();
      unawaited(
        recordKoroRound(
          TrainerScope.read(context).history,
          KoroRoundResult.clap(
            sessionId: id,
            exerciseId: 'clap-${_rhythm.id}',
            contentVersion: 'clap-1',
            difficulty: _level + 1,
            expectedOnsetsMs: reference,
            tempoBpm: _rhythm.bpm,
            referencePlays: _plays,
            analysis: result,
            source: _ear!.source,
            createdAt: DateTime.now().toUtc(),
          ),
          attemptId: id,
        ),
      );
      // ADR-049: the learner's own microphone round feeds the Ritim axis.
      final ratio = _ratio(result);
      if (ratio != null) {
        TrainerScope.read(
          context,
        ).store.recordMicRound(SkillAxis.rhythm, ratio);
      }
    }
    if (passed && progressEligible && widget.lessonRhythmId == null) {
      final store = TrainerScope.read(context).store;
      if (_level + 1 > store.clapLevel && _level + 1 < _ladder.length) {
        store.clapLevel = _level + 1;
        store.save();
      }
    }
    if (result != null && progressEligible) _streak.record(passed);
    setState(() {
      _result = result;
      _spanRatio = clapSpanRatio(reference, _claps.take(256).toList());
      _step = _Step.result;
      if (passed) _cheers++;
    });
  }

  /// "Listen once more" during the learner's turn: the turn is dropped
  /// unjudged (claps so far are discarded, no round is reported), the
  /// microphone closes before the rhythm plays, then the full run restarts.
  Future<void> _relisten() async {
    if (_judging || !_active) return;
    _run++;
    _finish?.cancel();
    final run = _run;
    _judging = true;
    if (!await _stopForResult(run)) return;
    _go();
  }

  Future<bool> _stopForResult(int run) async {
    try {
      await _stopEar();
    } catch (_) {
      _cleanupFailed = true;
      if (mounted && run == _run) {
        setState(() {
          _step = _Step.ready;
          _claps.clear();
          _result = null;
        });
      }
      return false;
    }
    return mounted && run == _run;
  }

  double? _ratio(RhythmAnalysisResult? r) => r == null
      ? null
      : roundRatio(
          right: r.matchedCount,
          expected: _rhythm.onsetsMs.length,
          extra: r.extraCount,
        );

  /// The learner's success bar (Settings). At 100 % this is the original
  /// rule: every clap matched, none missing, none extra.
  bool _passed(RhythmAnalysisResult? r) =>
      meetsPassBar(_ratio(r), TrainerScope.read(context).store.passPercent);

  bool get _dots => _level < clapDotsHiddenFrom(_ladder.length);

  void _moveTo(int level) {
    _run++;
    _ticker?.dispose();
    _ticker = null;
    _finish?.cancel();
    setState(() {
      _level = level.clamp(0, _ladder.length - 1);
      _rhythm = _ladder[_level];
      _result = null;
      _claps.clear();
      _hit = -1;
      _plays = 0;
    });
    _go();
  }

  @override
  Widget build(BuildContext context) {
    final r = _rhythm;
    final turkish = r.family == RhythmFamily.turkish;
    final result = _result;
    final style = ClapStyle.named(TrainerScope.of(context).store.clapLook);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            ExerciseHeader(
              title: tr('Alkışla ritim', 'Clap the rhythm'),
              category: tr('Ritim, mikrofonla', 'Rhythm, with the microphone'),
              progress: (_level + 1) / _ladder.length,
              progressColor: TC.koro,
              onInfo: () => showExerciseInfoSheet(
                context,
                title: tr('Bu egzersiz hakkında', 'About this exercise'),
                paragraphs: [
                  tr(
                    'Taslak içerik: ritimler ve geçme ölçütü eğitimci onayı bekliyor.',
                    'Draft content: the rhythms and the pass criterion await educator approval.',
                  ),
                  _readyHint(),
                  tr(
                    'Mikrofon yalnız sıra sende iken açılır. İlk alkışın zamanlamayı başlatır; alkışların ritimle vuruş vuruş karşılaştırılır.',
                    'The microphone opens only on your turn. Your first clap starts the timing; your claps are compared with the rhythm beat by beat.',
                  ),
                  tr(
                    'Bu tur XP vermez. Telefonda alkış zamanlamasının doğruluğu henüz doğrulanmadı.',
                    'This round gives no XP. Clap timing accuracy on phones is not verified yet.',
                  ),
                ],
              ),
              chips: [
                ExerciseChip(
                  tr(
                    'Seviye ${_level + 1}/${_ladder.length}',
                    'Level ${_level + 1}/${_ladder.length}',
                  ),
                ),
                ExerciseChip(
                  turkish
                      ? tr('Türk müziği', 'Turkish')
                      : tr('Batı müziği', 'Western'),
                ),
                ExerciseChip(
                  tr('Taslak', 'Draft'),
                  key: const Key('clap_draft_label'),
                  warn: true,
                ),
                // DESIGN-23: the compact streak pill, as in the quiz,
                // instead of a banner in the result.
                if (_step == _Step.result &&
                    result != null &&
                    _streak.active &&
                    _passed(result))
                  PopIn(
                    key: ValueKey('clap_streak_${_streak.count}'),
                    child: StreakChip(
                      key: const Key('clap_streak'),
                      count: _streak.count,
                      percent: ratioPercent(_ratio(result)!),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: FitOrScroll(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // DESIGN-42: phase pills, then the hands on a pastel
                      // stage, then a white rail card with the rhythm.
                      _PhaseStrip(step: _step),
                      const SizedBox(height: 12),
                      Container(
                        key: const Key('clap_stage'),
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                        decoration: BoxDecoration(
                          color: TC.deckTints[0],
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Column(
                          children: [
                            Builder(
                              builder: (context) {
                                // Page and card padding: 20 + 14 a side.
                                final w = math.min(
                                  MediaQuery.sizeOf(context).width - 68,
                                  300.0,
                                );
                                // One stage height for every step, so the
                                // hands keep their size from listening to
                                // the result (DESIGN-40); only what sits
                                // under them changes.
                                final h = w * 0.56;
                                // The hands clap the reference too: the
                                // bird no longer claps it (user decision
                                // 2026-11-28, DESIGN-43).
                                // A pass: the hands themselves applaud
                                // three times; rings and confetti stay
                                // inside the stage.
                                return ClipRect(
                                  child: ApplauseBurst(
                                    shot: _cheers,
                                    showBadge: false,
                                    scale: 0.42,
                                    onClap: (i) {
                                      _bang();
                                      const c = ApplauseBurst.claps;
                                      if (i + 1 < c.length) {
                                        _cue.expect(
                                          Duration(
                                            milliseconds:
                                                ((c[i + 1] - c[i]) * 1000)
                                                    .round(),
                                          ),
                                        );
                                      }
                                    },
                                    child: ClapStage(
                                      cue: _cue,
                                      style: style,
                                      size: Size(w, h),
                                    ),
                                  ),
                                );
                              },
                            ),
                            // The look is picked before a run; the result
                            // keeps its room for the outcome (DESIGN-40).
                            if (_step == _Step.ready)
                              _StyleChip(style: style, onTap: _pickStyle),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppCard(
                        key: const Key('clap_rail'),
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Expanded(
                                  child: Text(
                                    r.title,
                                    key: const Key('clap_title'),
                                    style: TT.h3,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  tr(
                                    '${r.onsetsMs.length} alkış · ${r.bpm.round()} BPM',
                                    '${r.onsetsMs.length} claps · ${r.bpm.round()} BPM',
                                  ),
                                  style: TT.small,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (!_dots)
                              Text(
                                tr(
                                  'İleri seviye: noktalar yok, yalnız kulağınla.',
                                  'Advanced level: no dots, ears only.',
                                ),
                                key: const Key('clap_ears_only'),
                                textAlign: TextAlign.center,
                                style: TT.small,
                              )
                            else if (_step == _Step.result ||
                                _step == _Step.yourTurn)
                              _ClapCompare(
                                reference: r.onsetsMs,
                                claps: _claps,
                                result: _step == _Step.result ? result : null,
                                judged: _step == _Step.result,
                              )
                            else if (_step == _Step.countIn)
                              _CountPips(count: _count)
                            else
                              _Beats(rhythm: r, hit: _hit),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_step == _Step.yourTurn)
                        YourTurnCue(
                          action: tr('Alkışla!', 'Clap!'),
                          detail: _hint(result),
                        )
                      else ...[
                        if (_step == _Step.result && _passed(result))
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: PopIn(child: _PassTick()),
                          ),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            _headline(result),
                            key: const Key('clap_status'),
                            textAlign: TextAlign.center,
                            style: TT.h2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _hint(result),
                          textAlign: TextAlign.center,
                          style: TT.small,
                        ),
                        // DESIGN-42: the info sheet's microphone sentence,
                        // where the run starts.
                        if (_step == _Step.ready) ...[
                          const SizedBox(height: 10),
                          Row(
                            key: const Key('clap_mic_note'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Ic.mic, size: 14, color: TC.coralDeep),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  tr(
                                    'Mikrofon yalnız sıra sende iken açılır.',
                                    'The microphone opens only on your turn.',
                                  ),
                                  style: TT.small,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                      if (_step == _Step.result && result != null) ...[
                        const SizedBox(height: 14),
                        _ClapMetrics(
                          result: result,
                          expected: r.onsetsMs.length,
                          caught: _ratio(result)!,
                          passPercent: TrainerScope.of(
                            context,
                          ).store.passPercent,
                          passed: _passed(result),
                          plays: _plays,
                          details: _details,
                          onDetails: () => setState(() => _details = !_details),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(children: _buttons(result)),
            ),
          ],
        ),
      ),
    );
  }

  String _headline(RhythmAnalysisResult? result) => switch (_step) {
    _Step.ready => tr(
      'Dinle, sonra aynısını alkışla',
      'Listen, then clap it back',
    ),
    _Step.listening => tr('Dinle', 'Listen'),
    _Step.countIn => tr('Hazır ol', 'Get ready'),
    _Step.yourTurn => tr('Sıra sende!', 'Your turn!'),
    _Step.denied => tr('Mikrofon gerekli', 'Microphone needed'),
    _Step.result =>
      result == null
          ? tr('Alkış duyamadım', 'No claps heard')
          : _passed(result)
          ? tr('Ritmi yakaladın', 'You caught the rhythm')
          : tr('Henüz tam değil', 'Not quite yet'),
  };

  String _hint(RhythmAnalysisResult? result) {
    final base = _baseHint(result);
    final note = _step == _Step.result ? clapTempoNote(_spanRatio) : null;
    return note == null ? base : '$base $note.';
  }

  /// The hands clap the reference, then the learner claps it back.
  String _readyHint() => tr(
    'Eller alkışlar, sonra sıra sende.',
    'The hands clap, then it is your turn.',
  );

  String _baseHint(RhythmAnalysisResult? result) {
    switch (_step) {
      case _Step.ready:
        if (_cleanupFailed) {
          return tr(
            'Ses kaynakları kapatılamadı. Bu ekranı kapatıp yeniden aç.',
            'Audio cleanup failed. Close and reopen this screen.',
          );
        }
        return _playbackFailed
            ? tr(
                'Ses tamamlanmadı. Yeniden dinle ve dene.',
                'Playback did not finish. Listen and try again.',
              )
            : _readyHint();
      case _Step.listening:
        return tr(
          'Alkışları say, aralıkları hisset.',
          'Count the claps, feel the gaps.',
        );
      case _Step.countIn:
        return tr('Tempoyu tut…', 'Keep the tempo…');
      case _Step.yourTurn:
        if (_claps.isEmpty) {
          return tr(
            'Hazır olunca başla; süre ilk alkışınla başlar · mikrofon açık',
            'Start when ready; timing starts with your first clap · microphone on',
          );
        }
        return tr(
          '${_claps.length}/${_rhythm.onsetsMs.length} alkış · mikrofon açık',
          '${_claps.length}/${_rhythm.onsetsMs.length} claps · microphone on',
        );
      case _Step.denied:
        return tr(
          'Alkışlarını duymak için mikrofon izni ver: Ayarlar > Vocalart > Mikrofon.',
          'Allow the microphone to hear your claps: Settings > Vocalart > Microphone.',
        );
      case _Step.result:
        if (result == null) {
          return tr(
            'Telefonu yakına koy ve net alkışla. Gürültülü yerde alkışlar seçilemeyebilir.',
            'Keep the phone close and clap clearly. In a noisy room claps may be missed.',
          );
        }
        if (_passed(result)) {
          final store = TrainerScope.of(context).store;
          return store.clapLevel > _level
              ? tr(
                  'Seviye ${store.clapLevel + 1} açıldı.',
                  'Level ${store.clapLevel + 1} unlocked.',
                )
              : tr(
                  'Son seviyedesin; istediğin ritmi tekrar et.',
                  'Top level; repeat any rhythm you like.',
                );
        }
        final parts = [
          if (result.missedCount > 0)
            tr(
              '${result.missedCount} alkış eksik',
              '${result.missedCount} missing',
            ),
          if (result.extraCount > 0)
            tr('${result.extraCount} fazla', '${result.extraCount} extra'),
        ];
        final worst = result.alignment
            .where((m) => m.isMatched && m.offsetMs != null)
            .fold<int?>(
              null,
              (w, m) =>
                  w == null || m.offsetMs!.abs() > w.abs() ? m.offsetMs : w,
            );
        if (worst != null && worst.abs() > 60) {
          parts.add(
            tr(
              'en büyük kayma ${worst.abs()} ms ${worst > 0 ? 'geç' : 'erken'}',
              'largest slip ${worst.abs()} ms ${worst > 0 ? 'late' : 'early'}',
            ),
          );
        }
        return '${parts.join(' · ')}. ${tr('Bir kez daha dinle.', 'Listen once more.')}';
    }
  }

  List<Widget> _buttons(RhythmAnalysisResult? result) {
    switch (_step) {
      case _Step.ready:
        return [
          BigButton(
            key: const Key('clap_start'),
            label: tr('Dinle ve başla', 'Listen and start'),
            icon: Ic.volume2,
            onPressed: _cleanupFailed ? null : _go,
          ),
        ];
      case _Step.listening:
      case _Step.countIn:
        return const [];
      case _Step.yourTurn:
        return [
          BigButton(
            key: const Key('clap_done'),
            label: tr('Bitirdim', 'I am done'),
            icon: Ic.check,
            onPressed: () => _judge(_run),
          ),
          TextLink(
            tr('Bir kez daha dinle', 'Listen once more'),
            key: const Key('clap_relisten'),
            onTap: _relisten,
          ),
        ];
      case _Step.denied:
        return [
          BigButton(
            key: const Key('clap_retry'),
            label: tr('Tekrar dene', 'Try again'),
            onPressed: _go,
          ),
        ];
      case _Step.result:
        if (_passed(result)) {
          return [
            BigButton(
              key: const Key('clap_next'),
              label: _level + 1 < _ladder.length
                  ? tr('Sonraki ritim', 'Next rhythm')
                  : tr('Baştan başla', 'Start over'),
              icon: Ic.arrowRight,
              onPressed: () =>
                  _moveTo(_level + 1 < _ladder.length ? _level + 1 : 0),
            ),
            TextLink(
              tr('Bunu tekrar alkışla', 'Clap this again'),
              key: const Key('clap_again'),
              onTap: _go,
            ),
          ];
        }
        return [
          BigButton(
            key: const Key('clap_again'),
            label: tr('Tekrar dinle ve alkışla', 'Listen and clap again'),
            icon: Ic.rotateCcw,
            onPressed: _go,
          ),
          if (_level > 0)
            TextLink(
              tr('Bir önceki ritme dön', 'Back to the previous rhythm'),
              key: const Key('clap_easier'),
              onTap: () => _moveTo(_level - 1),
            ),
        ];
    }
  }
}

/// The rhythm-echo (aksak) screen's measurements on a clap round: on time /
/// off a bit / missed-extra counts, the share caught against the pass bar,
/// and on request the measurement details (mean offsets, the experimental
/// timing score, each clap's offset, reference plays). Offsets are after
/// the first-clap anchor and tempo normalisation; nothing unmeasured is
/// shown as a number.
class _ClapMetrics extends StatelessWidget {
  const _ClapMetrics({
    required this.result,
    required this.expected,
    required this.caught,
    required this.passPercent,
    required this.passed,
    required this.plays,
    required this.details,
    required this.onDetails,
  });
  final RhythmAnalysisResult result;
  final int expected;
  final double caught;
  final int passPercent;
  final bool passed;
  final int plays;
  final bool details;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final a = result;
    final onTime = a.matchedCount - a.earlyCount - a.lateCount;
    final summary = StringBuffer(
      tr(
        '$expected alkışın ${a.matchedCount} tanesi eşleşti',
        '${a.matchedCount} of $expected claps matched',
      ),
    );
    if (a.missedCount > 0) {
      summary.write(
        tr(', ${a.missedCount} eksik', ', ${a.missedCount} missed'),
      );
    }
    if (a.extraCount > 0) {
      summary.write(tr(', ${a.extraCount} fazla', ', ${a.extraCount} extra'));
    }
    if (a.earlyCount > 0) {
      summary.write(tr(', ${a.earlyCount} erken', ', ${a.earlyCount} early'));
    }
    if (a.lateCount > 0) {
      summary.write(tr(', ${a.lateCount} geç', ', ${a.lateCount} late'));
    }
    summary.write('.');
    String ms(double? v) => v == null
        ? tr('Ölçülmedi', 'Not measured')
        : '${v.toStringAsFixed(0)} ms';
    final mean = a.averageOffsetMs;
    return AppCard(
      key: const Key('clap_metrics'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final (n, label, colour) in [
                (onTime, tr('zamanında', 'on time'), TC.teal),
                (
                  a.earlyCount + a.lateCount,
                  tr('kaymış', 'off a bit'),
                  TC.amber,
                ),
                (
                  a.missedCount + a.extraCount,
                  tr('eksik/fazla', 'missed/extra'),
                  TC.coral,
                ),
              ]) ...[
                if (label != tr('zamanında', 'on time'))
                  const SizedBox(width: 8),
                Expanded(
                  child: _MetricCount(n: n, label: label, colour: colour),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tr(
              'Ritmin %${ratioPercent(caught)} kadarını yakaladın · geçmek için %$passPercent',
              'You caught ${ratioPercent(caught)}% of the rhythm · $passPercent% to pass',
            ),
            key: const Key('clap_caught_percent'),
            style: TT.title.copyWith(fontSize: 14.5),
          ),
          const SizedBox(height: 6),
          Text(
            summary.toString(),
            key: const Key('clap_result_summary'),
            style: TT.body.copyWith(color: TC.ink),
          ),
          const SizedBox(height: 4),
          TextLink(
            details
                ? tr('Ayrıntıyı gizle', 'Hide details')
                : tr('Ölçüm ayrıntısı', 'Measurement details'),
            key: const Key('clap_details'),
            onTap: onDetails,
          ),
          if (details)
            Column(
              key: const Key('clap_details_panel'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in a.alignment)
                      _ClapChip(
                        m.isExtra
                            ? tr('Fazla', 'Extra')
                            : m.isMissed
                            ? '${m.referenceIndex! + 1}. ${tr('eksik', 'missed')}'
                            : m.offsetMs!.abs() <=
                                  RhythmAnalysisDefaults.onTimeToleranceMs
                            ? '${m.referenceIndex! + 1}. ${tr('zamanında', 'on time')}'
                            : m.offsetMs! < 0
                            ? '${m.referenceIndex! + 1}. ${tr('${-m.offsetMs!} ms erken', '${-m.offsetMs!} ms early')}'
                            : '${m.referenceIndex! + 1}. ${tr('${m.offsetMs} ms geç', '${m.offsetMs} ms late')}',
                        m.isMatched
                            ? (m.offsetMs!.abs() <=
                                      RhythmAnalysisDefaults.onTimeToleranceMs
                                  ? TC.teal
                                  : TC.amber)
                            : TC.coral,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    'Deneysel zamanlama puanı: ${a.timingAccuracy.value?.toStringAsFixed(0) ?? 'Ölçülmedi'}',
                    'Experimental timing score: ${a.timingAccuracy.value?.toStringAsFixed(0) ?? 'Not measured'}',
                  ),
                  style: TT.small,
                ),
                Text(
                  tr(
                    'Ortalama mutlak sapma: ${ms(a.averageAbsoluteOffsetMs)}',
                    'Mean absolute offset: ${ms(a.averageAbsoluteOffsetMs)}',
                  ),
                  style: TT.small,
                ),
                Text(
                  mean == null
                      ? tr(
                          'Ortalama eğilim: Ölçülmedi',
                          'Average lean: Not measured',
                        )
                      : mean < 0
                      ? tr(
                          'Ortalama eğilim: ${(-mean).toStringAsFixed(0)} ms erken',
                          'Average lean: ${(-mean).toStringAsFixed(0)} ms early',
                        )
                      : tr(
                          'Ortalama eğilim: ${mean.toStringAsFixed(0)} ms geç',
                          'Average lean: ${mean.toStringAsFixed(0)} ms late',
                        ),
                  style: TT.small,
                ),
                Text(
                  tr('Referans dinleme: $plays', 'Reference plays: $plays'),
                  key: const Key('clap_plays'),
                  style: TT.small,
                ),
                Text(
                  tr(
                    'İlk alkış başlangıç kabul edilir; tempo farkı sapmadan önce düzeltilir. Puan formülü taslaktır, sınav rubriği değildir ve eğitimci kalibrasyonu bekliyor.',
                    'The first clap is the start; a tempo difference is corrected before offsets. The score formula is a draft, not an exam rubric, and awaits educator calibration.',
                  ),
                  style: TT.small.copyWith(fontSize: 11.5, color: TC.muted),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MetricCount extends StatelessWidget {
  const _MetricCount({
    required this.n,
    required this.label,
    required this.colour,
  });
  final int n;
  final String label;
  final Color colour;
  // DESIGN-42: a neutral tile; the colour is only the dot.
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
    decoration: BoxDecoration(
      color: TC.canvas,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$n', style: TT.h2),
        const SizedBox(height: 2),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                style: TT.small.copyWith(fontSize: 11.5),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ClapChip extends StatelessWidget {
  const _ClapChip(this.label, this.colour);
  final String label;
  final Color colour;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: colour),
    ),
    child: Text(label, style: TT.small.copyWith(fontSize: 11.5)),
  );
}

/// Reference claps above, the learner's below, anchored on the first clap
/// (see [RhythmTrack]): live while clapping, joined pairs once judged.
class _ClapCompare extends StatelessWidget {
  const _ClapCompare({
    required this.reference,
    required this.claps,
    required this.result,
    required this.judged,
  });
  final List<int> reference;
  final List<int> claps;
  final RhythmAnalysisResult? result;
  final bool judged;
  @override
  Widget build(BuildContext context) {
    final first = claps.isEmpty ? 0 : claps.first;
    final mine = [for (final c in claps) c - first + reference.first];
    final r = result;
    return KeyedSubtree(
      key: const Key('clap_compare'),
      child: RhythmTrack(
        reference: reference,
        taps: mine,
        goodMs: 60,
        windowMs: RhythmAnalysisDefaults.toleranceMs,
        links: !judged
            ? null
            : [
                for (final m in r?.alignment ?? const <RhythmEventMatch>[])
                  if (m.isMatched)
                    RhythmLink(m.referenceIndex!, m.userIndex!, m.offsetMs),
              ],
      ),
    );
  }
}

/// Small pill under the hands: the current clap look, tap to change.
class _StyleChip extends StatelessWidget {
  const _StyleChip({required this.style, required this.onTap});
  final ClapStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tr(
      'Alkış görünümü: ${style.title}. Değiştir',
      'Clap look: ${style.title}. Change',
    ),
    excludeSemantics: true,
    // A screen reader activates the node itself: excludeSemantics drops
    // the inner tap (dogfood 2026-12-07).
    onTap: onTap,
    child: GestureDetector(
      key: const Key('clap_style'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: TC.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: TC.line, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Ic.sparkles, size: 15, color: TC.primary),
              const SizedBox(width: 6),
              Text(
                style.title,
                style: TT.small.copyWith(
                  color: TC.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Ic.chevronDown, size: 15, color: TC.muted),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The onsets on a time line; claps already heard are filled.
class _Beats extends StatelessWidget {
  const _Beats({required this.rhythm, required this.hit});
  final ClapRhythm rhythm;
  final int hit;
  @override
  Widget build(BuildContext context) {
    final ms = rhythm.onsetsMs;
    final span = math.max(1, ms.last);
    final reduced = ResoniaMotion.reduced(context);
    // Align instead of LayoutBuilder: the page sizes itself intrinsically.
    return ExcludeSemantics(
      child: SizedBox(
        height: 28,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 13,
              height: 2,
              child: Container(color: TC.line),
            ),
            for (var i = 0; i < ms.length; i++)
              Align(
                alignment: Alignment(-1 + 2 * ms[i] / span, 0),
                // A beat that just landed swells and settles, so each clap
                // is seen on the line as well as heard.
                child: TweenAnimationBuilder<double>(
                  key: ValueKey('beat_${i}_${i <= hit}'),
                  tween: Tween(begin: i <= hit && !reduced ? 1.4 : 1, end: 1),
                  duration: ResoniaMotion.enter,
                  curve: Curves.easeOutBack,
                  builder: (context, k, child) =>
                      Transform.scale(scale: k, child: child),
                  child: Container(
                    key: Key('clap_beat_$i'),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: i <= hit ? TC.koro : TC.card,
                      border: Border.all(color: TC.koro, width: 2),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The three phases of a run, lit as they happen (DESIGN-23): listen,
/// count four, clap. Done phases turn sky blue with a tick (DESIGN-42);
/// nothing is lit while ready.
class _PhaseStrip extends StatelessWidget {
  const _PhaseStrip({required this.step});
  final _Step step;

  int get _at => switch (step) {
    _Step.listening => 0,
    _Step.countIn => 1,
    _Step.yourTurn => 2,
    _Step.result => 3,
    _Step.ready || _Step.denied => -1,
  };

  @override
  Widget build(BuildContext context) {
    final phases = [
      (Ic.headphones, tr('Dinle', 'Listen')),
      (Ic.hash, tr('Say', 'Count')),
      (Ic.hand, tr('Alkışla', 'Clap')),
    ];
    final at = _at;
    return Semantics(
      // Its own node: inside the stage card it would merge with the title.
      container: true,
      label: at < 0 || at > 2
          ? null
          : tr(
              'Adım ${at + 1} / 3: ${phases[at].$2}',
              'Step ${at + 1} of 3: ${phases[at].$2}',
            ),
      excludeSemantics: true,
      // DESIGN-42: three equal pills over the stage.
      child: Row(
        key: const Key('clap_phases'),
        children: [
          for (var i = 0; i < phases.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _PhaseChip(
                key: Key('clap_phase_$i'),
                icon: i < at ? Ic.check : phases[i].$1,
                label: phases[i].$2,
                state: i == at
                    ? 1
                    : i < at
                    ? 2
                    : 0,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One phase of [_PhaseStrip]: 0 to come, 1 now, 2 done. Fill, border,
/// text and icon change colour together, so the label never fades out
/// against a half-changed fill mid-transition.
class _PhaseChip extends StatelessWidget {
  const _PhaseChip({
    super.key,
    required this.icon,
    required this.label,
    required this.state,
  });
  final IconData icon;
  final String label;
  final int state;

  @override
  Widget build(BuildContext context) {
    final (fill, border, ink) = switch (state) {
      1 => (TC.sun, TC.sun, TC.onSun),
      2 => (TC.navPill, TC.navPill, TC.sunInk),
      _ => (TC.card, TC.line, TC.body),
    };
    final duration = ResoniaMotion.of(context, ResoniaMotion.quick);
    return TweenAnimationBuilder<double>(
      key: ValueKey(state),
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, t, child) => Transform.scale(
        scale: state == 1 ? 0.94 + 0.06 * t : 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: border),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: state == 0 ? TC.muted : ink),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Four large pips for the count-in, one lit per beat in time with the
/// counted clicks, so the tempo is seen as well as heard.
class _CountPips extends StatelessWidget {
  const _CountPips({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      key: const Key('clap_count_pips'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var b = 1; b <= 4; b++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: AnimatedScale(
              duration: ResoniaMotion.of(context, ResoniaMotion.press),
              scale: b == count ? 1.15 : 1,
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: b <= count ? TC.koro : TC.card,
                  border: Border.all(
                    color: b <= count ? TC.koro : TC.line,
                    width: 2,
                  ),
                ),
                child: Text(
                  '$b',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: b <= count ? TC.onSun : TC.muted,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Green tick above "Ritmi yakaladın", like the quiz's right answer.
class _PassTick extends StatelessWidget {
  const _PassTick();
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      key: const Key('clap_pass_tick'),
      width: 52,
      height: 52,
      decoration: BoxDecoration(shape: BoxShape.circle, color: TC.green),
      child: Icon(Ic.check, size: 30, color: TC.canvas),
    ),
  );
}
