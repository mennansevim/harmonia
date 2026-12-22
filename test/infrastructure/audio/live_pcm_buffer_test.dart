import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/audio/live_pcm_buffer.dart';

void main() {
  test('arbitrary chunk splits keep byte order and whole samples', () {
    final buffer = LivePcmBuffer(maxBytes: 8);
    expect(buffer.append(Uint8List.fromList([1])), isEmpty);
    expect(buffer.append(Uint8List.fromList([2, 3, 4, 5])), [1, 2, 3, 4]);
    expect(buffer.append(Uint8List(0)), isEmpty);
    expect(buffer.append(Uint8List.fromList([6, 7, 8])), [5, 6, 7, 8]);
    expect(buffer.finish(), [1, 2, 3, 4, 5, 6, 7, 8]);
  });

  test('a mutable plugin buffer cannot change previously accepted bytes', () {
    final buffer = LivePcmBuffer(maxBytes: 4);
    final chunk = Uint8List.fromList([1, 2]);
    buffer.append(chunk);
    chunk[0] = 99;
    buffer.append(chunk);
    expect(buffer.finish(), [1, 2, 99, 2]);
  });

  test('overflow cannot be saved as the accepted prefix', () {
    final buffer = LivePcmBuffer(maxBytes: 4);
    buffer.append(Uint8List.fromList([1, 2, 3]));
    expect(
      () => buffer.append(Uint8List.fromList([4, 5])),
      throwsFormatException,
    );
    expect(() => buffer.append(Uint8List.fromList([4])), throwsFormatException);
    expect(buffer.finish, throwsFormatException);
    buffer.reset();
    buffer.append(Uint8List.fromList([7, 8]));
    expect(buffer.finish(), [7, 8]);
  });

  test('stream error invalidates even a complete prefix', () {
    final buffer = LivePcmBuffer(maxBytes: 4);
    buffer.append(Uint8List.fromList([1, 2]));
    buffer.invalidate();
    expect(buffer.finish, throwsFormatException);
  });

  test('empty and trailing half-sample cannot become WAV recordings', () {
    final buffer = LivePcmBuffer(maxBytes: 4);
    expect(buffer.finish, throwsFormatException);
    buffer.reset();
    buffer.append(Uint8List.fromList([1, 2, 3]));
    expect(buffer.finish, throwsFormatException);
  });
}
