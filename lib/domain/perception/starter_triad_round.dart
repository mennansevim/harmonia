import 'dart:math' as math;

import '../audio/reviewed_chord_recording_manifest.dart';
import '../audio/starter_triad_recording_plan.dart';
import 'balanced_draw.dart';

enum StarterTriadQuality { major, minor, diminished, augmented }

enum StarterTriadLevel {
  s8([StarterTriadQuality.major, StarterTriadQuality.minor], 8, 7),
  s9(StarterTriadQuality.values, 6, 5);

  const StarterTriadLevel(this.options, this.questionCount, this.passCount);

  final List<StarterTriadQuality> options;
  final int questionCount;
  final int passCount;
}

typedef StarterTriadQuestion = ({
  String recordingId,
  StarterTriadQuality answer,
});

/// Planning and grading only. IDs refer to reviewed metadata, never playable
/// audio. The app must separately verify the files, rights and educator gate.
class StarterTriadRound {
  StarterTriadRound._(this.level, List<StarterTriadQuestion> questions)
    : questions = List.unmodifiable(questions);

  factory StarterTriadRound.plan({
    required StarterTriadLevel level,
    required ReviewedChordRecordingManifest manifest,
    required math.Random random,
  }) {
    if (!matchesStarterTriadPlan(manifest)) {
      throw ArgumentError('Expected the complete K5 triad metadata');
    }
    final pools = {for (final quality in level.options) quality: <String>[]};
    // Ordering does not depend on how the manifest happened to be serialized.
    final rows = [...manifest.recordings]
      ..sort((a, b) => a.relativePath.compareTo(b.relativePath));
    for (final row in rows) {
      pools[_quality(row.targetMidiNotes)]?.add(row.id);
    }
    for (final pool in pools.values) {
      pool.shuffle(random);
    }
    // Randomize which classes get an extra item in a six-question round.
    final options = [...level.options]..shuffle(random);
    final draw = drawBalanced(options, level.questionCount, random);
    return StarterTriadRound._(level, [
      for (final quality in draw)
        (recordingId: pools[quality]!.removeLast(), answer: quality),
    ]);
  }

  final StarterTriadLevel level;
  final List<StarterTriadQuestion> questions;

  /// Returns no practice score for an incomplete turn. This does not mutate
  /// progress, release a lesson, or score a level checkpoint.
  ({int correct, int total, bool meetsPracticeTarget})? score(
    List<StarterTriadQuality?> answers,
  ) {
    if (answers.length != questions.length ||
        answers.any((a) => a != null && !level.options.contains(a))) {
      throw ArgumentError('Answers must match the round');
    }
    if (answers.contains(null)) return null;
    var correct = 0;
    for (var i = 0; i < questions.length; i++) {
      if (questions[i].answer == answers[i]) correct++;
    }
    return (
      correct: correct,
      total: questions.length,
      meetsPracticeTarget: correct >= level.passCount,
    );
  }
}

StarterTriadQuality _quality(List<int> notes) =>
    switch ((notes[1] - notes[0], notes[2] - notes[0])) {
      (4, 7) => StarterTriadQuality.major,
      (3, 7) => StarterTriadQuality.minor,
      (3, 6) => StarterTriadQuality.diminished,
      (4, 8) => StarterTriadQuality.augmented,
      _ => throw StateError('K5 plan contains a non-root-position triad'),
    };
