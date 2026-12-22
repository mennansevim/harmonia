import 'dart:typed_data';

/// Bounded little-endian PCM16 accumulation. A truncated or overflowed
/// stream cannot become a shorter, apparently valid recording.
class LivePcmBuffer {
  LivePcmBuffer({required this.maxBytes}) {
    if (maxBytes <= 0 || maxBytes.isOdd) {
      throw ArgumentError('PCM16 budget must contain whole samples');
    }
  }

  final int maxBytes;
  final _buffer = BytesBuilder();
  int? _carry;
  bool _invalid = false;

  void reset() {
    _buffer.clear();
    _carry = null;
    _invalid = false;
  }

  void invalidate() => _invalid = true;

  Uint8List append(Uint8List chunk) {
    if (_invalid) throw const FormatException('Invalid PCM stream');
    if (_buffer.length + (_carry == null ? 0 : 1) + chunk.length > maxBytes) {
      invalidate();
      throw const FormatException('PCM stream exceeds budget');
    }
    var bytes = chunk;
    if (_carry != null) {
      bytes = Uint8List(chunk.length + 1)
        ..[0] = _carry!
        ..setRange(1, chunk.length + 1, chunk);
      _carry = null;
    }
    final even = bytes.length & ~1;
    if (even < bytes.length) _carry = bytes[even];
    final complete = Uint8List.sublistView(bytes, 0, even);
    _buffer.add(complete);
    return complete;
  }

  Uint8List finish() {
    if (_invalid || _carry != null || _buffer.length == 0) {
      invalidate();
      throw const FormatException('Incomplete PCM stream');
    }
    return _buffer.takeBytes();
  }
}
