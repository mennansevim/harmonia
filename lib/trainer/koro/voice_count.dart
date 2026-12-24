import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../domain/trainers.dart';
import '../quiz/sound_scene.dart' show StageSound;
import '../ui/answer_tiles.dart';
import '../ui/exercise_header.dart';
import '../ui/exercise_page.dart';
import '../ui/jelly_stage.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';
import '../ui/note_scene.dart';
import '../ui/round_streak.dart';
import '../../domain/lang.dart';

/// Builds a close-voiced choir-like chord of [voices] notes (2–4) inside
/// SATB-friendly registers; notes are distinct and at least a 3rd apart.
List<int> choirVoicing(int voices, math.Random random) {
  const steps = [3, 4, 5, 7];
  final bass = 48 + random.nextInt(8);
  final notes = [bass];
  while (notes.length < voices) {
    notes.add(notes.last + steps[random.nextInt(steps.length)]);
  }
  return notes;
}

/// "How many voices?" — perception drill for 2/3/4-part listening. Uses
/// synthesized tones; it is not the recorded-piano repeat exercise.
class VoiceCountScreen extends StatefulWidget {
  const VoiceCountScreen({super.key, this.random, this.length = 10});
  final math.Random? random;
  final int length;
  @override
  State<VoiceCountScreen> createState() => _VoiceCountScreenState();
}

class _VoiceCountScreenState extends State<VoiceCountScreen> {
  late final math.Random _random = widget.random ?? math.Random();
  late final StageSound _sound = StageSound(TrainerScope.read(context).audio);
  final _page = ScrollController();
  int _index = 0;
  int _correct = 0;
  late int _answer;
  late List<int> _notes;
  int? _picked;
  bool _done = false;
  final RoundStreak _streak = RoundStreak();

  bool get _right => _picked == _answer;

  @override
  void initState() {
    super.initState();
    _ask();
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void dispose() {
    _sound.dispose();
    _page.dispose();
    super.dispose();
  }

  void _ask() {
    _answer = 2 + _random.nextInt(3);
    _notes = choirVoicing(_answer, _random);
    _picked = null;
  }

  void _play() {
    if (!mounted) return;
    _sound.play(SoundSpec([ToneEvent(0, 2.0, _notes)]), _index);
    if (_picked == null) showUnderStage(context, _page);
  }

  void _pick(int n) {
    if (_picked != null) return;
    setState(() {
      _picked = n;
      if (_right) _correct++;
      _streak.record(_right);
    });
    showStage(context, _page);
  }

  void _next() {
    if (_index == widget.length - 1) {
      TrainerScope.of(context).store
        ..recordSession()
        ..markVoiceDone();
      setState(() => _done = true);
      return;
    }
    setState(() {
      _index++;
      _ask();
    });
    _play();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return ExercisePage(
        tone: StageTone.distance,
        header: const SizedBox.shrink(),
        body: FitOrScroll(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🎼', style: TextStyle(fontSize: 60)),
                      const SizedBox(height: 10),
                      Text('$_correct / ${widget.length}', style: TT.h1),
                      const SizedBox(height: 6),
                      Builder(
                        builder: (context) {
                          final ratio = roundRatio(
                            right: _correct,
                            expected: widget.length,
                          );
                          final bar = TrainerScope.of(
                            context,
                          ).store.passPercent;
                          final pct = ratio == null ? 0 : ratioPercent(ratio);
                          return Text(
                            meetsPassBar(ratio, bar)
                                ? tr(
                                    '%$pct doğru · başarı ölçün %$bar: geçtin',
                                    '$pct% right · your bar $bar%: passed',
                                  )
                                : tr(
                                    '%$pct doğru · başarı ölçün %$bar: biraz daha',
                                    '$pct% right · your bar $bar%: a bit more',
                                  ),
                            key: const Key('voices_pass'),
                            textAlign: TextAlign.center,
                            style: TT.title,
                          );
                        },
                      ),
                      if (_streak.best >= RoundStreak.opensAt)
                        Text(
                          tr(
                            'En uzun serin: ${_streak.best} üst üste',
                            'Longest streak: ${_streak.best} in a row',
                          ),
                          style: TT.small,
                        ),
                      const SizedBox(height: 6),
                      Text(
                        tr(
                          'Ses sayısını doğru duydun. Çok sesli piyano kayıtları eklendiğinde her sesi tek tek tekrar etme çalışması açılacak.',
                          'You heard how many voices were playing. When multi-part piano recordings are added, an exercise to sing each part in turn will open.',
                        ),
                        textAlign: TextAlign.center,
                        style: TT.body,
                      ),
                    ],
                  ),
                ),
                BigButton(
                  label: tr('Bitti', 'Done'),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return ExercisePage(
      tone: StageTone.distance,
      header: ExerciseHeader(
        title: tr('Kaç ses', 'How many voices'),
        category: tr('Kulak eğitimi, çok seslilik', 'Ear training, parts'),
        progress: (_index + (_picked == null ? 0 : 1)) / widget.length,
        counter: '${_index + 1}/${widget.length}',
        trailing: _picked != null && _right && _streak.active
            ? PopIn(
                key: ValueKey('voices_streak_${_streak.count}'),
                child: StreakChip(
                  key: const Key('voices_streak'),
                  count: _streak.count,
                  // With large text the exercise's name needs the room.
                  percent: largeText(context)
                      ? null
                      : ratioPercent(_correct / (_index + 1)),
                ),
              )
            : null,
      ),
      // A Builder: words are measured with the text style in effect under
      // the Scaffold.
      body: Builder(
        builder: (context) => StagePage(
          controller: _page,
          stage: ListenableBuilder(
            listenable: _sound,
            builder: (context, _) => _stage(context),
          ),
          below: [const SizedBox(height: 10), _answers(context)],
        ),
      ),
      pinned: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
          child: ListenableBuilder(
            listenable: _sound,
            builder: (context, _) => _actions(),
          ),
        ),
      ],
    );
  }

  Widget _actions() {
    final playing = _sound.tag != null;
    if (_picked == null) {
      return BigButton(
        key: const Key('voices_listen'),
        label: playing
            ? tr('Çalıyor…', 'Playing…')
            : tr('Tekrar dinle', 'Listen again'),
        icon: Ic.volume2,
        color: TC.card,
        onPressed: playing ? null : _play,
      );
    }
    return Row(
      children: [
        ListenAgainButton(
          key: const Key('voices_listen'),
          label: tr('Yeniden dinle', 'Hear it again'),
          onPressed: playing ? null : _play,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: BigButton(
            key: const Key('voices_next'),
            label: _index == widget.length - 1
                ? tr('Sonucu gör', 'See the result')
                : tr('Sonraki', 'Next'),
            icon: Ic.arrowRight,
            onPressed: _next,
          ),
        ),
      ],
    );
  }

  /// One closed lantern until the answer, because their number is the
  /// answer; then one for each voice, at its pitch.
  Widget _stage(BuildContext context) {
    final question = tr('Kaç ses duyuyorsun?', 'How many voices do you hear?');
    final right = tr('Tam isabet!', 'Spot on!');
    String was(int n) => tr('Doğrusu $n ses', 'It was $n voices');
    final titles = [question, right, was(4)];
    final hold = !largeText(context);
    final answered = _picked != null;
    final ask = tr(
      'Aynı anda kaç ses çalıyor?',
      'How many notes are sounding at once?',
    );
    final count = tr(
      'Fenerleri say, yeniden dinle.',
      'Count the lanterns, then hear it again.',
    );
    final low = _notes.first, span = _notes.last - low;
    return JellyStage(
      title: !answered
          ? question
          : _right
          ? right
          : was(_answer),
      titleRoom: hold ? titles : const [],
      titleSize: stageTitleSize(context, titles),
      text: answered ? count : ask,
      textRoom: hold ? [ask, count] : const [],
      minScene: compactStage(context) ? 120 : 190,
      scene: NoteScene(
        object: NoteObject.lantern,
        count: 1,
        heights: answered
            ? [for (final n in _notes) 2 * (n - low) / span - 1]
            : null,
        onsets: [for (var i = 0; i < (answered ? _answer : 1); i++) 0],
        sound: _sound.started,
        mood: !answered
            ? NoteMood.waiting
            : _right
            ? NoteMood.right
            : NoteMood.played,
      ),
    );
  }

  Widget _answers(BuildContext context) => AnswerTiles(
    options: [
      for (final n in _counts)
        (label: tr('$n ses', '$n voices'), icon: null, shape: null),
    ],
    icons: false,
    compact: compactStage(context),
    motion: true,
    stateOf: (i) => _picked == null
        ? AnswerState.open
        : _counts[i] == _answer
        ? AnswerState.correct
        : _counts[i] == _picked
        ? AnswerState.wrong
        : AnswerState.closed,
    onTap: (i) => _pick(_counts[i]),
    keyOf: (i) => Key('voices_${_counts[i]}'),
  );

  static const _counts = [2, 3, 4];
}
