import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../app/ui/jelly.dart';
import '../../domain/audio/audio_capture.dart';
import '../../domain/lang.dart';
import '../../features/rhythm_imitation/jelly_scene.dart';
import '../../infrastructure/audio/just_audio_clip_player.dart';
import '../app/scope.dart';
import '../ui/exercise_header.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import 'clap_ladder.dart';
import 'clap_sound.dart';
import 'dictation_level.dart';

/// Store key of the rhythmic dictation level (0-based).
const rhythmDictationKey = 'dictation_rhythm_level';

/// A rhythmic dictation question: [options] are distinct rhythms of the
/// same family, [answer] the index of the one played.
class RhythmDictationQuestion {
  const RhythmDictationQuestion(this.options, this.answer);
  final List<ClapRhythm> options;
  final int answer;
  ClapRhythm get played => options[answer];
}

/// Three rhythms near [level] on the easy-to-hard clap list, so the
/// options differ but are of similar difficulty.
RhythmDictationQuestion rhythmDictationQuestion(
  math.Random random,
  int level, {
  List<ClapRhythm>? pool,
}) {
  final all = pool ?? clapRhythmsEasyToHard;
  const window = 5;
  final start = (level * 2).clamp(0, math.max(0, all.length - window)).toInt();
  final near = all.sublist(start, math.min(all.length, start + window))
    ..shuffle(random);
  final seen = <String>{};
  final options = [
    for (final r in near)
      if (seen.add(r.beats.join(','))) r,
  ].take(3).toList();
  return RhythmDictationQuestion(options, random.nextInt(options.length));
}

/// Levels of the rhythmic dictation ladder (windows over the clap list).
int get rhythmDictationLevels =>
    math.max(1, (clapRhythmsEasyToHard.length - 5) ~/ 2 + 1);

/// Correct answers in a row that open the next rhythmic level.
const rhythmDictationStreakToLevel = 4;

/// Hear a rhythm, then pick it from three drawn ones. Until the answer the
/// stage shows one still jelly, so the rhythm is only in the sound; after it
/// every option can be heard with the ball bouncing over it. Tap-based
/// practice: no microphone, XP, mastery, history or score.
class RhythmDictationScreen extends StatefulWidget {
  const RhythmDictationScreen({super.key, this.random, this.player});
  final math.Random? random;

  /// Test seam; the real screen opens its own clip player.
  final ReferenceClipPlayer? player;

  @override
  State<RhythmDictationScreen> createState() => _RhythmDictationState();
}

class _RhythmDictationState extends State<RhythmDictationScreen>
    with WidgetsBindingObserver {
  late final math.Random _random = widget.random ?? math.Random();
  late RhythmDictationQuestion _question;
  int _level = 0, _streak = 0;
  bool _ready = false;

  /// The recorded clap; until it is read the synthetic one plays.
  List<double>? _sample;
  ReferenceClipPlayer? _player;

  /// The option that sounds now, and whether its clip has really started.
  int? _playing;
  bool _started = false;

  /// Grows with every listen and every dropped one.
  int _run = 0;
  bool _heard = false, _failed = false, _active = true;

  /// The answer, then the option the stage shows and whether the answer
  /// opened the next level.
  int? _chosen;
  int _shown = 0;
  bool _opened = false;

  final _page = ScrollController();

  bool get _needsListening =>
      TrainerScope.read(context).liveAudio || widget.player != null;
  bool get _right => _chosen == _question.answer;
  bool get _topLevel => _level + 1 >= rhythmDictationLevels;
  bool get _canPick => _chosen == null && (!_needsListening || _heard);

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _active = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    loadClapSample().then((s) => _sample = s);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    _ask();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (_active || _playing == null) return;
    setState(() {
      _drop();
      _failed = true;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _run++;
    _player?.close().ignore();
    _page.dispose();
    super.dispose();
  }

  void _ask() {
    _level = storedDictationLevel(
      TrainerScope.read(context),
      rhythmDictationKey,
      rhythmDictationLevels,
    );
    _question = rhythmDictationQuestion(_random, _level);
    _shown = _question.answer;
    _chosen = null;
    _heard = _failed = _opened = false;
  }

  /// Ends whatever sounds; its late end no longer counts as a listen.
  void _drop() {
    _run++;
    _playing = null;
    _started = false;
    _player?.stop().ignore();
  }

  Future<void> _play(int option) async {
    if (!_needsListening || !_active || _playing == option) return;
    if (_playing != null) _drop();
    final run = ++_run;
    bool live() => mounted && run == _run;
    setState(() {
      _failed = false;
      _started = false;
      _playing = option;
      if (_chosen != null) _shown = option;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _showOptions());
    try {
      final player = _player ??=
          widget.player ?? JustAudioClipPlayer(requireNaturalCompletion: true);
      final handle = await player.playWav(
        renderClapTrack([
          for (final o in _question.options[option].onsetsMs) o + clapLeadInMs,
        ], clap: _sample).encode(),
      );
      if (live()) setState(() => _started = true);
      await handle.completed;
      if (!live()) return;
      setState(() {
        _heard = true;
        _playing = null;
      });
    } catch (_) {
      if (!live()) return;
      setState(() {
        _drop();
        _failed = true;
      });
    }
  }

  /// On a small screen or with large text the page scrolls: while a new
  /// rhythm plays, bring the options in.
  void _showOptions() {
    if (!mounted || _chosen != null || !_page.hasClients) return;
    final end = _page.position.maxScrollExtent;
    if (end - _page.offset < 1) return;
    if (ResoniaMotion.reduced(context)) {
      _page.jumpTo(end);
    } else {
      _page.animateTo(
        end,
        duration: ResoniaMotion.medium,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _pick(int i) {
    if (!_canPick) return;
    final right = i == _question.answer;
    setState(() {
      if (_playing != null) _drop();
      _chosen = i;
      _streak = right ? _streak + 1 : 0;
      _opened = right && _streak >= rhythmDictationStreakToLevel && !_topLevel;
    });
    if (_opened) {
      saveDictationLevel(
        TrainerScope.read(context),
        rhythmDictationKey,
        _level + 1,
      );
    }
  }

  void _next() {
    setState(() {
      if (_playing != null) _drop();
      if (_opened) _streak = 0;
      _ask();
    });
    unawaited(_play(_question.answer));
  }

  static String _letter(int i) => String.fromCharCode(65 + i);

  @override
  Widget build(BuildContext context) {
    final answered = _chosen != null;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            ExerciseHeader(
              title: tr('Ritim diktesi', 'Rhythmic dictation'),
              category: tr('Kulak eğitimi, ritim', 'Ear training, rhythm'),
              progress: _topLevel
                  ? 1
                  : (_level + _streak / rhythmDictationStreakToLevel) /
                        rhythmDictationLevels,
              progressColor: TC.koro,
              onInfo: () => showExerciseInfoSheet(
                context,
                title: tr('Bu egzersiz hakkında', 'About this exercise'),
                paragraphs: [
                  tr(
                    'Bir ritim çalar, üç çizimden hangisi olduğunu bulursun. Bir blok bir alkıştır; blok ne kadar genişse sonraki alkış o kadar geç gelir.',
                    'A rhythm plays and you find it among three drawings. One block is one clap; the wider the block, the later the next clap comes.',
                  ),
                  tr(
                    'Üst üste $rhythmDictationStreakToLevel doğru bir üst seviyeyi açar. Yanlış cevap seriyi sıfırlar, seviyeyi düşürmez.',
                    '$rhythmDictationStreakToLevel right answers in a row open the next level. A wrong answer resets the run, not the level.',
                  ),
                  tr(
                    'Taslak: eğitimci onayı bekliyor. Dokunmalı pratiktir; puan, XP ya da not vermez.',
                    'Draft: awaiting an educator. Tap practice; it gives no score, XP or mark.',
                  ),
                ],
              ),
              chips: [
                ExerciseChip(
                  tr(
                    'Seviye ${_level + 1}/$rhythmDictationLevels',
                    'Level ${_level + 1}/$rhythmDictationLevels',
                  ),
                ),
                // Pinned, unlike the stage's words on a small screen.
                ExerciseChip(
                  _opened
                      ? tr(
                          'Seviye ${_level + 2} açık',
                          'Level ${_level + 2} open',
                        )
                      : _topLevel
                      ? tr('Üst üste $_streak', '$_streak in a row')
                      : tr(
                          'Üst üste $_streak/$rhythmDictationStreakToLevel',
                          '$_streak/$rhythmDictationStreakToLevel in a row',
                        ),
                  key: const Key('rhythm_dictation_streak'),
                ),
                ExerciseChip(
                  tr('Taslak', 'Draft'),
                  key: const Key('rhythm_dictation_draft'),
                  warn: true,
                ),
              ],
            ),
            Expanded(
              child: StagePage(
                controller: _page,
                stage: _stage(),
                below: [
                  const SizedBox(height: 10),
                  for (var i = 0; i < _question.options.length; i++)
                    _Option(
                      key: Key('rhythm_option_$i'),
                      letter: _letter(i),
                      rhythm: _question.options[i],
                      right: answered && i == _question.answer,
                      wrong: _chosen == i && !_right,
                      sounding: answered && _playing == i,
                      audible: answered && _needsListening,
                      onTap: answered
                          ? (_needsListening ? () => _play(i) : null)
                          : _canPick
                          ? () => _pick(i)
                          : null,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
              child: answered
                  ? Row(
                      children: [
                        ListenAgainButton(
                          key: const Key('rhythm_dictation_play'),
                          label: tr('Duyduğunu tekrar dinle', 'Hear it again'),
                          onPressed: () => _play(_question.answer),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BigButton(
                            key: const Key('rhythm_dictation_next'),
                            label: tr('Sonraki ritim', 'Next rhythm'),
                            icon: Ic.arrowRight,
                            onPressed: _next,
                          ),
                        ),
                      ],
                    )
                  : BigButton(
                      key: const Key('rhythm_dictation_play'),
                      label: _playing != null
                          ? tr('Çalıyor…', 'Playing…')
                          : _heard
                          ? tr('Tekrar dinle', 'Listen again')
                          : tr('Dinle', 'Listen'),
                      icon: Ic.volume2,
                      color: _heard ? TC.card : TC.sun,
                      onPressed: _playing != null
                          ? null
                          : () => _play(_question.answer),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stage() {
    final answered = _chosen != null;
    final shown = _question.options[_shown];
    final explain = tr(
      'Geniş blok, uzun bekleyiş demek.',
      'A wide block means a long wait.',
    );
    final compare = tr(
      'Şıklara dokun, farkı dinle.',
      'Tap the options and hear the difference.',
    );
    final left = rhythmDictationStreakToLevel - _streak;
    final opened = tr(
      'Seviye ${_level + 2} açıldı.',
      'Level ${_level + 2} is open.',
    );
    final (title, text) = answered
        ? _right
              ? (
                  tr('Doğru duydun', 'You heard it right'),
                  _opened
                      ? opened
                      : _topLevel
                      ? compare
                      : tr(
                          'Yeni seviyeye $left doğru kaldı.',
                          '$left more right for the next level.',
                        ),
                )
              : (
                  tr(
                    'Çalan ${_letter(_question.answer)} idi',
                    'It was ${_letter(_question.answer)}',
                  ),
                  compare,
                )
        : _failed
        ? (
            tr('Dinleme yarıda kaldı', 'Playback stopped early'),
            tr('Yeniden dinleyebilirsin.', 'You can listen again.'),
          )
        : (
            _playing != null
                ? tr('Dinle', 'Listen')
                : _heard
                ? tr('Hangisi çaldı?', 'Which one played?')
                : tr('Dinle, sonra çalanı bul', 'Listen, then find it'),
            explain,
          );
    return JellyStage(
      key: const Key('rhythm_dictation_stage'),
      caps: answered
          ? '${_letter(_shown)} · ${shown.title}'
          : tr('Üç ritimden biri', 'One of three rhythms'),
      title: title,
      titleKey: answered ? const Key('rhythm_dictation_result') : null,
      titleRoom: [tr('Dinle, sonra çalanı bul', 'Listen, then find it')],
      text: text,
      textRoom: [explain],
      minScene: 144,
      scene: JellyScene(
        onsetsMs: shown.onsetsMs,
        lastBeatMs: shown.lastBeatMs,
        leadInMs: clapLeadInMs,
        bandHeight: 28,
        // The rhythm must not be readable before the answer: no beats, no
        // count, for the eye or a screen reader.
        hidden: !answered,
        mode: _playing != null
            ? JellyMode.listening
            : answered
            ? JellyMode.finished
            : JellyMode.idle,
        started: _started,
        passed: answered && _right,
        label: answered
            ? '${_letter(_shown)}. ${rhythmSpoken(shown)}'
            : tr('Ritim gizli', 'The rhythm is hidden'),
      ),
    );
  }
}

/// [r] in words for a screen reader: its waits in units of the shortest.
String rhythmSpoken(ClapRhythm r) {
  final gaps = [
    for (var i = 1; i < r.beats.length; i++) r.beats[i] - r.beats[i - 1],
  ];
  final unit = gaps.isEmpty ? 1.0 : gaps.reduce(math.min);
  final waits = [
    for (final g in gaps) (g / unit).toStringAsFixed(1).replaceAll('.0', ''),
  ].join(', ');
  return tr(
    '${r.beats.length} alkış, aralıklar: $waits',
    '${r.beats.length} claps, gaps: $waits',
  );
}

/// One answer: its letter and the rhythm as blocks. Once answered it plays
/// its own rhythm when tapped.
class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.letter,
    required this.rhythm,
    required this.right,
    required this.wrong,
    required this.sounding,
    required this.audible,
    required this.onTap,
  });
  final String letter;
  final ClapRhythm rhythm;
  final bool right, wrong, sounding, audible;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final mark = right
        ? TC.green
        : wrong
        ? TC.coral
        : null;
    final said = [
      letter,
      rhythmSpoken(rhythm),
      if (right) tr('çalan bu', 'this one played'),
      if (wrong) tr('senin cevabın', 'your answer'),
      if (audible) tr('dinlemek için dokun', 'tap to listen'),
    ].join('. ');
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      label: said,
      onTap: onTap,
      excludeSemantics: true,
      child: AppCard(
        lift: false,
        // The border is there from the start, so the cards keep their size
        // when the answer colours them.
        border: mark ?? (sounding ? TC.primary : TC.line),
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        onTap: onTap,
        child: Row(
          children: [
            _Badge(letter: letter, right: right, wrong: wrong),
            const SizedBox(width: 14),
            Expanded(child: RhythmBlocks(rhythm: rhythm)),
            const SizedBox(width: 10),
            // Its room is there before the answer: the blocks never resize.
            Opacity(
              opacity: audible ? 1 : 0,
              child: Icon(
                Ic.volume2,
                size: 18,
                color: sounding ? TC.primary : TC.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The option's letter, which stays readable once it is marked: the result
/// line names it.
class _Badge extends StatelessWidget {
  const _Badge({
    required this.letter,
    required this.right,
    required this.wrong,
  });
  final String letter;
  final bool right, wrong;

  @override
  Widget build(BuildContext context) {
    final marked = right || wrong;
    final fill = right
        ? TC.green
        : wrong
        ? TC.coral
        : TC.canvas;
    return SizedBox.square(
      dimension: 32,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              letter,
              textScaler: TextScaler.noScaling,
              style: TT.title.copyWith(
                color: marked ? TC.canvas : TC.body,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (marked)
            Positioned(
              right: -6,
              bottom: -6,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: TC.card,
                  shape: BoxShape.circle,
                  border: Border.all(color: fill, width: 1.5),
                ),
                child: Icon(right ? Ic.check : Ic.x, color: fill, size: 12),
              ),
            ),
        ],
      ),
    );
  }
}

/// A rhythm as a row of small jellies, one per clap; a jelly is as wide as
/// the wait until the next clap.
class RhythmBlocks extends StatelessWidget {
  const RhythmBlocks({super.key, required this.rhythm});
  final ClapRhythm rhythm;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 32,
    child: CustomPaint(
      size: Size.infinite,
      painter: _BlocksPainter(rhythm, TC.koro),
    ),
  );
}

class _BlocksPainter extends CustomPainter {
  _BlocksPainter(this.rhythm, this.color);
  final ClapRhythm rhythm;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ms = rhythm.onsetsMs;
    final total = ms.last + rhythm.lastBeatMs;
    double x(num at) => at / total * size.width;
    final still = JellyBody();
    for (var i = 0; i < ms.length; i++) {
      final end = i + 1 < ms.length ? ms[i + 1] : total;
      final shape = JellyShape(
        x(ms[i]) + 1.5,
        x(end) - 1.5,
        size.height,
        size.height,
        still,
        maxRadius: 11,
      );
      canvas.drawPath(shape.path, JellyInk.fill(color));
    }
  }

  @override
  bool shouldRepaint(_BlocksPainter old) =>
      old.rhythm != rhythm || old.color != color;
}
