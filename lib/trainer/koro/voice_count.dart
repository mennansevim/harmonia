import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../domain/trainers.dart';
import '../quiz/quiz_view.dart';
import '../ui/kit.dart';
import '../ui/motion.dart';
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
  int _index = 0;
  int _correct = 0;
  late int _answer;
  late List<int> _notes;
  bool? _frame;
  int? _picked;
  bool _done = false;
  final RoundStreak _streak = RoundStreak();

  @override
  void initState() {
    super.initState();
    _next(play: false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  void _next({bool play = true}) {
    _answer = 2 + _random.nextInt(3);
    _notes = choirVoicing(_answer, _random);
    _frame = null;
    _picked = null;
    if (play) _play();
  }

  void _play() => TrainerScope.of(
    context,
  ).audio.play(SoundSpec([ToneEvent(0, 2.0, _notes)]));

  void _pick(int n) {
    if (_picked != null) return;
    final ok = n == _answer;
    setState(() {
      _picked = n;
      _frame = ok;
      if (ok) _correct++;
      _streak.record(ok);
    });
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      if (_index == widget.length - 1) {
        TrainerScope.of(context).store
          ..recordSession()
          ..markVoiceDone();
        setState(() => _done = true);
        return;
      }
      setState(() {
        _index++;
        _next();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = TrainerScope.of(context).audio;
    if (_done) {
      return Scaffold(
        backgroundColor: TC.canvas,
        body: SafeArea(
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
    return Scaffold(
      backgroundColor: TC.canvas,
      body: Builder(
        builder: (context) => SafeArea(
          child: FitOrScroll(
            child: Column(
              children: [
                TopBar(
                  title: tr('Ses / Çok seslilik', 'Voice / Parts'),
                  progress:
                      (_index + (_picked == null ? 0 : 1)) / widget.length,
                  progressColor: TC.koro,
                  counter: '${_index + 1} / ${widget.length}',
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: PageTitle(
                          tr(
                            'Kaç ses duyuyorsun?',
                            'How many voices do you hear?',
                          ),
                        ),
                      ),
                      // DESIGN-23b: compact streak pill beside the title.
                      if (_frame == true && _streak.active)
                        PopIn(
                          key: ValueKey('voices_streak_${_streak.count}'),
                          child: StreakChip(
                            key: const Key('voices_streak'),
                            count: _streak.count,
                            percent: ratioPercent(_correct / (_index + 1)),
                          ),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                ListenDisc(
                  color: TC.koro,
                  playing: audio.playing,
                  playLength: () => audio.playLength,
                  onTap: _picked == null ? _play : null,
                  celebrate: _frame == true,
                ),
                const Spacer(),
                Text(
                  _picked == null
                      ? tr(
                          'Aynı anda kaç ses çalıyor?',
                          'How many notes are sounding at once?',
                        )
                      : _frame == true
                      ? tr('Tam isabet!', 'Spot on!')
                      : tr('Doğrusu $_answer ses', 'It was $_answer voices'),
                  style: TT.title,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Row(
                    children: [
                      for (final n in const [2, 3, 4])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: AppCard(
                              lift: false,
                              key: Key('voices_$n'),
                              border: _picked == null
                                  ? TC.line
                                  : n == _answer
                                  ? TC.green
                                  : (n == _picked ? TC.red : TC.line),
                              onTap: _picked == null ? () => _pick(n) : null,
                              child: Column(
                                children: [
                                  Text('$n', style: TT.h1),
                                  Text(tr('ses', 'voices'), style: TT.small),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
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
