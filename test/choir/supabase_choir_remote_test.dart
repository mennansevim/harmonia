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
