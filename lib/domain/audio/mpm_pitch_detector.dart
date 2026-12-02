import 'dart:math' as math;
import 'dart:typed_data';

/// McLeod pitch method (MPM), a line-for-line Dart port of pitchy 4.1.0's
/// `PitchDetector.findPitch` (MIT, Copyright 2018-2021 Ian Johnson), the core
/// the Agora Voice web range test runs on (PITCH-MPM-01).
///
/// Paper: McLeod & Wyvill, "A Smarter Way to Find Pitch". Autocorrelation
/// is done by FFT on a zero-padded buffer, the NSDF is normalised with the
/// running m'(tau), and the first key maximum at or above
/// [clarityThreshold] × the highest one is refined with a parabola.
///
/// Frame evidence only: a clear periodic frame is not proof of a singer, and
/// clarity is not a score.
class MpmPitchDetector {
  MpmPitchDetector(this.inputLength, {this.clarityThreshold = 0.9})
    : _fftSize = _ceilPow2(2 * inputLength) {
    if (inputLength < 1) throw ArgumentError.value(inputLength, 'inputLength');
    if (!clarityThreshold.isFinite ||
        clarityThreshold <= 0 ||
        clarityThreshold > 1) {
      throw ArgumentError.value(clarityThreshold, 'clarityThreshold');
    }
    _re = Float64List(_fftSize);
    _im = Float64List(_fftSize);
    _nsdf = Float64List(inputLength);
  }

  static const version = 'mpm-pitchy-4.1.0-port-1';

  final int inputLength;

  /// The paper's constant k.
  final double clarityThreshold;

  /// pitchy's `minVolumeDecibels` setter maps dB with `10 ** (db / 10)`;
  /// kept as is so -50 dB means the same absolute RMS floor as on the web.
  double minVolumeAbsolute = 0;
  set minVolumeDecibels(double db) {
    if (!db.isFinite || db > 0) throw ArgumentError.value(db, 'db');
    minVolumeAbsolute = math.pow(10, db / 10).toDouble();
  }

  final int _fftSize;
  late final Float64List _re;
  late final Float64List _im;
  late final Float64List _nsdf;

  /// Returns (pitch Hz, clarity); (0, 0) when nothing can be determined.
  (double, double) findPitch(List<double> input, int sampleRate) {
    if (input.length != inputLength) {
      throw ArgumentError('Input must have length $inputLength');
    }
    if (_belowMinimumVolume(input)) return (0, 0);
    _nsdfOf(input);
    final keys = _keyMaximumIndices(_nsdf);
    if (keys.isEmpty) return (0, 0);
    var nMax = double.negativeInfinity;
    for (final i in keys) {
      if (_nsdf[i] > nMax) nMax = _nsdf[i];
    }
    final index = keys.firstWhere((i) => _nsdf[i] >= clarityThreshold * nMax);
    final (refined, clarity) = _refine(index, _nsdf);
    return (sampleRate / refined, math.min(clarity, 1.0));
  }

  bool _belowMinimumVolume(List<double> input) {
    if (minVolumeAbsolute == 0) return false;
    var sum = 0.0;
    for (final x in input) {
      sum += x * x;
    }
    return math.sqrt(sum / input.length) < minVolumeAbsolute;
  }

  void _nsdfOf(List<double> input) {
    // Autocorrelation: |FFT(zero-padded x)|² then inverse FFT.
    for (var i = 0; i < _fftSize; i++) {
      _re[i] = i < input.length ? input[i] : 0;
      _im[i] = 0;
    }
    _fft(_re, _im, inverse: false);
    for (var i = 0; i < _fftSize; i++) {
      _re[i] = _re[i] * _re[i] + _im[i] * _im[i];
      _im[i] = 0;
    }
    _fft(_re, _im, inverse: true);
    for (var i = 0; i < inputLength; i++) {
      _nsdf[i] = _re[i] / _fftSize;
    }
    var m = 2 * _nsdf[0];
    var i = 0;
    for (; i < inputLength && m > 0; i++) {
      _nsdf[i] = 2 * _nsdf[i] / m;
      final a = input[i];
      final b = input[inputLength - i - 1];
      m -= a * a + b * b;
    }
    for (; i < inputLength; i++) {
      _nsdf[i] = 0;
    }
  }

  static List<int> _keyMaximumIndices(Float64List input) {
    final keys = <int>[];
    var looking = false;
    var max = double.negativeInfinity;
    var maxIndex = -1;
    for (var i = 1; i < input.length - 1; i++) {
      if (input[i - 1] <= 0 && input[i] > 0) {
        looking = true;
        maxIndex = i;
        max = input[i];
      } else if (input[i - 1] > 0 && input[i] <= 0) {
        looking = false;
        if (maxIndex != -1) keys.add(maxIndex);
      } else if (looking && input[i] > max) {
        max = input[i];
        maxIndex = i;
      }
    }
    return keys;
  }

  static (double, double) _refine(int index, Float64List data) {
    final x0 = index - 1.0, x1 = index.toDouble(), x2 = index + 1.0;
    final y0 = data[index - 1], y1 = data[index], y2 = data[index + 1];
    final a = y0 / 2 - y1 + y2 / 2;
    final b = -(y0 / 2) * (x1 + x2) + y1 * (x0 + x2) - (y2 / 2) * (x0 + x1);
    final c = (y0 * x1 * x2) / 2 - y1 * x0 * x2 + (y2 * x0 * x1) / 2;
    final xMax = -b / (2 * a);
    final yMax = a * xMax * xMax + b * xMax + c;
    return (xMax, yMax);
  }

  static int _ceilPow2(int v) {
    var size = 1;
    while (size < v) {
      size <<= 1;
    }
    return size;
  }

  /// In-place iterative radix-2 complex FFT; the inverse is unscaled.
  static void _fft(Float64List re, Float64List im, {required bool inverse}) {
    final n = re.length;
    for (var i = 1, j = 0; i < n; i++) {
      var bit = n >> 1;
      for (; j & bit != 0; bit >>= 1) {
        j ^= bit;
      }
      j ^= bit;
      if (i < j) {
        final tr = re[i];
        re[i] = re[j];
        re[j] = tr;
        final ti = im[i];
        im[i] = im[j];
        im[j] = ti;
      }
    }
    for (var len = 2; len <= n; len <<= 1) {
      final angle = (inverse ? 2 : -2) * math.pi / len;
      final wRe = math.cos(angle);
      final wIm = math.sin(angle);
      final half = len >> 1;
      for (var start = 0; start < n; start += len) {
        var curRe = 1.0;
        var curIm = 0.0;
        for (var k = 0; k < half; k++) {
          final a = start + k;
          final b = a + half;
          final tRe = re[b] * curRe - im[b] * curIm;
          final tIm = re[b] * curIm + im[b] * curRe;
          re[b] = re[a] - tRe;
          im[b] = im[a] - tIm;
          re[a] += tRe;
          im[a] += tIm;
          final nextRe = curRe * wRe - curIm * wIm;
          curIm = curRe * wIm + curIm * wRe;
          curRe = nextRe;
        }
      }
    }
  }
}
