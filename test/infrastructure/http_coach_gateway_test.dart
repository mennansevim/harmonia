import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resonia/application/coach_service.dart';
import 'package:resonia/domain/coach/coach_contract.dart';
import 'package:resonia/domain/models/exercise.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/domain/models/score_metric.dart';
import 'package:resonia/infrastructure/coach/http_coach_gateway.dart';

ExerciseResult _result() => ExerciseResult(
  sessionId: 's',
  exerciseId: 'draft-rhythm-quarters',
  skill: Skill.rhythm,
  target: const {},
  measurements: const {'matched': 4},
  scores: ExerciseScores(timing: ScoreMetric.measured(80)),
  measurementStatus: MeasurementStatus.valid,
  createdAt: DateTime.utc(2026, 11, 14),
  provenance: MeasurementProvenance(
    source: MeasurementSource.touch,
    analyzerVersion: 'v',
  ),
);

void main() {
  final input = CoachInput.fromResult(
    _result(),
    allowedExerciseIds: {'draft-rhythm-quarters'},
  )!;
  final url = Uri.parse('https://x.supabase.co/functions/v1');

  test('posts only the payload and the language, with the session', () async {
    late http.Request sent;
    final gateway = HttpCoachGateway(
      functionsUrl: url,
      accessToken: () async => 'tok',
      client: MockClient((req) async {
        sent = req;
        return http.Response(
          jsonEncode({
            'reply': {'schemaVersion': 1, 'summary': 'Good timing.'},
          }),
          200,
        );
      }),
    );
    final reply = await gateway.complete(input, locale: 'en');
    expect(sent.url.toString(), 'https://x.supabase.co/functions/v1/coach');
    expect(sent.headers['authorization'], 'Bearer tok');
    final body = jsonDecode(sent.body) as Map<String, Object?>;
    expect(body.keys.toSet(), {'input', 'locale'});
    expect(body['locale'], 'en');
    expect(body['input'], input.payload);
    expect((reply as Map)['summary'], 'Good timing.');
  });

  test(
    'signed out, a limit or a server error falls back to own text',
    () async {
      for (final (token, status) in [(null, 200), ('tok', 429), ('tok', 503)]) {
        final service = CoachService(
          gateway: HttpCoachGateway(
            functionsUrl: url,
            accessToken: () async => token,
            client: MockClient((_) async => http.Response('{}', status)),
          ),
        );
        final m = await service.explain(input, fallback: 'kendi metnim');
        expect(m.source, CoachSource.fallback, reason: '$token $status');
        expect(m.text, 'kendi metnim');
      }
    },
  );

  test('English replies are checked with the English rules', () async {
    Future<CoachMessage> ask(String summary, String locale) => CoachService(
      gateway: HttpCoachGateway(
        functionsUrl: url,
        accessToken: () async => 'tok',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'reply': {'schemaVersion': 1, 'summary': summary},
            }),
            200,
          ),
        ),
      ),
    ).explain(input, fallback: 'fallback', locale: locale);
    expect(
      (await ask('Steady timing on the beats.', 'en')).source,
      CoachSource.ai,
    );
    final claim = await ask('You are ready for the exam.', 'en');
    expect(claim.rejection, CoachRejection.forbiddenClaim);
    // No rule list for German: no AI text, no call needed.
    expect((await ask('Gut gemacht.', 'de')).source, CoachSource.fallback);
  });
}
