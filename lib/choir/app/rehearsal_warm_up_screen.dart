import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../trainer/app/scope.dart';
import '../../trainer/domain/music.dart';
import '../../trainer/prepare/pattern_guide.dart';
import '../../trainer/prepare/sung_pattern.dart';
import '../../trainer/ui/exercise_header.dart';
import '../../trainer/ui/kit.dart';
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
    child: Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            ExerciseHeader(
              category: _finished
                  ? tr('PROVA ISINMASI', 'REHEARSAL WARM-UP')
                  : tr(
                      'ISINMA ${_index + 1} / ${_steps.length}',
                      'WARM-UP ${_index + 1} / ${_steps.length}',
                    ),
              title: _finished
                  ? tr('Isınma bitti', 'Warm-up finished')
                  : switch (_steps[_index]) {
                      TalkStep(:final block) => tr(
                        block.titleTr,
                        block.titleEn,
                      ),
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: _finished
                    ? Text(
                        tr(
                          'Sıranın sonuna geldiniz. Ölçüm yapılmadı.',
                          'You reached the end of the order. Nothing was '
                              'measured.',
                        ),
                        key: const Key('rehearsal_warmup_finished'),
                        style: TT.body,
                      )
                    : switch (_steps[_index]) {
                        TalkStep(:final block) => _talk(block),
                        BreathStep() => const SizedBox.shrink(),
                        final SungStep s => _sung(_patternOf(s)),
                      },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: _finished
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
            ),
          ],
        ),
      ),
    ),
  );

  Widget _talk(GuidedBlock block) => Column(
    key: Key('rehearsal_talk_${block.id}'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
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

  Widget _sung(SungPattern p) {
    final notation = TrainerScope.of(context).store.notation;
    final busy = guidePlaying || _walking;
    final (focusTr, focusEn) = p.focus[_rounds % p.focus.length];
    final status = guideFailed
        ? tr('Ses durdu. Yeniden çal.', 'The sound stopped. Play it again.')
        : _singing
        ? tr('Şimdi koro', 'Now the choir')
        : guidePlaying
        ? tr('Piyano çalıyor', 'The piano is playing')
        : tr(
            'Kadın ve erkek aynı kalıp, bir oktav arayla',
            'Women and men, same pattern, an octave apart',
          );
    Widget shift(String id, String label, int by) => Expanded(
      child: SizedBox(
        height: 64,
        child: SoftButton(
          key: Key('rehearsal_$id'),
          label: label,
          onPressed: _fits(p, _root + by) ? () => _shift(p, by) : null,
        ),
      ),
    );
    return Column(
      key: Key('rehearsal_sung_${p.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 118,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              PitchClass.name(_root, notation),
              key: const Key('rehearsal_root'),
              style: TT.display.copyWith(fontSize: 112, height: 1),
            ),
          ),
        ),
        Text(
          status,
          key: const Key('rehearsal_status'),
          textAlign: TextAlign.center,
          style: TT.small.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 14),
        // Three side by side: very large text would be cut inside them.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Row(
            children: [
              shift('down', tr('½ pes', '½ down'), -1),
              if (_sound) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 64,
                    child: SoftButton(
                      key: const Key('rehearsal_play'),
                      label: busy
                          ? tr('Durdur', 'Stop')
                          : _played
                          ? tr('Tekrar', 'Again')
                          : tr('Çal', 'Play'),
                      onPressed: busy ? _halt : () => _play(p),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              shift('up', tr('½ tiz', '½ up'), 1),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          tr('Odak: $focusTr', 'Focus: $focusEn'),
          key: const Key('rehearsal_focus'),
          style: TT.title,
        ),
        const SizedBox(height: 12),
        SungPatternView(
          pattern: p,
          note: guidePlaying
              ? sungStepAt(p, guideElapsed.inMicroseconds / 1e6)
              : null,
          height: 96,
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
