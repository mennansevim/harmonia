import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:resonia/infrastructure/audio/natural_clip_completion.dart';

void main() {
  test('play settling is not completion after pause or stop', () async {
    final states = StreamController<ProcessingState>();
    final result = confirmNaturalClipCompletion(
      states: states.stream,
      play: () async {
        states.add(ProcessingState.ready);
        states.add(ProcessingState.idle);
      },
      eventDeliveryGrace: Duration.zero,
    );
    await expectLater(result, throwsStateError);
    expect(states.hasListener, isFalse);
    await states.close();
  });

  test(
    'allows completion event before or after the play acknowledgement',
    () async {
      for (final eventFirst in [true, false]) {
        final states = StreamController<ProcessingState>();
        final acknowledgement = Completer<void>();
        final result = confirmNaturalClipCompletion(
          states: states.stream,
          play: () => acknowledgement.future,
        );
        if (eventFirst) {
          states.add(ProcessingState.completed);
          await Future<void>.delayed(Duration.zero);
          acknowledgement.complete();
        } else {
          acknowledgement.complete();
          await Future<void>.delayed(Duration.zero);
          states.add(ProcessingState.completed);
        }
        await result;
        expect(states.hasListener, isFalse);
        await states.close();
      }
    },
  );

  test('play error wins even if a completed state is reported', () async {
    final states = StreamController<ProcessingState>();
    final result = confirmNaturalClipCompletion(
      states: states.stream,
      play: () async {
        states.add(ProcessingState.completed);
        throw StateError('fake play error');
      },
    );
    await expectLater(result, throwsStateError);
    expect(states.hasListener, isFalse);
    await states.close();
  });
}
