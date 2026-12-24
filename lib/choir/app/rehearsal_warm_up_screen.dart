import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../trainer/app/scope.dart';
import '../../trainer/domain/music.dart';
import '../../trainer/prepare/pattern_guide.dart';
import '../../trainer/prepare/stair_scene.dart';
import '../../trainer/prepare/sung_pattern.dart';
import '../../trainer/prepare/voice_scene.dart';
import '../../trainer/ui/exercise_header.dart';
import '../../trainer/ui/exercise_page.dart';
import '../../trainer/ui/jelly_stage.dart';
import '../../trainer/ui/kit.dart';
import '../../trainer/ui/result_stage.dart';
import '../../trainer/ui/screen_awake.dart';
import '../domain/choir_warm_ups.dart';
import '../domain/guided_blocks.dart';
import 'sung_pattern_view.dart';

/// The conductor's warm-up in rehearsal (KORO-REF-01 F1): the phone stands
/// on the piano, the starting note is readable from afar, and the conductor
/// moves the key. By default nothing goes on by itself. With the sound off
/// the conductor plays and only follows the order here. No microphone,
/// nothing measured or stored.
class RehearsalWarmUpScreen extends StatefulWidget {
  const RehearsalWarmUpScreen({super.key, this.interruptions});

  /// Test seam, as on the personal warm-up.
  final Stream<void>? interruptions;

  @override
  State<RehearsalWarmUpScreen> createState() => _RehearsalWarmUpScreenState();
}

class _RehearsalWarmUpScreenState extends State<RehearsalWarmUpScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin, PatternGuide {
  final _steps = rehearsalWarmUp.steps;
  var _index = 0;

  /// The starting note, in the women's octave.
  var _root = rehearsalRoots.$1;

  /// The highest starting note the keys walk to by themselves.
  var _top = rehearsalRoots.$2;
  var _men = false;
  var _sound = true;
  var _auto = false;
  var _short = false;
  int? _silent = silentNumber.silentStep;

  /// Keys gone through on this step: the focus line changes with each.
  var _rounds = 0;
  var _played = false;
  var _singing = false;

  /// An automatic walk is under way (its pauses included).
  var _walking = false;
  var _run = 0;

  bool get _finished => _index >= _steps.length;
  int get _sounding => _men ? _root - 12 : _root;

  @override
  Stream<void>? get guideInterruptions => widget.interruptions;

  @override
  void onGuideHalted() => _halt();

  SungPattern _patternOf(SungStep s) => s.pattern == fiveNotes && _short
      ? fiveNotesShort
      : s.pattern.silentStep == null
      ? s.pattern
      : s.pattern.withSilentStep(_silent!);

  void _halt() {
    _run++;
    stopGuide();
    if (mounted) {
      setState(() {
        _walking = false;
        _singing = false;
      });
    }
  }

  void _goTo(int index) {
    _halt();
    setState(() {
      _index = index;
      _root = rehearsalRoots.$1;
      _rounds = 0;
      _played = false;
      guideFailed = false;
    });
  }

  bool _fits(SungPattern p, int root) =>
      rootRecorded(p, root) && rootRecorded(p, root - 12);

  void _shift(SungPattern p, int by) {
    if (!_fits(p, _root + by)) return;
    _halt();
    setState(() {
      _root += by;
      _rounds++;
    });
    if (_sound) unawaited(_play(p));
  }

  /// Plays the key; with [_auto] leaves time to sing it, then goes up by
  /// semitones to [_top] and stops there.
  Future<void> _play(SungPattern p) async {
    final run = ++_run;
    bool gone() => !mounted || run != _run;
    setState(() => _walking = _auto);
    while (true) {
      final spec = sungKeySpec(p, _sounding);
      setState(() => _singing = false);
      final end = await playGuide(spec, evenLevels: true, recordedPiano: true);
      if (gone()) return;
      if (end != GuideEnd.completed) return _halt();
      setState(() => _played = true);
      if (!_auto) return;
      setState(() => _singing = true);
      await singBack(spec);
      if (gone()) return;
      await restGuide(breathBetweenKeys);
      if (gone()) return;
      if (_root >= _top || !_fits(p, _root + 1)) return _halt();
      setState(() {
        _root++;
        _rounds++;
      });
    }
  }

  /// A setting that changes what is heard stops the sound; the conductor
  /// starts it again.
  void _set(VoidCallback change) {
    _halt();
    setState(change);
  }

  @override
  Widget build(BuildContext context) => ScreenAwake(
    on: !_finished,
    child: ExercisePage(
      tone: StageTone.voice,
      header: ExerciseHeader(
        category: _finished
            ? null
            : tr(
                'Isınma ${_index + 1} / ${_steps.length}',
                'Warm-up ${_index + 1} / ${_steps.length}',
              ),
        title: _finished
            ? tr('Prova ısınması', 'Rehearsal warm-up')
            : switch (_steps[_index]) {
                TalkStep(:final block) => tr(block.titleTr, block.titleEn),
                BreathStep() => tr('Nefes', 'Breath'),
                final SungStep s => _patternOf(s).title,
              },
        onBack: () => Navigator.of(context).pop(),
        progress: _index / _steps.length,
        chips: _index == 0
            ? [
                ExerciseChip(
                  tr(
                    'Taslak · eğitimci onayı bekliyor',
                    'Draft · awaiting educator review',
                  ),
                  key: const Key('rehearsal_warmup_draft'),
                  warn: true,
                ),
              ]
            : const [],
      ),
      body: _finished
          ? StagePage(
              stage: JellyStage(
                title: tr('Isınma bitti', 'Warm-up finished'),
                text: tr(
                  'Sıranın sonuna geldiniz. Ölçüm yapılmadı.',
                  'You reached the end of the order. Nothing was '
                      'measured.',
                ),
                textKey: const Key('rehearsal_warmup_finished'),
                scene: const VoiceScene(mood: VoiceMood.rest),
              ),
            )
          : switch (_steps[_index]) {
              TalkStep(:final block) => _talk(block),
              BreathStep() => const SizedBox.shrink(),
              final SungStep s => _sung(_patternOf(s)),
            },
      pinned: [
        StageActions([
          _finished
              ? BigButton(
                  key: const Key('rehearsal_warmup_close'),
                  label: tr('Kapat', 'Close'),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : BigButton(
                  key: const Key('rehearsal_warmup_next'),
                  label: _index + 1 == _steps.length
                      ? tr('Bitir', 'Finish')
                      : tr('Sıradaki', 'Next'),
                  icon: Ic.skipForward,
                  onPressed: () => _goTo(_index + 1),
                ),
        ]),
      ],
    ),
  );

  Widget _talk(GuidedBlock block) => ResultBody(
    key: Key('rehearsal_talk_${block.id}'),
    stage: ResultStage(
      title: tr('Koroyla birlikte', 'Together with the choir'),
      text: [for (final s in block.steps) tr(s.titleTr, s.titleEn)].join(' · '),
      scene: const VoiceScene(mood: VoiceMood.rest),
    ),
    below: [
      const SizedBox(height: 14),
      for (final (i, s) in block.steps.indexed) ...[
        Text('${i + 1}. ${tr(s.titleTr, s.titleEn)}', style: TT.title),
        const SizedBox(height: 4),
        Text(tr(s.howTr, s.howEn), style: TT.body),
        const SizedBox(height: 14),
      ],
      if (block.steps.any((s) => s.skipIfPain))
        Text(
          tr(
            'Ağrısı ya da sakatlığı olan bu adımı atlasın.',
            'Anyone with pain or an injury should skip this step.',
          ),
          style: TT.small.copyWith(color: TC.warn),
        ),
    ],
  );

  static List<String> get _statuses => [
    tr('Ses durdu. Yeniden çal.', 'The sound stopped. Play it again.'),
    tr('Şimdi koro', 'Now the choir'),
    tr('Piyano çalıyor', 'The piano is playing'),
    tr(
      'Kadın ve erkek aynı kalıp, bir oktav arayla',
      'Women and men, same pattern, an octave apart',
    ),
  ];

  Widget _sung(SungPattern p) {
    final notation = TrainerScope.of(context).store.notation;
    final busy = guidePlaying || _walking;
    final (focusTr, focusEn) = p.focus[_rounds % p.focus.length];
    final status =
        _statuses[guideFailed
            ? 0
            : _singing
            ? 1
            : guidePlaying
            ? 2
            : 3];
    Widget pill(String id, String label, VoidCallback? onTap, IconData icon) =>
        Expanded(
          child: SizedBox(
            height: 64,
            child: BandPill(
              key: Key('rehearsal_$id'),
              label: label,
              icon: icon,
              onTap: onTap,
            ),
          ),
        );
    VoidCallback? shift(int by) =>
        _fits(p, _root + by) ? () => _shift(p, by) : null;
    return ResultBody(
      key: Key('rehearsal_sung_${p.id}'),
      stage: JellyStage(
        fill: false,
        title: status,
        titleKey: const Key('rehearsal_status'),
        titleSize: 17,
        titleRoom: heldWords(context, _statuses),
        // The starting note, readable from the piano across the room.
        details: SizedBox(
          height: 108,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              PitchClass.name(_root, notation),
              key: const Key('rehearsal_root'),
              style: TT.display.copyWith(
                color: Colors.white,
                fontSize: 104,
                height: 1,
              ),
            ),
          ),
        ),
        minScene: 170,
        scene: SungScene(
          pattern: p,
          mode: _singing
              ? StairMode.sing
              : guidePlaying
              ? StairMode.listen
              : StairMode.idle,
          seconds: guideSeconds,
        ),
        // Three side by side: very large text would be cut inside them.
        band: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Row(
            children: [
              pill('down', tr('½ pes', '½ down'), shift(-1), Ic.minus),
              const SizedBox(width: 8),
              if (_sound) ...[
                pill(
                  'play',
                  busy
                      ? tr('Durdur', 'Stop')
                      : _played
                      ? tr('Tekrar', 'Again')
                      : tr('Çal', 'Play'),
                  busy ? _halt : () => _play(p),
                  busy ? Ic.pause : Ic.play,
                ),
                const SizedBox(width: 8),
              ],
              pill('up', tr('½ tiz', '½ up'), shift(1), Ic.plus),
            ],
          ),
        ),
      ),
      below: [
        const SizedBox(height: 14),
        Text(
          tr('Odak: $focusTr', 'Focus: $focusEn'),
          key: const Key('rehearsal_focus'),
          style: TT.title,
        ),
        const SizedBox(height: 12),
        if (p.silentStep != null) ...[
          SilentNumberChoice(
            selected: p.silentStep,
            onChanged: (s) => _set(() => _silent = s),
          ),
          const SizedBox(height: 12),
        ],
        Text(p.how, style: TT.body),
        if (p.easier.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(p.easier, style: TT.small),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (p.id == fiveNotes.id || p.id == fiveNotesShort.id)
              OptionChip(
                key: const Key('rehearsal_short'),
                label: tr('Kesik söyle', 'Sing it short'),
                selected: _short,
                onTap: () => _set(() => _short = !_short),
              ),
            OptionChip(
              key: const Key('rehearsal_sound_off'),
              label: tr('Ses kapalı, ben çalarım', 'Sound off, I play'),
              selected: !_sound,
              onTap: () => _set(() => _sound = !_sound),
            ),
            if (_sound) ...[
              OptionChip(
                key: const Key('rehearsal_men'),
                label: tr('Erkek oktavından çal', 'Play the men\'s octave'),
                selected: _men,
                onTap: () => _set(() => _men = !_men),
              ),
              OptionChip(
                key: const Key('rehearsal_auto'),
                label: tr('Ton kendiliğinden yürüsün', 'Move the key itself'),
                selected: _auto,
                onTap: () => _set(() => _auto = !_auto),
              ),
            ],
          ],
        ),
        if (_sound && _auto) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  tr(
                    'En tiz başlangıç: ${PitchClass.name(_top, notation)}',
                    'Highest start: ${PitchClass.name(_top, notation)}',
                  ),
                  key: const Key('rehearsal_top'),
                  style: TT.small,
                ),
              ),
              IconButton(
                key: const Key('rehearsal_top_down'),
                tooltip: tr('Sınırı indir', 'Lower the limit'),
                icon: const Icon(Ic.minus),
                onPressed: _top > rehearsalRoots.$1
                    ? () => _set(() => _top--)
                    : null,
              ),
              IconButton(
                key: const Key('rehearsal_top_up'),
                tooltip: tr('Sınırı yükselt', 'Raise the limit'),
                icon: const Icon(Ic.plus),
                onPressed: _fits(p, _top + 1) ? () => _set(() => _top++) : null,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
