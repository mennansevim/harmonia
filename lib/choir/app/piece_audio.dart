import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../audio/audio_codec.dart';
import '../audio/wav_io.dart';
import '../data/choir_store.dart';
import '../domain/assignment.dart';
import '../domain/choir.dart';
import '../midi/midi_section.dart';
import '../midi/part_renderer.dart';
import '../midi/smf_reader.dart';

/// Renders the passage a piece asks for, off the UI thread; with [bars]
/// only those measures of it.
Future<RenderedPart> renderPiece({
  required ChoirStore store,
  required AssignmentPiece piece,
  required PartMix mix,
  (int, int)? bars,
}) async {
  final asset = store.reference(piece.midiReferenceId!)!;
  final bytes = await File(await store.ensureMedia(asset.id)).readAsBytes();
  return _renderOff(
    bytes,
    asset.trackParts,
    bars?.$1 ?? piece.fromMeasure,
    bars?.$2 ?? piece.toMeasure,
    mix,
    bars != null,
  );
}

/// The first and last measure of the passage [piece] asks for.
Future<(int, int)> barsOfPiece(ChoirStore store, AssignmentPiece piece) async {
  final id = piece.midiReferenceId!;
  final bytes = await File(await store.ensureMedia(id)).readAsBytes();
  return _barsOff(bytes, piece.fromMeasure, piece.toMeasure);
}

Future<(int, int)> _barsOff(Uint8List bytes, int? from, int? to) =>
    Isolate.run(() {
      final s = MidiSection.of(readSmf(bytes), from: from, to: to);
      return (s.fromMeasure, s.toMeasure);
    });

// Top level on purpose: a closure inside [renderPiece] would capture the
// store and fail at the isolate boundary.
Future<RenderedPart> _renderOff(
  Uint8List bytes,
  Map<int, ChoirPart> map,
  int? from,
  int? to,
  PartMix mix,
  bool heldNotes,
) => Isolate.run(() {
  final file = readSmf(bytes);
  return renderPart(
    file: file,
    section: MidiSection.of(file, from: from, to: to),
    trackParts: map,
    mix: mix,
    heldNotes: heldNotes,
  );
});

Future<Uint8List> encodeRendered(RenderedPart part) =>
    Isolate.run(() => encodeWav(part.samples, part.sampleRateHz));

Future<List<double>> peaksOfPart(RenderedPart part, int bars) =>
    Isolate.run(() => wavePeaks(part.samples, bars));

/// Empty when the outline cannot be read: not a WAV and no [codec] to open
/// it (a take sent as M4A comes back that way).
Future<List<double>> peaksOfFile(
  String path,
  int bars, {
  AudioCodec? codec,
}) async {
  if (path.endsWith('.wav')) return _peaksOfWav(path, bars);
  if (codec == null) return const [];
  final dir = await Directory.systemTemp.createTemp('choir-outline-');
  try {
    final wav = '${dir.path}/outline.wav';
    await codec.decodeToWav(path, wav);
    return await _peaksOfWav(wav, bars);
  } catch (_) {
    return const [];
  } finally {
    await dir.delete(recursive: true).catchError((Object _) => dir);
  }
}

Future<List<double>> _peaksOfWav(String path, int bars) async {
  final bytes = await File(path).readAsBytes();
  return Isolate.run(() {
    try {
      return wavePeaks(readWav(bytes).samples, bars);
    } on FormatException {
      return const <double>[];
    }
  });
}
