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
import '../../trainer/ui/kit.dart';
import '../../trainer/ui/screen_awake.dart';
import '../domain/choir.dart';
import '../domain/choir_warm_ups.dart';
import '../domain/guided_blocks.dart';
import 'sung_pattern_view.dart';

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
    with WidgetsBindingObserver, SingleTickerProviderStateMixin, PatternGuide {
  late final (int, int) _range;
  late final List<WarmUpStep> _steps;

  var _phase = _Phase.intro;
  var _paused = false;
  var _index = 0;
  var _skipped = 0;

  /// Grows whenever the flow is stopped or moved, so an older run that wakes
  /// up later does nothing.
  var _run = 0;

  /// The step's keys, and which one is on.
  List<int> _keys = const [];
  var _key = 0;
  var _singing = false;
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
    _run++;
    _clock?.cancel();
    stopGuide();
    if (mounted) setState(() => _paused = true);
  }

  /// Opens step [index] after a short "next: ..." page.
  Future<void> _goTo(int index) async {
    final run = ++_run;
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
      _key = 0;
      _page = 0;
      _singing = false;
      switch (_step) {
        case SungStep(:final pattern):
          _keys = sungKeys(pattern, _range);
        case TalkStep(:final block):
          _left = block.steps.first.seconds;
        case BreathStep():
      }
    });
    if (_phase == _Phase.finished) return;
    await restGuide(stepChangeSeconds);
    if (mounted && run == _run) await _runStep();
  }

  /// Runs the step from where it stands: the current key, or the time left.
  Future<void> _runStep() async {
    final run = ++_run;
    bool gone() => !mounted || run != _run;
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
        if (!gone()) await _goTo(_index + 1);
      case final SungStep s:
        while (_key < _keys.length) {
          final spec = sungKeySpec(_patternOf(s), _keys[_key]);
          setState(() => _singing = false);
          final end = await playGuide(
            spec,
            evenLevels: true,
            recordedPiano: true,
          );
          if (gone()) return;
          // No sound: wait for the singer rather than run through the keys.
          if (end != GuideEnd.completed) return _pause();
          setState(() => _singing = true);
          await singBack(spec);
          if (gone()) return;
          await restGuide(breathBetweenKeys);
          if (gone()) return;
          _key++;
        }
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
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

  Widget _intro() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        tr(
          'Bir kez başlat, adımlar kendiliğinden ilerlesin. Piyano kalıbı '
              'çalar, sonra sen söylersin; ton yarım ses yürür.',
          'Start once and the steps run on. The piano plays the pattern, '
              'then you sing it; the key moves by semitones.',
        ),
        style: TT.body,
      ),
      const SizedBox(height: 14),
      for (final (i, s) in _steps.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('${i + 1}. ${titleOf(s)}', style: TT.body),
        ),
      const SizedBox(height: 10),
      _stopNote(),
      const SizedBox(height: 16),
      BigButton(
        key: const Key('choir_warmup_start'),
        label: tr('Başla', 'Start'),
        onPressed: () => _goTo(0),
      ),
    ],
  );

  Widget _stopNote() => Text(
    tr(
      'Acı ya da zorlanma varsa dur. Kısıksan bugün söyleme.',
      'Stop if it hurts or feels forced. If you are hoarse, do not sing today.',
    ),
    key: const Key('choir_warmup_stop_note'),
    style: TT.small.copyWith(color: TC.warn),
  );

  Widget _change() => Column(
    key: const Key('choir_warmup_change'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 24),
      Text(tr('Sıradaki', 'Next'), style: TT.caps),
      const SizedBox(height: 6),
      Semantics(liveRegion: true, child: Text(titleOf(_step), style: TT.h1)),
      if (_step case SungStep(:final pattern)) ...[
        const SizedBox(height: 10),
        Text(pattern.how, style: TT.body),
      ],
    ],
  );

  Widget _talk(GuidedStep s) {
    final clock = '${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}';
    return Column(
      key: Key('choir_warmup_talk_${s.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr(s.titleTr, s.titleEn), style: TT.h1),
        const SizedBox(height: 10),
        Text(tr(s.howTr, s.howEn), style: TT.body),
        if (s.skipIfPain) ...[
          const SizedBox(height: 10),
          Text(
            tr(
              'Ağrın ya da bir sakatlığın varsa bu adımı atla.',
              'Skip this step if you have pain or an injury.',
            ),
            style: TT.small.copyWith(color: TC.warn),
          ),
        ],
        const SizedBox(height: 18),
        Center(
          child: Semantics(
            label: tr('Kalan süre $clock', 'Time left $clock'),
            excludeSemantics: true,
            child: Text(
              clock,
              style: TT.display.copyWith(
                fontSize: 40,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sung(SungPattern p) {
    final notation = TrainerScope.of(context).store.notation;
    final note = guidePlaying
        ? sungStepAt(p, guideElapsed.inMicroseconds / 1e6)
        : null;
    final status = _paused
        ? guideFailed
              ? tr(
                  'Ses durdu. Hazır olunca devam et.',
                  'The sound stopped. Carry on when you are ready.',
                )
              : tr('Duraklatıldı', 'Paused')
        : _singing
        ? tr('Şimdi sen söyle', 'Now you sing')
        : tr('Dinle', 'Listen');
    return Column(
      key: Key('choir_warmup_sung_${p.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          status,
          key: const Key('choir_warmup_status'),
          textAlign: TextAlign.center,
          style: TT.title.copyWith(color: _singing ? TC.primary : TC.ink),
        ),
        const SizedBox(height: 4),
        Text(
          tr(
            'Ton ${_key + 1} / ${_keys.length} · '
                '${PitchClass.name(_keys[_key], notation)}',
            'Key ${_key + 1} of ${_keys.length} · '
                '${PitchClass.name(_keys[_key], notation)}',
          ),
          textAlign: TextAlign.center,
          style: TT.small,
        ),
        const SizedBox(height: 12),
        SungPatternView(pattern: p, note: note),
        const SizedBox(height: 14),
        if (p.silentStep != null) ...[
          SilentNumberChoice(selected: p.silentStep, onChanged: _setSilent),
          const SizedBox(height: 12),
        ],
        Text(p.how, style: TT.body),
        if (p.easier.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(p.easier, style: TT.small),
        ],
        const SizedBox(height: 10),
        _stopNote(),
      ],
    );
  }

  Widget _finished() => Column(
    key: const Key('choir_warmup_finished'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(tr('Isınma bitti', 'Warm-up finished'), style: TT.h1),
      const SizedBox(height: 8),
      // No claim that the voice is warm: nothing was measured.
      Text(
        _skipped == 0
            ? tr(
                'Bütün adımlardan geçtin. Ölçüm yapılmadı.',
                'You went through every step. Nothing was measured.',
              )
            : tr(
                '$_skipped adımı atladın. Ölçüm yapılmadı.',
                'You skipped $_skipped steps. Nothing was measured.',
              ),
        style: TT.body,
      ),
      const SizedBox(height: 18),
      BigButton(
        key: const Key('choir_warmup_close'),
        label: tr('Kapat', 'Close'),
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}
