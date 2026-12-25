import 'click_track.dart';

/// Notes one after another: what a listening question plays, before it is
/// decided which instrument sounds it.
class ToneClip {
  const ToneClip(this.tones, this.gapsAfter);

  /// Each note's pitch in Hz and its length in seconds.
  final List<(double, double)> tones;

  /// The silence after each note, in seconds.
  final List<double> gapsAfter;

  /// When note [index] starts, in seconds.
  double startOf(int index) {
    var at = 0.0;
    for (var i = 0; i < index; i++) {
      at += tones[i].$2 + gapsAfter[i];
    }
    return at;
  }

  /// The plain sine version (WAV bytes): what sounds without a renderer.
  List<int> sine() => renderToneSequence(tones, gapsAfter: gapsAfter).encode();
}

/// Sounds a clip as 16-bit mono WAV bytes at 48 kHz; null = it cannot, and
/// the clip stays a sine.
typedef ToneRenderer = Future<List<int>?> Function(ToneClip clip);

/// [clip] on [render]; the sine when there is no renderer, when it cannot
/// sound the clip, or when it fails (a question is never left silent).
Future<List<int>> soundOf(ToneClip clip, ToneRenderer? render) async {
  if (render == null) return clip.sine();
  try {
    return await render(clip) ?? clip.sine();
  } catch (_) {
    return clip.sine();
  }
}
