import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../trainer/app/scope.dart';
import '../../trainer/domain/music.dart';
import '../../trainer/koro/melody_echo_levels.dart' show echoRange;
import '../../trainer/prepare/pattern_guide.dart';
import '../../trainer/ui/exercise_header.dart';
import '../../trainer/ui/jelly_stage.dart';
import '../../trainer/ui/kit.dart';
import '../../trainer/ui/screen_awake.dart';
import '../domain/choir.dart';
import '../domain/guided_blocks.dart';
import '../domain/part_lessons.dart';
import 'choir_stage.dart';

/// A part's own three exercises with sound (KORO-JOLE-01 J1): pick a part
/// and a step, the piano plays it in that part's octave, then the singer
/// sings it. The microphone stays off; nothing is measured, scored or
/// stored.
class PartLessonScreen extends StatefulWidget {
  const PartLessonScreen({
    super.key,
    required this.part,
    this.myPart,
    this.interruptions,
  });

  /// The lesson it opens on.
  final ChoirPart part;

  /// My part in the choir: only there does my measured range count.
  final ChoirPart? myPart;

  /// Test seam, as on the warm-ups.
  final Stream<void>? interruptions;

  @override
  State<PartLessonScreen> createState() => _PartLessonScreenState();
}

enum _Turn { ready, running, paused, done }

class _PartLessonScreenState extends State<PartLessonScreen>
    with
        WidgetsBindingObserver,
        SingleTickerProviderStateMixin,
        PatternGuide,
        SungRounds {
  late var _part = widget.part;

  /// The open step; null is the page with all of them.
  int? _index;
  var _turn = _Turn.ready;

  GuidedBlock get _block => partBlock(_part);
  List<PartExercise> get _exercises => partExercises(_part);

  @override
  Stream<void>? get guideInterruptions => widget.interruptions;

  (int, int) get _range => echoRange(
    _part == widget.myPart ? TrainerScope.read(context).store.koroRange : null,
    _part.voice,
  );

  @override
  void onGuideHalted() {
    if (_turn == _Turn.running) _pause();
  }

  void _pause() {
    takeRun();
    stopGuide();
    if (mounted) {
      setState(() {
        _turn = _Turn.paused;
        singing = false;
      });
    }
  }

  void _open(int? index) {
    takeRun();
    stopGuide();
    setState(() {
      guideFailed = false;
      _index = index;
      _turn = _Turn.ready;
      singing = false;
      keyIndex = 0;
      if (index != null) keys = partKeys(_exercises[index], _part, _range);
    });
  }

  Future<void> _start() async {
    final run = takeRun();
    setState(() {
      if (_turn != _Turn.paused) keyIndex = 0;
      _turn = _Turn.running;
      guideFailed = false;
    });
    final sung = await runKeys(run, _exercises[_index!].pattern);
    if (sung == null) return;
    if (!sung) return _pause();
    setState(() {
      _turn = _Turn.done;
      singing = false;
      keyIndex = 0;
    });
  }

  void _pick(ChoirPart part) {
    setState(() => _part = part);
    touchNote(easyRoot(_range));
  }

  @override
  Widget build(BuildContext context) {
    final index = _index;
    final block = _block;
    final name = _part.voice.title;
    return PopScope(
      canPop: index == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _open(null);
      },
      child: ScreenAwake(
        on: _turn == _Turn.running,
        child: Scaffold(
          backgroundColor: TC.canvas,
          body: SafeArea(
            child: Column(
              children: [
                ExerciseHeader(
                  category: index == null
                      ? tr('Partim', 'My part')
                      : '$name · ${index + 1} / ${block.steps.length}',
                  title: index == null
                      ? tr('Parti dersi', 'Part lesson')
                      : _exercises[index].pattern.title,
                  onBack: () =>
                      index == null ? Navigator.of(context).pop() : _open(null),
                  progress: index == null
                      ? null
                      : (index + (_turn == _Turn.done ? 1 : 0)) /
                            block.steps.length,
                  chips: index == null
                      ? [
                          ExerciseChip(
                            tr(
                              'Taslak · eğitimci onayı bekliyor',
                              'Draft · awaiting educator review',
                            ),
                            key: const Key('part_lesson_draft'),
                            warn: true,
                          ),
                          ExerciseChip(tr('Mikrofon kapalı', 'Microphone off')),
                        ]
                      : const [],
                ),
                Expanded(child: index == null ? _overview() : _step(index)),
                if (index != null) ...[
                  if (_turn != _Turn.done)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: StopNote(),
                    ),
                  _actions(index),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _overview() => StagePage(
    key: const Key('part_lesson_overview'),
    stage: JellyStage(
      caps: _part.voice.title,
      title: tr(_block.titleTr, _block.titleEn),
      text: tr(_block.introTr, _block.introEn),
      scene: PartScene(part: _part, onPart: _pick),
    ),
    below: [
      const SizedBox(height: 10),
      const StopNote(),
      const SizedBox(height: 10),
      for (final (i, e) in _exercises.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _StepRow(
            key: Key('part_step_${e.step.id}'),
            number: i + 1,
            title: e.pattern.title,
            onTap: () => _open(i),
          ),
        ),
    ],
  );

  Widget _step(int index) {
    final e = _exercises[index];
    final notation = TrainerScope.of(context).store.notation;
    final root = keys.isEmpty ? easyRoot(_range) : keys[keyIndex];
    // A slide is given only its first note, so that one is named.
    final heard = e.pattern.glide ? root + e.pattern.steps.first : root;
    final tone = tr(
      'Ton ${keyIndex + 1} / ${keys.length} · '
          '${PitchClass.name(heard, notation)}',
      'Key ${keyIndex + 1} of ${keys.length} · '
          '${PitchClass.name(heard, notation)}',
    );
    final (title, text) = switch (_turn) {
      _Turn.ready => (
        tr('Dinle, sonra söyle', 'Listen, then sing'),
        tr(
          'Piyano kalıbı çalar, sonra sıra sende.',
          'The piano plays the pattern, then it is your turn.',
        ),
      ),
      _Turn.paused =>
        guideFailed
            ? (
                tr('Ses durdu', 'The sound stopped'),
                tr('Hazır olunca devam et.', 'Carry on when you are ready.'),
              )
            : (tr('Duraklatıldı', 'Paused'), tone),
      _Turn.done => (
        tr('Bu adım bitti', 'This step is finished'),
        tr('Ölçüm yapılmadı.', 'Nothing was measured.'),
      ),
      _Turn.running when singing => (
        tr('Şimdi sen söyle', 'Now you sing'),
        e.pattern.glide
            ? tr('Halkayla birlikte kay', 'Slide with the ring')
            : tone,
      ),
      _Turn.running => (tr('Dinle', 'Listen'), tone),
    };
    return StagePage(
      key: Key('part_sung_${e.step.id}'),
      stage: JellyStage(
        titleKey: const Key('part_status'),
        title: title,
        text: text,
        scene: SungScene(
          pattern: e.pattern,
          mode: stairMode,
          seconds: guideSeconds,
          onTouch: touchFrom(e.pattern, root),
        ),
      ),
      below: [
        const SizedBox(height: 12),
        Text(e.pattern.how, textAlign: TextAlign.center, style: TT.body),
      ],
    );
  }

  Widget _actions(int index) {
    final last = index == _exercises.length - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Column(
        children: switch (_turn) {
          _Turn.ready || _Turn.paused => [
            BigButton(
              key: const Key('part_start'),
              label: _turn == _Turn.ready
                  ? tr('Başla', 'Start')
                  : tr('Devam et', 'Carry on'),
              icon: Ic.play,
              onPressed: () => unawaited(_start()),
            ),
          ],
          _Turn.running => [
            BigButton(
              key: const Key('part_pause'),
              label: tr('Duraklat', 'Pause'),
              icon: Ic.pause,
              onPressed: _pause,
            ),
          ],
          _Turn.done => [
            BigButton(
              key: const Key('part_next'),
              label: last
                  ? tr('Dersi bitir', 'Finish the lesson')
                  : tr('Sonraki adım', 'Next step'),
              onPressed: () =>
                  last ? Navigator.of(context).pop() : _open(index + 1),
            ),
            const SizedBox(height: 4),
            TextLink(
              tr('Bir daha', 'Once more'),
              key: const Key('part_again'),
              onTap: () => unawaited(_start()),
            ),
          ],
        },
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    super.key,
    required this.number,
    required this.title,
    required this.onTap,
  });
  final int number;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: TC.card,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Text('$number', style: TT.section.copyWith(color: TC.primary)),
              const SizedBox(width: 14),
              Expanded(child: Text(title, style: TT.section)),
              Icon(Ic.chevronRight, size: 20, color: TC.muted),
            ],
          ),
        ),
      ),
    ),
  );
}
