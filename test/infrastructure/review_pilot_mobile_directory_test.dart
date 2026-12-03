import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/storage/file_review_pilot_log.dart';
import 'package:resonia/infrastructure/storage/review_pilot_mobile_directory.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('vocalart/review_pilot_storage');

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('uses only the prepared directory and waits for consent', () async {
    final directory = await Directory.systemTemp.createTemp('pilot-native-');
    addTearDown(() => directory.delete(recursive: true));
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls++;
      expect(call.method, 'getPrivateDirectory');
      expect(call.arguments, isNull);
      return directory.path;
    });
    final log = FileReviewPilotLog(resolveReviewPilotMobileDirectory);
    final at = DateTime.utc(2026, 12, 3);
    await expectLater(
      log.enroll(confirmed: false, participantCode: 'p1', at: at),
      throwsStateError,
    );
    expect(calls, 0);
    await log.enroll(confirmed: true, participantCode: 'p1', at: at);
    expect(await directory.list().length, 1);
    expect(calls, greaterThan(0));
  });

  test(
    'missing channel and native preparation errors never fall back',
    () async {
      await expectLater(
        resolveReviewPilotMobileDirectory(),
        throwsA(isA<MissingPluginException>()),
      );
      messenger.setMockMethodCallHandler(channel, (_) async {
        throw PlatformException(code: 'pilot_storage_unavailable');
      });
      await expectLater(
        resolveReviewPilotMobileDirectory(),
        throwsA(isA<PlatformException>()),
      );
    },
  );

  test('rejects empty, relative, root and nonexistent replies', () async {
    final directory = await Directory.systemTemp.createTemp('pilot-native-');
    addTearDown(() => directory.delete(recursive: true));
    for (final path in [
      null,
      '',
      'relative',
      '/',
      '${directory.path}/missing',
    ]) {
      messenger.setMockMethodCallHandler(channel, (_) async => path);
      await expectLater(resolveReviewPilotMobileDirectory(), throwsStateError);
    }
    expect(await directory.list().isEmpty, isTrue);
  });
}
