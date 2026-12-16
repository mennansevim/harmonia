import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// A play request may settle on pause or stop. Strict QA needs a separate
/// completed-state signal from the same loaded clip before allowing answers.
Future<void> confirmNaturalClipCompletion({
  required Stream<ProcessingState> states,
  required Future<void> Function() play,
  Duration eventDeliveryGrace = const Duration(milliseconds: 250),
  Duration timeout = const Duration(seconds: 15),
}) async {
  final ended = Completer<void>();
  final subscription = states.listen(
    (state) {
      if (state == ProcessingState.completed && !ended.isCompleted) {
        ended.complete();
      }
    },
    onError: (Object error, StackTrace stack) {
      if (!ended.isCompleted) ended.completeError(error, stack);
    },
    onDone: () {
      if (!ended.isCompleted) {
        ended.completeError(StateError('Player state stream closed'));
      }
    },
  );
  try {
    await Future.wait<void>([
      ended.future,
      Future<void>.sync(play).then(
        (_) => ended.future.timeout(
          eventDeliveryGrace,
          onTimeout: () => throw StateError('Playback did not reach the end'),
        ),
      ),
    ], eagerError: true).timeout(timeout);
  } finally {
    await subscription.cancel();
  }
}
