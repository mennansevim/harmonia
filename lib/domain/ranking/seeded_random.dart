import 'dart:math' as math;

/// A small fixed generator (mulberry32) so a seed gives the same numbers on
/// every device, platform and SDK version. `dart:math`'s [math.Random]
/// makes no such promise, and the daily challenge needs every learner to
/// hear the same items to compare them.
class SeededRandom implements math.Random {
  SeededRandom(int seed) : _state = seed & _mask;

  static const _mask = 0xFFFFFFFF;
  int _state;

  static int _imul(int a, int b) => (a * b) & _mask;

  int _next32() {
    _state = (_state + 0x6D2B79F5) & _mask;
    var t = _state;
    t = _imul(t ^ (t >> 15), t | 1);
    t = (t ^ (t + _imul(t ^ (t >> 7), t | 61))) & _mask;
    return (t ^ (t >> 14)) & _mask;
  }

  @override
  int nextInt(int max) {
    if (max <= 0 || max > 1 << 32) {
      throw RangeError.range(max, 1, 1 << 32, 'max');
    }
    return (_next32() * max) >> 32;
  }

  @override
  double nextDouble() => _next32() / 4294967296.0;

  @override
  bool nextBool() => _next32() & 1 == 1;
}
