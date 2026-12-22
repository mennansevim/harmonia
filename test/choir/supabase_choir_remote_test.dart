// AUDIT-04: the media function's answers are not always JSON (a gateway
// error page, an empty body) and a request can stall. Both used to escape
// as raw errors, which `runOnline` does not catch: the screen stayed busy
// with no message.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resonia/choir/data/choir_remote.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/choir/online/supabase_choir_remote.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late Directory dir;
  late File take;
  late SupabaseClient client;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('resonia-remote-');
    take = File('${dir.path}/take.m4a')..writeAsBytesSync([1, 2, 3]);
    client = SupabaseClient(
      'http://127.0.0.1:9',
      'test-key',
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
  });
  tearDown(() async {
    await client.dispose();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  SupabaseChoirRemote remote(
    MockClientHandler handler, {
    Duration timeout = const Duration(seconds: 30),
  }) => SupabaseChoirRemote(
    client,
    functionsUrl: 'http://127.0.0.1:9/functions/v1',
    apiKey: 'test-key',
    httpClient: MockClient(handler),
    requestTimeout: timeout,
  );

  Future<BackendProblem> problemOf(SupabaseChoirRemote r) async {
    try {
      await r.upload('choir', RemoteMediaKind.take, take);
    } on ChoirBackendException catch (e) {
      return e.problem;
    }
    fail('upload should have been refused');
  }

  test('deleting an assignment asks the server for that one item', () async {
    http.Request? asked;
    final db = SupabaseClient(
      'http://127.0.0.1:9',
      'test-key',
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
      httpClient: MockClient((r) async {
        asked = r;
        return http.Response(
          'null',
          200,
          headers: {'content-type': 'application/json'},
          request: r,
        );
      }),
    );
    addTearDown(db.dispose);
    await SupabaseChoirRemote(
      db,
      functionsUrl: 'http://127.0.0.1:9/functions/v1',
      apiKey: 'test-key',
    ).deleteAssignment(
      Assignment(
        id: 'a1',
        choirId: 'c1',
        title: 'Gloria',
        parts: const [ChoirPart.alto],
        pieces: [
          AssignmentPiece(id: 'p1', title: 'Gloria', mode: PieceMode.lyrics),
        ],
        createdAt: DateTime.utc(2026, 12, 22),
      ),
    );
    expect(asked!.url.path, endsWith('/rpc/delete_item'));
    expect(jsonDecode(asked!.body), {
      'c': 'c1',
      'k': 'assignment',
      'item_id': 'a1',
    });
  });

  group('a choir read from', () {
    /// A server answering from [tables]; a table it lacks is refused the
    /// way PostgREST does.
    Future<(SupabaseChoirRemote, List<String>)> server(
      Map<String, List<Map<String, Object?>>> tables,
    ) async {
      final asked = <String>[];
      final db = SupabaseClient(
        'http://127.0.0.1:9',
        'test-key',
        authOptions: const AuthClientOptions(
          autoRefreshToken: false,
          authFlowType: AuthFlowType.implicit,
        ),
        httpClient: MockClient((r) async {
          final table = r.url.pathSegments.last;
          asked.add(table);
          final rows = tables[table];
          final single = (r.headers['accept'] ?? r.headers['Accept'] ?? '')
              .contains('object');
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(
                rows == null
                    ? {
                        'code': 'PGRST205',
                        'message': "Could not find the table 'public.$table'",
                      }
                    : single
                    ? rows.single
                    : rows,
              ),
            ),
            rows == null ? 404 : 200,
            headers: {'content-type': 'application/json; charset=utf-8'},
            request: r,
          );
        }),
      );
      addTearDown(db.dispose);
      return (
        SupabaseChoirRemote(
          db,
          functionsUrl: 'http://127.0.0.1:9/functions/v1',
          apiKey: 'test-key',
        ),
        asked,
      );
    }

    const created = '2026-12-22T09:00:00.000Z';
    final piece = {
      'id': 'p1',
      'title': 'Gloria',
      'mode': 'lyrics',
      'fromMeasure': 5,
      'toMeasure': 8,
      'sectionNote': '',
      'withAccompaniment': false,
      'midiReferenceId': null,
      'voicing': 'SATB',
    };
    Map<String, Object?> assignment(Map<String, Object?> piece) => {
      'kind': 'assignment',
      'body': {
        'id': 'a1',
        'choirId': 'c1',
        'title': 'Hafta 1',
        'parts': ['alto'],
        'pieces': [piece],
        'createdAt': created,
        'note': '',
        'dueAt': null,
        'maxRecordingSeconds': 120,
      },
    };
    final base = {
      'choirs': [
        {
          'id': 'c1',
          'name': 'Koro',
          'conductor_id': 'u1',
          'created_at': created,
        },
      ],
      'members': <Map<String, Object?>>[],
      'media': <Map<String, Object?>>[],
      'submissions': <Map<String, Object?>>[],
      'feedback': <Map<String, Object?>>[],
    };

    test('a server without works: no counter, everything else', () async {
      final (r, _) = await server({
        ...base,
        'choir_items': [assignment(piece)],
      });
      final snap = await r.pull('c1');
      expect(snap.version, isNull);
      expect(snap.works, isEmpty);
      expect(snap.assignments.single.pieces.single.workId, isNull);
      expect(await r.version('c1'), isNull);
    });

    test('a server with works; kinds of a later app are skipped', () async {
      final (r, asked) = await server({
        ...base,
        'choir_versions': [
          {'n': 41},
        ],
        'choir_items': [
          assignment({...piece, 'workId': 'w1', 'later': true}),
          {
            'kind': 'work',
            'body': {
              'id': 'w1',
              'choirId': 'c1',
              'title': 'Gloria',
              'folder': 'Gloria',
              'createdAt': created,
              'midiIds': <String>[],
              'resourceIds': <String>[],
              'later': 1,
            },
          },
          {
            'kind': 'season',
            'body': {'id': 's1', 'choirId': 'c1'},
          },
        ],
      });
      final snap = await r.pull('c1');
      expect(snap.version, 41);
      expect(asked.first, 'choir_versions', reason: 'read before the rows');
      expect(snap.works.single.title, 'Gloria');
      expect(snap.assignments.single.pieces.single.workId, 'w1');
    });
  });

  test('a gateway error page is a plain refusal, not a crash', () async {
    final r = remote(
      (_) async => http.Response('<html>502 Bad Gateway</html>', 502),
    );
    expect(await problemOf(r), BackendProblem.unknown);
  });

  test('an answer that is not a JSON object is refused the same way', () async {
    for (final body in ['[]', 'ok', '"text"']) {
      final r = remote((_) async => http.Response(body, 200));
      expect(await problemOf(r), BackendProblem.unknown, reason: body);
    }
  });

  test('known refusals keep their meaning', () async {
    expect(
      await problemOf(
        remote(
          (_) async => http.Response('{"error":"drive not connected"}', 409),
        ),
      ),
      BackendProblem.driveMissing,
    );
    expect(
      await problemOf(remote((_) async => http.Response('', 403))),
      BackendProblem.notAllowed,
    );
  });

  test('a stalled request ends as "no connection"', () async {
    final never = Completer<http.Response>();
    final r = remote(
      (_) => never.future,
      timeout: const Duration(milliseconds: 50),
    );
    expect(await problemOf(r), BackendProblem.offline);
  });
}
