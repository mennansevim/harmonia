import 'dart:async';

import '../domain/coach/coach_contract.dart';

/// Server-side gateway (the mobile client holds no API key): the coach
/// Edge Function, `HttpCoachGateway`. Returns the model's parsed JSON reply
/// in [locale].
abstract interface class CoachGateway {
  Future<Object?> complete(CoachInput input, {required String locale});
}

enum CoachSource { ai, fallback }

class CoachMessage {
  const CoachMessage({
    required this.text,
    required this.source,
    this.nextExerciseId,
    this.rejection,
  });
  final String text;
  final CoachSource source;
  final String? nextExerciseId;
  final CoachRejection? rejection;
}

/// Gateway call with timeout + strict validation; every failure returns the
/// deterministic [fallback] text. AI output is labelled and never alters a
/// score or impersonates an educator.
class CoachService {
  CoachService({this.gateway, this.timeout = const Duration(seconds: 6)});
  final CoachGateway? gateway;
  final Duration timeout;

  /// AI replies already given this run, by caller key: the progress card
  /// rebuilds often and the server allows only a few calls a day.
  final Map<String, CoachMessage> _cache = {};

  Future<CoachMessage> explain(
    CoachInput input, {
    required String fallback,
    String locale = 'tr',
    String? cacheKey,
  }) async {
    final key = cacheKey == null ? null : '$locale|$cacheKey';
    if (_cache[key] case final hit?) return hit;
    final g = gateway;
    if (g == null || !CoachReplyValidator.locales.contains(locale)) {
      return CoachMessage(text: fallback, source: CoachSource.fallback);
    }
    try {
      final raw = await g.complete(input, locale: locale).timeout(timeout);
      final (reply, rejection) = CoachReplyValidator.validate(
        raw,
        input,
        locale: locale,
      );
      if (reply == null) {
        return CoachMessage(
          text: fallback,
          source: CoachSource.fallback,
          rejection: rejection,
        );
      }
      final message = CoachMessage(
        text: reply.summary,
        source: CoachSource.ai,
        nextExerciseId: reply.nextExerciseId,
      );
      if (key != null) _cache[key] = message;
      return message;
    } catch (_) {
      return CoachMessage(text: fallback, source: CoachSource.fallback);
    }
  }
}

/// Asks [inner] only while [allowed] says yes (signed in, consent settled);
/// otherwise throws and [CoachService] shows its own text. Minors waiting
/// for a parent and accounts without a birth year never reach the model.
class GatedCoachGateway implements CoachGateway {
  GatedCoachGateway(this.inner, {required this.allowed});
  final CoachGateway inner;
  final bool Function() allowed;

  @override
  Future<Object?> complete(CoachInput input, {required String locale}) {
    if (!allowed()) throw StateError('coach not allowed');
    return inner.complete(input, locale: locale);
  }
}
