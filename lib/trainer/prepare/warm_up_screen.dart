import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../audio/trainer_audio.dart';
import '../domain/trainers.dart';
import '../koro/melody_echo_levels.dart' show echoRange;
import '../ui/exercise_header.dart';
import '../ui/kit.dart';
import '../ui/thinking_orb.dart';

/// One guided warm-up pattern: a short note shape sung on a syllable, then
/// moved up a semitone for each repeat.
class WarmUpPattern {
  const WarmUpPattern({
    required this.id,
    required this.titleTr,
    required this.titleEn,
    required this.howTr,
    required this.howEn,
    required this.steps,
    this.noteSeconds = 0.55,
    this.repeats = 3,
  });
  final String id;
  final String titleTr, titleEn, howTr, howEn;

  /// Semitones above the starting note, in order.
  final List<int> steps;
  final double noteSeconds;
  final int repeats;

  String get title => tr(titleTr, titleEn);
  String get how => tr(howTr, howEn);
  int get span => steps.reduce((a, b) => a > b ? a : b);
}

/// Draft warm-up set (developer proposal; EDU-01 educator review pending).
/// Common gentle shapes only: no range-stretching, no technique diagnosis.
const warmUpPatterns = [
  WarmUpPattern(
    id: 'hum-down',
    titleTr: 'Mırıldanma',
    titleEn: 'Humming',
    howTr:
        'Dudaklar kapalı, "mmm" diye yukarıdan aşağı in. Rahat bir sesle, '
        'bağırmadan.',
    howEn:
        'Lips closed, hum "mmm" from the top note down. Easy volume, no '
        'pushing.',
    steps: [7, 5, 4, 2, 0],
  ),
  WarmUpPattern(
    id: 'lip-trill',
    titleTr: 'Dudak titretme',
    titleEn: 'Lip trill',
    howTr:
        'Dudakları gevşek bırakıp "brrr" diye titret; çıkıp geri in. Zor '
        'gelirse "vvv" de olur.',
    howEn:
        'Let your lips flutter on "brrr", up and back down. If it is hard, '
        '"vvv" works too.',
    steps: [0, 4, 7, 4, 0],
  ),
  WarmUpPattern(
    id: 'five-note',
    titleTr: 'Beş nota "mi-a"',
    titleEn: 'Five notes on "mee-ah"',
    howTr: '"Mi" ile çık, "a" ile in. Çene serbest, ağız rahat açık.',
    howEn: 'Go up on "mee", come down on "ah". Loose jaw, mouth easily open.',
    steps: [0, 2, 4, 5, 7, 5, 4, 2, 0],
    noteSeconds: 0.45,
  ),
];

/// Gap between notes and between repeats, in seconds.
const _noteGap = 0.08, _repeatGap = 1.2;

/// How many rising repeats fit inside [range] with two semitones spare at
/// each edge: at most [WarmUpPattern.repeats], at least one.
int warmUpRepeats(WarmUpPattern p, (int, int) range) {
  final (low, high) = range;
  final room = (high - 2) - (low + 2) - p.span + 1;
  return room.clamp(1, p.repeats);
}

/// First note of a pattern in the learner's practice range: two semitones
/// above the bottom when every repeat fits, else centred so a narrow range
/// is shared evenly above and below.
int warmUpStart(WarmUpPattern p, (int, int) range) {
  final (low, high) = range;
  final repeats = warmUpRepeats(p, range);
  final top = high - 2 - p.span - (repeats - 1);
  final start = low + 2;
  return start <= top
      ? start
      : ((low + high) / 2 - (p.span + repeats - 1) / 2).round();
}

/// The whole guided pattern: each repeat a semitone higher than the last.
SoundSpec warmUpSpec(WarmUpPattern p, int startMidi, {int? repeats}) {
  final events = <ToneEvent>[];
  var t = 0.0;
  for (var r = 0; r < (repeats ?? p.repeats); r++) {
    for (final s in p.steps) {
      events.add(ToneEvent(t, p.noteSeconds, [startMidi + r + s]));
      t += p.noteSeconds + _noteGap;
    }
    t += _repeatGap;
  }
  return SoundSpec(events);
}

/// Guided vocal warm-up: plays each pattern in the learner's own range for
/// them to sing along. The microphone stays off; nothing is measured, scored
/// or stored. Draft content until an educator reviews it.
class WarmUpScreen extends StatefulWidget {
  const WarmUpScreen({super.key});

  @override
  State<WarmUpScreen> createState() => _WarmUpScreenState();
}

class _WarmUpScreenState extends State<WarmUpScreen>
    with WidgetsBindingObserver {
  TrainerAudio? _audio;
  String? _playing;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        state != AppLifecycleState.inactive) {
      _stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Never leave guide tones sounding into a screen that opens the mic.
    final audio = _audio;
    if (audio != null) unawaited(audio.stop());
    super.dispose();
  }

  void _stop() {
    final audio = _audio;
    if (audio != null) unawaited(audio.stop());
    if (mounted) setState(() => _playing = null);
  }

  void _play(WarmUpPattern p) {
    final scope = TrainerScope.read(context);
    final audio = _audio = scope.audio;
    final range = echoRange(scope.store.koroRange, scope.store.part);
    final spec = warmUpSpec(
      p,
      warmUpStart(p, range),
      repeats: warmUpRepeats(p, range),
    );
    setState(() => _playing = p.id);
    unawaited(audio.play(spec));
    Timer(Duration(milliseconds: (spec.durationSeconds * 1000).round()), () {
      if (mounted && _playing == p.id) setState(() => _playing = null);
    });
  }

  void _showInfo() {
    // A modal must never leave guide tones playing behind instructions.
    _stop();
    unawaited(
      showExerciseInfoSheet(
        context,
        title: tr('Bu egzersiz hakkında', 'About this exercise'),
        paragraphs: [
          tr(
            'Taslak içerik: kalıplar ve söyleme yönergeleri eğitimci onayı bekliyor.',
            'Draft content: the patterns and singing instructions await educator approval.',
          ),
          tr(
            'Notalar senin çalışma aralığında çalınır. Birlikte söyle; her tekrar yarım ses yukarıdan başlar.',
            'The notes play in your practice range. Sing along; each repeat starts a semitone higher.',
          ),
          tr(
            'Mikrofon kapalıdır; kayıt, ölçüm, puan, XP veya ustalık üretmez.',
            'The microphone is off; this creates no recording, measurement, score, XP, or mastery.',
          ),
          tr(
            'Zorlanma, ağrı ya da kısıklık hissedersen dur. Bu bir tıbbi değerlendirme değildir.',
            'Stop if you feel strain, pain, or hoarseness. This is not a medical assessment.',
          ),
        ],
      ),
    );
  }

  void _leave() {
    _stop();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TC.canvas,
    body: SafeArea(
      child: Column(
        children: [
          ExerciseHeader(
            category: tr('Hazırla · Ses', 'Prepare · Voice'),
            title: tr('Ses ısınması', 'Vocal warm-up'),
            onBack: _leave,
            onInfo: _showInfo,
            chips: [
              ExerciseChip(
                tr('Taslak, ölçüm yok', 'Draft, not measured'),
                key: const Key('warmup_draft_label'),
                warn: true,
              ),
              ExerciseChip(tr('Mikrofon kapalı', 'Microphone off')),
              ExerciseChip(
                tr(
                  '${warmUpPatterns.length} kalıp',
                  '${warmUpPatterns.length} patterns',
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
              children: [
                for (final p in warmUpPatterns) ...[
                  AppCard(
                    key: Key('warmup_${p.id}'),
                    radius: 24,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.title, style: TT.title),
                        const SizedBox(height: 4),
                        Text(p.how, style: TT.small),
                        const SizedBox(height: 12),
                        _playing == p.id
                            ? Row(
                                children: [
                                  OutlinedButton.icon(
                                    key: Key('warmup_stop_${p.id}'),
                                    onPressed: _stop,
                                    icon: const Icon(Ic.circleStop),
                                    label: Text(tr('Durdur', 'Stop')),
                                  ),
                                  const SizedBox(width: 12),
                                  ThinkingOrb(
                                    key: const Key('warmup_orb'),
                                    design: OrbDesign.breathing,
                                    size: 36,
                                    color: TC.primary,
                                  ),
                                ],
                              )
                            : OutlinedButton.icon(
                                key: Key('warmup_play_${p.id}'),
                                onPressed: () => _play(p),
                                icon: const Icon(Ic.play),
                                label: Text(
                                  tr('Çal ve söyle', 'Play and sing'),
                                ),
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  tr(
                    'Rahat söyle; zorlanma, ağrı ya da kısıklık hissedersen dur.',
                    'Sing easily; stop if you feel strain, pain, or hoarseness.',
                  ),
                  key: const Key('warmup_disclaimer'),
                  textAlign: TextAlign.center,
                  style: TT.small,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
