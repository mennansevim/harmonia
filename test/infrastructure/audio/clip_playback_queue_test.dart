import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/audio/clip_playback_queue.dart';

void main() {
  for (final close in [false, true]) {
    test(
      '${close ? 'close' : 'stop'} during setup prevents late play',
      () async {
        final queue = ClipPlaybackQueue();
        final started = Completer<void>();
        final loaded = Completer<void>();
        final events = <String>[];
        final playing = queue.prepare((requireCurrent) async {
          events.add('load');
          started.complete();
          await loaded.future;
          requireCurrent();
          events.add('play');
        });
        final rejected = expectLater(playing, throwsStateError);
        await started.future;
        Future<void> clean() async => events.add('clean');
        final cleanup = close ? queue.close(clean) : queue.stop(clean);
        expect(events, ['load']);
        loaded.complete();
        await rejected;
        await cleanup;
        expect(events, ['load', 'clean']);
        if (close) {
          expect(queue.close(clean), same(cleanup));
          await expectLater(
            queue.prepare((_) async => events.add('play')),
            throwsStateError,
          );
          expect(events, ['load', 'clean']);
        } else {
          await queue.prepare((_) async => events.add('retry'));
          expect(events, ['load', 'clean', 'retry']);
        }
      },
    );
  }

  test('replacement invalidates an already loading request', () async {
    final queue = ClipPlaybackQueue();
    final started = Completer<void>();
    final loaded = Completer<void>();
    final first = queue.prepare((requireCurrent) async {
      started.complete();
      await loaded.future;
      requireCurrent();
      return 'first';
    });
    final rejected = expectLater(first, throwsStateError);
    await started.future;
    final second = queue.prepare((_) async => 'second');
    loaded.complete();
    await rejected;
    expect(await second, 'second');
  });

  test(
    'the completion guard becomes stale even after setup returned',
    () async {
      final queue = ClipPlaybackQueue();
      final requireCurrent = await queue.prepare((check) async => check);
      expect(requireCurrent, returnsNormally);
      await queue.stop(() async {});
      expect(requireCurrent, throwsStateError);
    },
  );
}
