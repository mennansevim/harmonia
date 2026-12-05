import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../koro/clap_rhythm.dart';
import '../koro/melody_echo.dart';
import '../ui/kit.dart';
import '../sing/sing_note_station_screen.dart';
import 'exam_plan_view.dart';
import 'mock_exam.dart';

/// Conservatory aptitude mock exam: the stations a jury walks through, in
/// order, each opening the existing exercise. It reports which stations were
/// gone through; it gives no mark, because microphone measurement is still
/// experimental and the jury rubric is not decided.
class MockExamScreen extends StatefulWidget {
  const MockExamScreen({super.key});
  @override
  State<MockExamScreen> createState() => _MockExamScreenState();
}

class _MockExamScreenState extends State<MockExamScreen> {
  final _sitting = MockExamSitting();

  /// The melody station's melody, for "practise a hard step" afterwards.
  EchoPlacement? _melody;
  bool _finished = false;

  void _done(ExamStation s) {
    if (!mounted) return;
    setState(() => _sitting.markDone(s));
  }

  void _open(ExamStation s) {
    if (s.awaitsRecordings) return;
    final scope = TrainerScope.of(context);
    final needsDevice = s == ExamStation.singleTone || s == ExamStation.melody;
    if (!scope.liveAudio && needsDevice) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Bu istasyon yalnız cihazda açılır.',
              'This station opens on a device only.',
            ),
          ),
        ),
      );
      return;
    }
    final Widget screen = switch (s) {
      ExamStation.singleTone => SingNoteStationScreen(
        onRoundFinished: () => _done(s),
      ),
      ExamStation.melody => MelodyEchoScreen(
        examMode: true,
        onRoundFinished: () => _done(s),
        onPlaced: (p) => _melody = p,
      ),
      ExamStation.rhythm => ClapRhythmScreen(onRoundFinished: () => _done(s)),
      _ => PieceStationScreen(onFinished: () => _done(s)),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final next = _sitting.next;
    final open = _sitting.open.length;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(
              title: tr('Konservatuvar denemesi', 'Conservatory mock exam'),
              progress: _sitting.doneCount / open,
              counter: '${_sitting.doneCount} / $open',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: _finished
                  ? _Summary(sitting: _sitting)
                  : PageTitle(
                      tr('Jüri sırasıyla ilerle', 'Go in jury order'),
                      subtitle: tr(
                        'Her istasyonu bir kez, sınavdaki gibi tekrar '
                            'dinlemeden yapmaya çalış.',
                        'Take each station once, as in the exam, without '
                            'asking to hear it again.',
                      ),
                    ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                children: [
                  for (final (i, s) in ExamStation.values.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _StationCard(
                        number: i + 1,
                        station: s,
                        state: _sitting.stateOf(s),
                        current: !_finished && s == next,
                        onTap: _finished ? null : () => _open(s),
                        onSkip: _finished || s != next
                            ? null
                            : () => setState(() => _sitting.skip(s)),
                      ),
                    ),
                  if (_finished) ...[
                    const SizedBox(height: 6),
                    MockExamAfterLinks(melody: _melody),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Bu deneme sınav notu vermez: hangi istasyonları '
                          'yaptığını gösterir. Mikrofon ölçümleri deneyseldir.',
                      'This mock exam gives no mark: it shows which stations '
                          'you went through. Microphone measurements are '
                          'experimental.',
                    ),
                    style: TT.small,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: BigButton(
                key: const Key('exam_finish'),
                label: _finished
                    ? tr('Kapat', 'Close')
                    : tr('Denemeyi bitir', 'Finish the mock exam'),
                onPressed: _finished
                    ? () => Navigator.pop(context)
                    : () => setState(() => _finished = true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({
    required this.number,
    required this.station,
    required this.state,
    required this.current,
    required this.onTap,
    required this.onSkip,
  });
  final int number;
  final ExamStation station;
  final ExamStationState state;
  final bool current;
  final VoidCallback? onTap;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final closed = station.awaitsRecordings;
    final (tag, color) = closed
        ? (tr('KAYIT BEKLENİYOR', 'AWAITING RECORDINGS'), TC.muted)
        : switch (state) {
            ExamStationState.done => (tr('YAPILDI', 'DONE'), TC.green),
            ExamStationState.skipped => (tr('ATLANDI', 'SKIPPED'), TC.warn),
            ExamStationState.pending =>
              current
                  ? (tr('SIRADAKİ', 'NEXT'), TC.primary)
                  : (tr('BEKLİYOR', 'WAITING'), TC.muted),
          };
    return AppCard(
      key: Key('exam_${station.name}'),
      border: current ? TC.primary : TC.line,
      color: current ? TC.primarySoft : TC.card,
      onTap: closed ? null : onTap,
      child: Opacity(
        opacity: closed ? 0.6 : 1,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 26, child: Text('$number', style: TT.h2)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(station.title, style: TT.title),
                  const SizedBox(height: 2),
                  Text(station.detail, style: TT.small),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Tag(tag, color: color),
                      const Spacer(),
                      if (onSkip != null)
                        TextButton(
                          key: Key('exam_skip_${station.name}'),
                          onPressed: onSkip,
                          child: Text(tr('Atla', 'Skip')),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.sitting});
  final MockExamSitting sitting;
  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: PageTitle(
      tr(
        '${sitting.doneCount} / ${sitting.open.length} istasyon yapıldı',
        '${sitting.doneCount} / ${sitting.open.length} stations done',
      ),
      key: const Key('exam_summary'),
      subtitle: tr(
        'İki, üç ve dört ses istasyonları piyano kayıtları eklenince açılır.',
        'The two, three and four-note stations open once the piano '
            'recordings are added.',
      ),
    ),
  );
}

/// Prepared-piece station: the student sings unaccompanied while a clock
/// runs, then ticks what they noticed. A self-report; nothing is recorded,
/// measured or scored.
class PieceStationScreen extends StatefulWidget {
  const PieceStationScreen({super.key, this.onFinished});
  final VoidCallback? onFinished;
  @override
  State<PieceStationScreen> createState() => _PieceStationScreenState();
}

class _PieceStationScreenState extends State<PieceStationScreen> {
  final _clock = Stopwatch();
  Timer? _tick;
  bool _sung = false;
  final _checks = <int>{};

  static List<String> get _items => [
    tr('Baştan sona durmadan söyledim', 'I sang it through without stopping'),
    tr('Tonum kaymadı, entonasyon temizdi', 'I stayed in key, in tune'),
    tr('Ritim ve tempo sabit kaldı', 'Rhythm and tempo stayed steady'),
    tr('Sözler anlaşılırdı', 'The words were clear'),
    tr('Nüans ve ifade kattım', 'I shaped dynamics and expression'),
  ];

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _start() {
    _clock.start();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    setState(() {});
  }

  void _stop() {
    _clock.stop();
    _tick?.cancel();
    setState(() => _sung = true);
  }

  String get _time {
    final s = _clock.elapsed.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TC.canvas,
    body: SafeArea(
      child: Column(
        children: [
          TopBar(title: tr('Eser seslendirme', 'Prepared piece')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                PageTitle(
                  _sung
                      ? tr('Nasıl geçti?', 'How did it go?')
                      : tr('Eserini söyle', 'Sing your piece'),
                  subtitle: _sung
                      ? tr(
                          'Kendi gözlemini işaretle. Bu bir puan değildir.',
                          'Tick what you noticed. This is not a score.',
                        )
                      : tr(
                          'Ayakta, eşliksiz ve baştan sona söyle. Yanlış '
                              'yapsan da durma; jüri devam etmeni bekler.',
                          'Stand, sing unaccompanied and all the way '
                              'through. Keep going after a slip; the jury '
                              'expects you to continue.',
                        ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    _time,
                    key: const Key('piece_time'),
                    style: TT.h1,
                  ),
                ),
                const SizedBox(height: 24),
                if (_sung)
                  for (final (i, item) in _items.indexed)
                    CheckboxListTile(
                      key: Key('piece_check_$i'),
                      value: _checks.contains(i),
                      onChanged: (v) => setState(
                        () => v == true ? _checks.add(i) : _checks.remove(i),
                      ),
                      title: Text(item, style: TT.body),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: BigButton(
              key: const Key('piece_action'),
              label: _sung
                  ? tr('Tamam', 'Done')
                  : _clock.isRunning
                  ? tr('Bitirdim', 'I finished')
                  : tr('Başla', 'Start'),
              onPressed: _sung
                  ? () {
                      widget.onFinished?.call();
                      Navigator.pop(context);
                    }
                  : _clock.isRunning
                  ? _stop
                  : _start,
            ),
          ),
        ],
      ),
    ),
  );
}
