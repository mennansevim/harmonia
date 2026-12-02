import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/score_metric.dart';
import '../models/measurement_provenance.dart';

/// AI-02a: the ONLY data a future server-side coach may see. Built from a
/// stored result: statuses, rounded measured values, error counts and an
/// allow-list of next exercises. No audio, no free text, no identity.
/// AI never sets scores; it may only explain and pick an allowed exercise.
class CoachInput {
  CoachInput._(this.payload, this.allowedExerciseIds, this.measured);

  static const promptVersion = 'coach-prompt-2';
  static const model = 'gpt-4o-mini';

  final Map<String, Object?> payload;
  final Set<String> allowedExerciseIds;
  final bool measured;

  /// Returns null when coaching is not allowed for this result: mock /
  /// synthetic / unverified sources never reach the model.
  static CoachInput? fromResult(
    ExerciseResult r, {
    required Set<String> allowedExerciseIds,
  }) {
    const allowedSources = {
      MeasurementSource.touch,
      MeasurementSource.microphone,
    };
    if (!allowedSources.contains(r.provenance.source)) return null;
    Object? metric(ScoreMetric m) => m.isMeasured
        ? {'status': 'measured', 'value': m.value!.round()}
        : {'status': m.status.wireValue};
    const countKeys = {'matched', 'missed', 'extra', 'early', 'late'};
    return CoachInput._(
      Map.unmodifiable({
        'schemaVersion': 1,
        'promptVersion': promptVersion,
        'skill': r.skill.name,
        'mode': r.exerciseMode.wireValue,
        'measurementStatus': r.measurementStatus.name,
        'scores': {
          'timing': metric(r.scores.timing),
          'accuracy': metric(r.scores.accuracy),
          'memory': metric(r.scores.memory),
        },
        'counts': {
          for (final k in countKeys)
            if (r.measurements[k] is int) k: r.measurements[k],
        },
        'errors': [for (final e in r.errors) e.type.wireValue],
        'allowedNextExercises': allowedExerciseIds.toList()..sort(),
      }),
      Set.unmodifiable(allowedExerciseIds),
      r.isValid,
    );
  }

  /// F4 progress card (ADR-047): the learner's weakest listening skill so
  /// far, from tap answers only (first try, already over the evidence
  /// floor). Same contract and rules as a single result; the model only
  /// explains it and may point to one of [allowedExerciseIds].
  static CoachInput progressSummary({
    required String skill,
    required int accuracy,
    required int matched,
    required int missed,
    required Set<String> allowedExerciseIds,
  }) => CoachInput._(
    Map.unmodifiable({
      'schemaVersion': 1,
      'promptVersion': promptVersion,
      'skill': skill,
      'mode': 'progress_summary',
      'measurementStatus': 'valid',
      'scores': {
        'timing': {'status': 'not_measured'},
        'accuracy': {'status': 'measured', 'value': accuracy.clamp(0, 100)},
        'memory': {'status': 'not_measured'},
      },
      'counts': {'matched': matched, 'missed': missed},
      'errors': const <String>[],
      'allowedNextExercises': allowedExerciseIds.toList()..sort(),
    }),
    Set.unmodifiable(allowedExerciseIds),
    true,
  );
}

enum CoachRejection {
  malformed,
  scoreField,
  unknownExercise,
  tooLong,
  forbiddenClaim,
  praiseOnInvalid,

  /// The reply language has no rule list: no AI text in it.
  language,
}

class CoachReply {
  const CoachReply({required this.summary, this.nextExerciseId});
  final String summary;
  final String? nextExerciseId;
}

/// Strict validation of a model reply. Any failure → caller uses fallback.
class CoachReplyValidator {
  const CoachReplyValidator._();

  static const maxSummaryChars = 280;

  /// Claims the coach may never make, per reply language. The coach Edge
  /// Function (`supabase/functions/_shared/coach_core.ts`) holds the same
  /// lists; a language without one gets no AI text.
  static final _forbidden = <String, RegExp>{
    'tr': RegExp(
      r'(%\s*\d|\d+\s*%|hazırsın|garanti|kesin kazan|eğitimci olarak|öğretmenin olarak|'
      r'ses tel|nodül|hastalık|teşhis|doktor|puanın|skorun)',
      caseSensitive: false,
    ),
    'en': RegExp(
      r'(%\s*\d|\d+\s*%|you are ready|guarantee|as your (teacher|educator|coach)|'
      r'vocal (cord|fold)|nodule|disease|diagnos|doctor|your score)',
      caseSensitive: false,
    ),
  };
  static final _praise = <String, RegExp>{
    'tr': RegExp(
      r'(harika|mükemmel|doğru söyledin|başardın|tebrik)',
      caseSensitive: false,
    ),
    'en': RegExp(
      r'(great job|perfect|excellent|well done|you nailed|congrat)',
      caseSensitive: false,
    ),
  };

  /// Reply languages the rules cover.
  static Set<String> get locales => _forbidden.keys.toSet();

  static (CoachReply?, CoachRejection?) validate(
    Object? raw,
    CoachInput input, {
    String locale = 'tr',
  }) {
    final forbidden = _forbidden[locale];
    final praise = _praise[locale];
    if (forbidden == null || praise == null) {
      return (null, CoachRejection.language);
    }
    if (raw is! Map<String, Object?> || raw['schemaVersion'] != 1) {
      return (null, CoachRejection.malformed);
    }
    const allowedKeys = {'schemaVersion', 'summary', 'nextExerciseId'};
    for (final k in raw.keys) {
      if (k.toLowerCase().contains('score') ||
          k.toLowerCase().contains('puan')) {
        return (null, CoachRejection.scoreField);
      }
      if (!allowedKeys.contains(k)) return (null, CoachRejection.malformed);
    }
    final summary = raw['summary'];
    final next = raw['nextExerciseId'];
    if (summary is! String || summary.trim().isEmpty) {
      return (null, CoachRejection.malformed);
    }
    if (next != null && next is! String) {
      return (null, CoachRejection.malformed);
    }
    if (summary.length > maxSummaryChars) return (null, CoachRejection.tooLong);
    if (next != null && !input.allowedExerciseIds.contains(next)) {
      return (null, CoachRejection.unknownExercise);
    }
    if (forbidden.hasMatch(summary)) {
      return (null, CoachRejection.forbiddenClaim);
    }
    if (!input.measured && praise.hasMatch(summary)) {
      return (null, CoachRejection.praiseOnInvalid);
    }
    return (
      CoachReply(summary: summary.trim(), nextExerciseId: next as String?),
      null,
    );
  }
}
