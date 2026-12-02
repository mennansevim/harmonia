import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/single_tone_session.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/music.dart';
import '../learn/lesson_flow.dart';
import '../learn/pitch_sing_card.dart';
import '../ui/exercise_header.dart';
import '../ui/kit.dart';
import 'trainer_pitch_sing_mobile.dart';
import 'trainer_pitch_sing_session.dart';

/// The mock exam's single-note station: hear one piano note, sing it back.
///
/// Same card and session as the lesson "Söyle" step, so it reads in the
/// design language and moves the target into the learner's measured range.
/// It stays unscored: [onRoundFinished] means "went through a round", never
/// "sang it right", and nothing here writes progress.
class SingNoteStationScreen extends StatefulWidget {
  const SingNoteStationScreen({
    super.key,
    this.onRoundFinished,
    this.sessionFactory,
  });

  /// Called once, the first time a round reaches its finished phase
  /// (a measured attempt or one that must be retried).
  final VoidCallback? onRoundFinished;
  final TrainerPitchSingSession Function(TrainerPitchSingTarget target)?
  sessionFactory;

  /// Middle C; the learner's measured range may move it by octaves.
  static const referenceMidi = 60;

  @override
  State<SingNoteStationScreen> createState() => _SingNoteStationScreenState();
}

class _SingNoteStationScreenState extends State<SingNoteStationScreen>
    with WidgetsBindingObserver {
  TrainerPitchSingSession? _session;
  bool _unavailable = false;
  bool _reported = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final store = TrainerScope.read(context).store;
    final factory =
        widget.sessionFactory ?? createMobileTrainerPitchSingSession;
    try {
      _session = factory(
        TrainerPitchSingTarget.standalone(
          id: 'mock-exam-single-tone',
          midi: SingNoteStationScreen.referenceMidi,
          measuredRange: measuredRange(store.koroRange),
          timbre: store.timbre,
        ),
      )..addListener(_changed);
    } catch (_) {
      _unavailable = true;
    }
  }

  void _changed() {
    final session = _session;
    if (session == null || !mounted) return;
    if (!_reported && session.phase == SingleToneSessionPhase.finished) {
      _reported = true;
      widget.onRoundFinished?.call();
    }
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The iOS permission dialog makes the app briefly inactive; keep going.
    if (state == AppLifecycleState.inactive) return;
    if (state != AppLifecycleState.resumed) unawaited(_session?.cancel());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final session = _session;
    if (session != null) {
      session.removeListener(_changed);
      unawaited(_closeAndDispose(session));
    }
    super.dispose();
  }

  Future<void> _closeAndDispose(TrainerPitchSingSession session) async {
    try {
      await session.close();
    } finally {
      session.dispose();
    }
  }

  Future<void> _cancelThen(Future<void> Function() action) async {
    final session = _session;
    if (session != null && !session.canStart) await session.cancel();
    if (mounted) await action();
  }

  void _info() => unawaited(
    _cancelThen(
      () => showExerciseInfoSheet(
        context,
        title: tr('Bu istasyon hakkında', 'About this station'),
        paragraphs: [
          tr(
            'Önce birkaç saniye sessiz kalıp ortamı ölç. Piyano sesi bitince kısa bir bekleme olur, sonra mikrofon açılır; en fazla 4 saniye söyle.',
            'First stay quiet for a few seconds to measure the room. After the piano note there is a short pause, then the microphone opens; sing for up to 4 seconds.',
          ),
          tr(
            'Ses aralığını ölçtüysen nota sana uygun oktava taşınır.',
            'If you measured your range, the note moves to an octave that suits you.',
          ),
          tr(
            'Kayıt yalnız bu cihazda incelenir, gönderilmez. Bu istasyon puan, doğru/yanlış kararı veya XP vermez; mikrofon ölçümü henüz gerçek seslerle doğrulanmadı.',
            'The take is examined on this device only and never sent. This station gives no score, right/wrong verdict or XP; microphone measurement is not validated with real voices yet.',
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final color = TC.koro;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            ExerciseHeader(
              title: tr('Tek ses', 'Single note'),
              category: tr('Deneme sınavı', 'Mock exam'),
              chips: [ExerciseChip(tr('Puansız', 'Unscored'))],
              onInfo: _info,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    tr(
                      'Piyanodan bir nota duy, aynı sesi söyle',
                      'Hear one piano note, sing it back',
                    ),
                    style: TT.serifTitle,
                  ),
                  const SizedBox(height: 16),
                  if (session == null)
                    _Unavailable(unavailable: _unavailable)
                  else
                    _card(session, color),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(TrainerPitchSingSession session, Color color) {
    final active = singAttemptActive(session);
    final calibrated = session.calibration?.isUsable == true;
    final outcome = session.diagnosticOutcome;
    final status = singPhaseLabel(session);
    return PitchSingCard(
      targetLabel: PitchClass.name(
        session.target.midi,
        TrainerScope.of(context).store.notation,
      ),
      color: color,
      session: session,
      octaveShift: session.target.octaveShift,
      onListenBack: !active && session.canListenBack
          ? () => unawaited(session.listenBack())
          : null,
      status: status,
      statusSemantics: status,
      result: outcome != null && !active
          ? outcome.needsRetry || outcome.deviation == null
                ? const SingNotCounted()
                : singResultView(outcome, session.target.frequencyHz, color)
          : null,
      source: outcome?.evidence == null
          ? null
          : tr(
              'Kaynak: ${singSourceLabel(outcome!.evidence!.provenance.source)}',
              'Source: ${singSourceLabel(outcome.evidence!.provenance.source)}',
            ),
      action: active
          ? OutlinedButton.icon(
              key: const Key('sing_cancel'),
              onPressed: () => session.cancel(),
              icon: const Icon(Ic.circleStop),
              label: Text(tr('Durdur', 'Stop')),
            )
          : !calibrated
          ? OutlinedButton.icon(
              key: const Key('sing_calibrate'),
              onPressed: () => unawaited(session.calibrate()),
              icon: const Icon(Ic.settings2),
              label: Text(
                tr('Ortamı ölç ve hazırla', 'Measure the room and get ready'),
              ),
            )
          : FilledButton.icon(
              key: const Key('sing_start'),
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: () => unawaited(session.startAttempt()),
              icon: const Icon(Ic.mic),
              label: Text(
                outcome == null
                    ? tr('Dinle ve söyle', 'Listen and sing')
                    : tr('Tekrar dene', 'Try again'),
              ),
            ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.unavailable});
  final bool unavailable;
  @override
  Widget build(BuildContext context) => AppCard(
    key: const Key('sing_station_unavailable'),
    child: Row(
      children: [
        Icon(Ic.micOff, color: TC.muted),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            unavailable
                ? tr(
                    'Ses kontrolü bu cihazda başlatılamadı. İstasyonu atlayabilirsin.',
                    'The voice check could not start on this device. You can skip the station.',
                  )
                : tr('Hazırlanıyor…', 'Preparing…'),
            style: TT.body,
          ),
        ),
      ],
    ),
  );
}
