import '../../domain/lang.dart';

/// Stations of the conservatory aptitude mock exam, in jury order: single
/// note, 2/3/4 simultaneous notes, melody echo, rhythm echo, prepared piece.
enum ExamStation {
  singleTone,
  twoVoices,
  threeVoices,
  fourVoices,
  melody,
  rhythm,
  piece,
}

/// What happened at a station in this sitting. "Done" means the student went
/// through it, never that it was measured as correct: the mock exam gives no
/// mark (AGENTS.md: unmeasured values stay status, not score).
enum ExamStationState { pending, done, skipped }

extension ExamStationInfo on ExamStation {
  String get title => switch (this) {
    ExamStation.singleTone => tr('Tek ses', 'Single note'),
    ExamStation.twoVoices => tr('İki ses', 'Two notes'),
    ExamStation.threeVoices => tr('Üç ses', 'Three notes'),
    ExamStation.fourVoices => tr('Dört ses', 'Four notes'),
    ExamStation.melody => tr('Ezgi tekrarı', 'Melody echo'),
    ExamStation.rhythm => tr('Ritim tekrarı', 'Rhythm echo'),
    ExamStation.piece => tr('Eser seslendirme', 'Prepared piece'),
  };

  String get detail => switch (this) {
    ExamStation.singleTone => tr(
      'Piyanodan bir ses duyarsın, aynı sesi söylersin',
      'You hear one piano note and sing it back',
    ),
    ExamStation.twoVoices => tr(
      'Birlikte çalınan iki sesi kalından inceye tek tek söylersin',
      'Sing both notes of a played interval, low to high',
    ),
    ExamStation.threeVoices => tr(
      'Birlikte çalınan üç sesi tek tek söylersin',
      'Sing each of three notes played together',
    ),
    ExamStation.fourVoices => tr(
      'Birlikte çalınan dört sesi tek tek söylersin',
      'Sing each of four notes played together',
    ),
    ExamStation.melody => tr(
      'Kısa bir ezgiyi dinler, aynısını söylersin',
      'Hear a short melody and sing it back',
    ),
    ExamStation.rhythm => tr(
      'Duyduğun ritmi alkışla tekrar edersin',
      'Clap back the rhythm you hear',
    ),
    ExamStation.piece => tr(
      'Hazırladığın eseri jüri karşısındaymış gibi söylersin',
      'Sing your prepared piece as if for the jury',
    ),
  };

  /// Simultaneous notes at this station; null where it is not a chord station.
  int? get voiceCount => switch (this) {
    ExamStation.twoVoices => 2,
    ExamStation.threeVoices => 3,
    ExamStation.fourVoices => 4,
    _ => null,
  };

  /// 2/3/4-note stations play the user's own piano recordings. Until those
  /// pass the reviewed manifest they stay closed; no synthetic stand-in.
  bool get awaitsRecordings => voiceCount != null;
}

/// One sitting of the mock exam: station states only, no score.
class MockExamSitting {
  final Map<ExamStation, ExamStationState> _states = {
    for (final s in ExamStation.values) s: ExamStationState.pending,
  };

  ExamStationState stateOf(ExamStation s) => _states[s]!;

  /// Stations that can be taken today, in jury order.
  List<ExamStation> get open => [
    for (final s in ExamStation.values)
      if (!s.awaitsRecordings) s,
  ];

  void markDone(ExamStation s) {
    if (s.awaitsRecordings) return;
    _states[s] = ExamStationState.done;
  }

  void skip(ExamStation s) {
    if (s.awaitsRecordings || _states[s] == ExamStationState.done) return;
    _states[s] = ExamStationState.skipped;
  }

  int get doneCount =>
      open.where((s) => _states[s] == ExamStationState.done).length;

  /// First open station not yet done or skipped; null when none is left.
  ExamStation? get next {
    for (final s in open) {
      if (_states[s] == ExamStationState.pending) return s;
    }
    return null;
  }
}
