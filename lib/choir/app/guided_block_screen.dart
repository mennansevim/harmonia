import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../../trainer/prepare/voice_scene.dart';
import '../../trainer/ui/exercise_header.dart';
import '../../trainer/ui/exercise_page.dart';
import '../../trainer/ui/jelly_stage.dart';
import '../../trainer/ui/kit.dart';
import '../../trainer/ui/result_stage.dart';
import '../domain/guided_blocks.dart';
import 'choir_stage.dart';

/// Runs one [GuidedBlock] (KORO-EX-01 Faz 2a): an intro, then each step with
/// its suggested time, then (cool-down only) the self-check list. Pops with
/// true when the last page is reached; nothing is scored or stored.
class GuidedBlockScreen extends StatefulWidget {
  const GuidedBlockScreen({super.key, required this.block, this.stepLabel});
  final GuidedBlock block;

  /// Set inside a routine ("RUTİN 2 / 5"); shown above the title.
  final String? stepLabel;

  @override
  State<GuidedBlockScreen> createState() => _GuidedBlockScreenState();
}

/// -1 is the intro; steps.length the self-check; after it the finish page.
class _GuidedBlockScreenState extends State<GuidedBlockScreen> {
  var _page = -1;
  var _left = 0;
  var _running = false;
  var _skipped = 0;
  Timer? _timer;

  /// Self-check answers: null is "değerlendirilmedi".
  final _checks = <int, bool?>{};

  GuidedBlock get _block => widget.block;
  String get _areaLabel => switch (_block.area) {
    BlockArea.prepare => tr('HAZIRLA', 'PREPARE'),
    BlockArea.voice => tr('SES KALİTESİ', 'VOICE QUALITY'),
    BlockArea.diction => tr('SÖZ', 'WORDS'),
    BlockArea.part => tr('PARTİM', 'MY PART'),
    BlockArea.rhythm => tr('RİTİM', 'RHYTHM'),
  };
  int get _checkPage => _block.steps.length;
  int get _finishPage => _block.selfCheck ? _checkPage + 1 : _checkPage;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _go(int page) {
    _timer?.cancel();
    setState(() {
      _page = page;
      _running = false;
      if (page >= 0 && page < _block.steps.length) {
        _left = _block.steps[page].seconds;
      }
    });
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    if (_left == 0) _left = _block.steps[_page].seconds;
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _left = _left > 0 ? _left - 1 : 0;
        if (_left == 0) {
          _running = false;
          t.cancel();
        }
      });
    });
  }

  /// A jelly at rest where no movement is shown.
  static const _resting = VoiceScene(mood: VoiceMood.rest);

  @override
  Widget build(BuildContext context) {
    final steps = _block.steps.length;
    return ExercisePage(
      tone: _block.area == BlockArea.rhythm
          ? StageTone.rhythm
          : StageTone.voice,
      header: ExerciseHeader(
        category: widget.stepLabel ?? _areaLabel,
        title: tr(_block.titleTr, _block.titleEn),
        onBack: () => Navigator.of(context).pop(_page >= _finishPage),
        progress: _page < 0
            ? 0
            : (_page.clamp(0, steps) / steps).clamp(0.0, 1.0),
        chips: _page < 0
            ? [
                ExerciseChip(
                  tr(
                    'Taslak · eğitimci onayı bekliyor',
                    'Draft · awaiting educator review',
                  ),
                  key: const Key('guided_draft_label'),
                  warn: true,
                ),
                ExerciseChip(tr('Mikrofon kapalı', 'Microphone off')),
              ]
            : const [],
      ),
      body: switch (_page) {
        < 0 => _intro(),
        final p when p < steps => _step(_block.steps[p], p),
        final p when p == _checkPage && _block.selfCheck => _selfCheck(),
        _ => _finished(),
      },
      pinned: [StageActions(_actions())],
    );
  }

  List<Widget> _actions() {
    if (_page < 0) {
      return [
        BigButton(
          key: const Key('guided_start'),
          label: tr('Başla', 'Start'),
          icon: Ic.play,
          onPressed: () => _go(0),
        ),
      ];
    }
    if (_page >= _finishPage) {
      return [
        BigButton(
          key: const Key('guided_done'),
          label: widget.stepLabel == null
              ? tr('Kapat', 'Close')
              : tr('Rutine dön', 'Back to the routine'),
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ];
    }
    final step = _page < _checkPage;
    return [
      BigButton(
        key: const Key('guided_next'),
        label: _page + 1 >= _finishPage
            ? tr('Bitir', 'Finish')
            : tr('Sonraki adım', 'Next step'),
        onPressed: () => _go(_page + 1),
      ),
      if (step) ...[
        const SizedBox(height: 4),
        TextLink(
          tr('Bu adımı atla', 'Skip this step'),
          key: const Key('guided_skip'),
          onTap: () {
            _skipped++;
            _go(_page + 1);
          },
        ),
      ],
    ];
  }

  Widget _intro() => StagePage(
    key: const Key('guided_intro'),
    stage: JellyStage(
      title: tr('${_block.steps.length} adım', '${_block.steps.length} steps'),
      text: tr(_block.introTr, _block.introEn),
      minScene: 160,
      scene: _resting,
    ),
    below: [
      const SizedBox(height: 12),
      for (final (i, s) in _block.steps.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            '${i + 1}. ${tr(s.titleTr, s.titleEn)} · '
            '${tr('${s.seconds} sn', '${s.seconds} s')}',
            style: TT.small,
          ),
        ),
    ],
  );

  Widget _step(GuidedStep s, int i) => HeldStagePage(
    key: Key('guided_step_${s.id}'),
    room: 48,
    stage: JellyStage(
      caps: tr(
        'Adım ${i + 1} / ${_block.steps.length}',
        'Step ${i + 1} of ${_block.steps.length}',
      ),
      title: tr(s.titleTr, s.titleEn),
      text: tr(s.howTr, s.howEn),
      scene: MimeScene(
        key: const Key('guided_clock'),
        stepId: s.id,
        left: _left,
        total: s.seconds,
        running: _running,
      ),
      band: BandPill(
        key: const Key('guided_timer'),
        label: _running
            ? tr('Süreyi durdur', 'Pause the timer')
            : tr('Süreyi başlat', 'Start the timer'),
        icon: _running ? Ic.pause : Ic.play,
        onTap: _toggleTimer,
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
          key: const Key('guided_pain_note'),
          textAlign: TextAlign.center,
          style: TT.small.copyWith(color: TC.warn),
        ),
      ],
    ],
  );

  static const _checkItems = [
    ('Ünlülerim açık ve birbirine eşitti.', 'My vowels were open and even.'),
    ('Sözler anlaşılırdı.', 'The words were clear.'),
    (
      'Yumuşak ve güçlü yerleri ayırabildim.',
      'I could tell the soft and strong places apart.',
    ),
  ];

  Widget _selfCheck() => ResultBody(
    key: const Key('guided_self_check'),
    stage: ResultStage(
      title: tr('Öz kontrol', 'Self-check'),
      text: tr(
        'Bugünkü çalışmanı düşün. Bu senin değerlendirmen; puan '
            'üretmez ve kaydedilmez.',
        'Think back on today. This is your own view; it gives no score '
            'and is not saved.',
      ),
      scene: _resting,
    ),
    below: [
      const SizedBox(height: 14),
      for (final (i, (trText, enText)) in _checkItems.indexed) ...[
        Text(tr(trText, enText), style: TT.body),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final (v, label) in [
              (true, tr('Evet', 'Yes')),
              (false, tr('Emin değilim', 'Not sure')),
            ]) ...[
              OptionChip(
                key: Key('guided_check_${i}_$v'),
                label: label,
                selected: _checks[i] == v,
                onTap: () =>
                    setState(() => _checks[i] = _checks[i] == v ? null : v),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _checks[i] == null
              ? tr('Değerlendirilmedi', 'Not assessed')
              : tr('Öz değerlendirme', 'Self-assessment'),
          key: Key('guided_check_state_$i'),
          style: TT.small,
        ),
        const SizedBox(height: 12),
      ],
    ],
  );

  Widget _finished() => StagePage(
    key: const Key('guided_finished'),
    stage: JellyStage(
      title: tr('Blok bitti', 'Block finished'),
      // No claim that the voice is warm or ready: nothing was measured.
      text: _skipped == 0
          ? tr(
              'Bütün adımlardan geçtin. Ölçüm yapılmadı.',
              'You went through every step. Nothing was measured.',
            )
          : tr(
              '$_skipped adımı atladın. Ölçüm yapılmadı.',
              'You skipped $_skipped steps. Nothing was measured.',
            ),
      textKey: const Key('guided_result'),
      scene: _resting,
    ),
  );
}
