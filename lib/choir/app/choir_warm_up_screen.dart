import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../trainer/app/scope.dart';
import '../../trainer/domain/music.dart';
import '../../trainer/koro/melody_echo_levels.dart' show echoRange;
import '../../trainer/prepare/breath_screen.dart';
import '../../trainer/prepare/pattern_guide.dart';
import '../../trainer/prepare/sung_pattern.dart';
import '../../trainer/ui/exercise_header.dart';
import '../../trainer/ui/jelly_stage.dart';
import '../../trainer/ui/kit.dart';
import '../../trainer/ui/screen_awake.dart';
import '../domain/choir.dart';
import '../domain/choir_warm_ups.dart';
import '../domain/guided_blocks.dart';
import 'choir_stage.dart';
import 'sung_pattern_view.dart' show SilentNumberChoice;

/// A singer's warm-up that runs on by itself (KORO-REF-01 F1): the steps
/// follow each other on one screen, the piano plays each key and leaves
/// time to sing it back. The breath guide opens in its own unchanged screen
/// and the next step starts when it closes. The microphone stays off;
/// nothing is measured, scored or stored.
class ChoirWarmUpScreen extends StatefulWidget {
  const ChoirWarmUpScreen({
    super.key,
    required this.warmUp,
    this.part,
    this.interruptions,
  });
  final ChoirWarmUp warmUp;

  /// My part in the choir; a measured range goes before it.
  final ChoirPart? part;

  /// Test seam, as on the personal warm-up.
  final Stream<void>? interruptions;

  @override
  State<ChoirWarmUpScreen> createState() => _ChoirWarmUpScreenState();
}

enum _Phase { intro, change, step, finished }

class _ChoirWarmUpScreenState extends State<ChoirWarmUpScreen>
    with
        WidgetsBindingObserver,
        SingleTickerProviderStateMixin,
        PatternGuide,
        SungRounds {
  late final (int, int) _range;
  late final List<WarmUpStep> _steps;

  var _phase = _Phase.intro;
  var _paused = false;
  var _index = 0;
  var _skipped = 0;

  int? _silent = silentNumber.silentStep;

  /// The text step's page and clock.
  var _page = 0;
  var _left = 0;
  Timer? _clock;

  /// The breath screen is open over this one.
  var _breathOpen = false;

  WarmUpStep get _step => _steps[_index];

  @override
  Stream<void>? get guideInterruptions => widget.interruptions;

  @override
  void initState() {
    super.initState();
    final store = TrainerScope.read(context).store;
    _range = echoRange(store.koroRange, widget.part?.voice ?? store.part);
    _steps = [
      for (final s in widget.warmUp.steps)
        // A very narrow or very high range can leave no room for a pattern.
        if (s is! SungStep || sungKeys(s.pattern, _range).isNotEmpty) s,
    ];
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  void onGuideHalted() {
    if (_breathOpen) return;
    if (_phase == _Phase.step || _phase == _Phase.change) _pause();
  }

  SungPattern _patternOf(SungStep s) => s.pattern.silentStep == null
      ? s.pattern
      : s.pattern.withSilentStep(_silent!);

  void _pause() {
    takeRun();
    _clock?.cancel();
    stopGuide();
    if (!mounted) return;
    setState(() {
      _paused = true;
      singing = false;
    });
  }

  /// Opens step [index] after a short "next: ..." page.
  Future<void> _goTo(int index) async {
    final run = takeRun();
    _clock?.cancel();
    stopGuide();
    setState(() {
      guideFailed = false;
      _paused = false;
      if (index >= _steps.length) {
        _phase = _Phase.finished;
        return;
      }
      _index = index;
      _phase = _Phase.change;
      keyIndex = 0;
      _page = 0;
      singing = false;
      switch (_step) {
        case SungStep(:final pattern):
          keys = sungKeys(pattern, _range);
        case TalkStep(:final block):
          _left = block.steps.first.seconds;
        case BreathStep():
      }
    });
    if (_phase == _Phase.finished) return;
    await restGuide(stepChangeSeconds);
    if (isCurrent(run)) await _runStep();
  }

  /// Runs the step from where it stands: the current key, or the time left.
  Future<void> _runStep() async {
    final run = takeRun();
    setState(() {
      _phase = _Phase.step;
      _paused = false;
      guideFailed = false;
    });
    switch (_step) {
      case TalkStep(:final block):
        _runClock(block);
      case BreathStep(:final seconds):
        _breathOpen = true;
        await Navigator.of(context).push(
          MaterialPageRoute<Object?>(
            builder: (_) => BreathScreen(
              totalSeconds: seconds,
              stepLabel: _label,
              // The next step is the warm-up's, not an ear lesson.
              lessonNext: false,
            ),
          ),
        );
        _breathOpen = false;
        if (isCurrent(run)) await _goTo(_index + 1);
      case final SungStep s:
        final sung = await runKeys(run, _patternOf(s));
        if (sung == null) return;
        // No sound: wait for the singer rather than run on in silence.
        if (!sung) return _pause();
        await _goTo(_index + 1);
    }
  }

  void _runClock(GuidedBlock block) {
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left > 1) return setState(() => _left--);
      if (_page + 1 < block.steps.length) {
        return setState(() {
          _page++;
          _left = block.steps[_page].seconds;
        });
      }
      unawaited(_goTo(_index + 1));
    });
  }

  void _skip() {
    _skipped++;
    unawaited(_goTo(_index + 1));
  }

  void _setSilent(int step) {
    _silent = step;
    if (_paused || _phase != _Phase.step) return setState(() {});
    stopGuide();
    unawaited(_runStep());
  }

  String get _label => tr(
    'ISINMA ${_index + 1} / ${_steps.length}',
    'WARM-UP ${_index + 1} / ${_steps.length}',
  );

  static String titleOf(WarmUpStep s) => switch (s) {
    TalkStep(:final block) => tr(block.titleTr, block.titleEn),
    BreathStep() => tr('Nefes', 'Breath'),
    SungStep(:final pattern) => pattern.title,
  };

  @override
  Widget build(BuildContext context) {
    final running = _phase == _Phase.change || _phase == _Phase.step;
    return ScreenAwake(
      on: running && !_paused,
      child: Scaffold(
        backgroundColor: TC.canvas,
        body: SafeArea(
          child: Column(
            children: [
              ExerciseHeader(
                category: running ? _label : tr('SESLİ ISINMA', 'SUNG WARM-UP'),
                title: running
                    ? titleOf(_step)
                    : tr(
                        '${widget.warmUp.minutes} dakikalık ısınma',
                        '${widget.warmUp.minutes}-minute warm-up',
                      ),
                onBack: () => Navigator.of(context).pop(),
                progress: _phase == _Phase.finished
                    ? 1
                    : running
                    ? _index / _steps.length
                    : 0,
                chips: _phase == _Phase.intro
                    ? [
                        ExerciseChip(
                          tr(
                            'Taslak · eğitimci onayı bekliyor',
                            'Draft · awaiting educator review',
                          ),
                          key: const Key('choir_warmup_draft'),
                          warn: true,
                        ),
                        ExerciseChip(tr('Mikrofon kapalı', 'Microphone off')),
                      ]
                    : const [],
              ),
              Expanded(
                child: switch (_phase) {
                  _Phase.intro => _intro(),
                  _Phase.change => _change(),
                  _Phase.step => switch (_step) {
                    TalkStep(:final block) => _talk(block.steps[_page]),
                    BreathStep() => const SizedBox.shrink(),
                    final SungStep s => _sung(_patternOf(s)),
                  },
                  _Phase.finished => _finished(),
                },
              ),
              if (_phase == _Phase.step && _step is SungStep)
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: StopNote(key: Key('choir_warmup_stop_note')),
                ),
              if (!running)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: _phase == _Phase.intro
                      ? BigButton(
                          key: const Key('choir_warmup_start'),
                          label: tr('Başla', 'Start'),
                          icon: Ic.play,
                          onPressed: () => _goTo(0),
                        )
                      : BigButton(
                          key: const Key('choir_warmup_close'),
                          label: tr('Kapat', 'Close'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                ),
              if (running)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Column(
                    children: [
                      _paused
                          ? BigButton(
                              key: const Key('choir_warmup_resume'),
                              label: tr('Devam et', 'Carry on'),
                              icon: Ic.play,
                              onPressed: _runStep,
                            )
                          : BigButton(
                              key: const Key('choir_warmup_pause'),
                              label: tr('Duraklat', 'Pause'),
                              icon: Ic.pause,
                              onPressed: _pause,
                            ),
                      const SizedBox(height: 6),
                      TextLink(
                        tr('Bu adımı atla', 'Skip this step'),
                        key: const Key('choir_warmup_skip'),
                        onTap: _skip,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shown on the pages where nothing is played yet.
  SungPattern get _sample => fiveNotes;

  /// A jelly touched outside a step sounds from the middle of the voice.
  ValueChanged<int> _touchSample(SungPattern p) {
    final roots = sungKeys(p, _range);
    return (i) {
      if (roots.isNotEmpty) touchNote(roots.first + p.steps[i]);
    };
  }

  Widget _intro() => StagePage(
    key: const Key('choir_warmup_intro'),
    stage: JellyStage(
      title: tr('Bir kez başlat', 'Start once'),
      text: tr(
        'Adımlar kendiliğinden ilerler. Piyano çalar, sonra sen söylersin.',
        'The steps run on by themselves. The piano plays, then you sing.',
      ),
      scene: SungScene(pattern: _sample, onTouch: _touchSample(_sample)),
    ),
    below: [
      const SizedBox(height: 12),
      const StopNote(key: Key('choir_warmup_stop_note')),
      const SizedBox(height: 8),
      Text(
        [for (final s in _steps) titleOf(s)].join(' · '),
        textAlign: TextAlign.center,
        style: TT.body,
      ),
    ],
  );

  Widget _change() => StagePage(
    key: const Key('choir_warmup_change'),
    stage: JellyStage(
      caps: tr('Sıradaki', 'Next'),
      title: titleOf(_step),
      text: switch (_step) {
        SungStep(:final pattern) => pattern.how,
        _ => null,
      },
      scene: switch (_step) {
        final SungStep s => SungScene(pattern: _patternOf(s)),
        TalkStep(:final block) => MimeScene(
          stepId: block.steps.first.id,
          left: _left,
          total: _left,
          running: false,
        ),
        BreathStep(:final seconds) => MimeScene(
          stepId: 'breath',
          left: seconds,
          total: seconds,
          running: false,
        ),
      },
    ),
  );

  Widget _talk(GuidedStep s) => StagePage(
    key: Key('choir_warmup_talk_${s.id}'),
    stage: JellyStage(
      title: tr(s.titleTr, s.titleEn),
      text: tr(s.howTr, s.howEn),
      scene: MimeScene(
        stepId: s.id,
        left: _left,
        total: s.seconds,
        running: !_paused,
      ),
    ),
    below: [
      if (s.skipIfPain) ...[
        const SizedBox(height: 10),
        Text(
          tr(
            'Ağrın ya da bir sakatlığın varsa bu adımı atla.',
            'Skip this step if you have pain or an injury.',
          ),
          textAlign: TextAlign.center,
          style: TT.small.copyWith(color: TC.warn),
        ),
      ],
    ],
  );

  Widget _sung(SungPattern p) {
    final notation = TrainerScope.of(context).store.notation;
    final root = keys[keyIndex];
    final status = _paused
        ? guideFailed
              ? tr(
                  'Ses durdu. Hazır olunca devam et.',
                  'The sound stopped. Carry on when you are ready.',
                )
              : tr('Duraklatıldı', 'Paused')
        : singing
        ? tr('Şimdi sen söyle', 'Now you sing')
        : tr('Dinle', 'Listen');
    return StagePage(
      key: Key('choir_warmup_sung_${p.id}'),
      stage: JellyStage(
        titleKey: const Key('choir_warmup_status'),
        title: status,
        text: tr(
          'Ton ${keyIndex + 1} / ${keys.length} · '
              '${PitchClass.name(root, notation)}',
          'Key ${keyIndex + 1} of ${keys.length} · '
              '${PitchClass.name(root, notation)}',
        ),
        scene: SungScene(
          pattern: p,
          mode: stairMode,
          seconds: guideSeconds,
          onTouch: touchFrom(p, root),
        ),
      ),
      below: [
        const SizedBox(height: 12),
        if (p.silentStep != null) ...[
          SilentNumberChoice(selected: p.silentStep, onChanged: _setSilent),
          const SizedBox(height: 8),
        ],
        Text(
          p.easier.isEmpty ? p.how : p.easier,
          textAlign: TextAlign.center,
          style: TT.body,
        ),
      ],
    );
  }

  Widget _finished() => StagePage(
    key: const Key('choir_warmup_finished'),
    stage: JellyStage(
      title: tr('Isınma bitti', 'Warm-up finished'),
      // No claim that the voice is warm: nothing was measured.
      text: _skipped == 0
          ? tr(
              'Bütün adımlardan geçtin. Ölçüm yapılmadı.',
              'You went through every step. Nothing was measured.',
            )
          : tr(
              '$_skipped adımı atladın. Ölçüm yapılmadı.',
              'You skipped $_skipped steps. Nothing was measured.',
            ),
      scene: SungScene(pattern: _sample, onTouch: _touchSample(_sample)),
    ),
  );
}
