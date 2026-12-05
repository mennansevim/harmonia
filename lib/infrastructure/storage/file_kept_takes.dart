import 'dart:io';

import '../../trainer/domain/kept_takes.dart';
import '../audio/pcm16_wav.dart';
import 'json_file_store.dart';
import 'review_pilot_mobile_directory.dart';

/// Kept melody-echo takes in a private folder kept out of device backups
/// ([resolveKeptTakesMobileDirectory]; never the temporary folder the
/// orphan-audio cleaner empties, never a shared or cloud path).
/// An index document lists the takes; each take is one mono PCM16 WAV.
/// Operations are serialized. Nothing here uploads anything.
class FileKeptTakeStore extends KeptTakeStore {
  FileKeptTakeStore({Future<Directory> Function()? directory})
    : _base = directory ?? resolveKeptTakesMobileDirectory {
    _index = JsonFileStore(_folder, 'index', maxBytes: 64 << 10);
  }

  final Future<Directory> Function() _base;
  late final JsonFileStore _index;
  Future<void> _tail = Future.value();

  Future<Directory> _folder() async {
    final dir = Directory('${(await _base()).path}/kept_takes');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _wav(String id) async {
    if (!RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(id)) {
      throw const KeptTakeException(KeptTakeFailure.missing, 'id');
    }
    return File('${(await _folder()).path}/$id.wav');
  }

  Future<T> _serial<T>(Future<T> Function() action) {
    final run = _tail.then((_) => action());
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<List<KeptTake>> _read() async {
    Map<String, Object?>? doc;
    try {
      doc = await _index.read();
    } catch (_) {
      // A broken index hides the takes; it never deletes audio by itself.
      return [];
    }
    final takes = doc?['takes'];
    if (takes is! List) return [];
    return sortedTakes([for (final t in takes) ?KeptTake.fromJson(t)]);
  }

  Future<void> _writeIndex(List<KeptTake> takes) => _index.write({
    'schemaVersion': KeptTake.schemaVersion,
    'takes': [for (final t in takes) t.toJson()],
  });

  @override
  Future<List<KeptTake>> list() => _serial(() async {
    final takes = await _read();
    // Only takes whose audio is still there.
    return [
      for (final t in takes)
        if (await (await _wav(t.id)).exists()) t,
    ];
  });

  @override
  Future<void> keep(KeptTake take, List<double> samples) => _serial(() async {
    final file = await _wav(take.id);
    try {
      final wav = Pcm16Wav(
        sampleRateHz: take.sampleRateHz,
        samples: [for (final s in samples) s.clamp(-1.0, 1.0)],
      );
      await file.writeAsBytes(wav.encode(), flush: true);
      final takes = await _read();
      await _writeIndex([
        for (final t in takes)
          if (t.id != take.id) t,
        take,
      ]);
      notifyListeners();
    } catch (e) {
      // No half-kept take: the audio goes when the index could not list it.
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
      throw KeptTakeException(KeptTakeFailure.storage, e);
    }
  });

  @override
  Future<List<double>> samples(String id) => _serial(() async {
    try {
      final file = await _wav(id);
      return Pcm16Wav.decode(await file.readAsBytes()).samples;
    } on KeptTakeException {
      rethrow;
    } catch (e) {
      throw KeptTakeException(KeptTakeFailure.missing, e);
    }
  });

  @override
  Future<void> delete(String id) => _serial(() async {
    final takes = await _read();
    await _writeIndex([
      for (final t in takes)
        if (t.id != id) t,
    ]);
    final file = await _wav(id);
    if (await file.exists()) await file.delete();
    notifyListeners();
  });

  @override
  Future<void> deleteAll() => _serial(() async {
    final Directory dir;
    try {
      dir = await _folder();
    } on StateError {
      // No private folder on this platform: nothing could have been kept.
      return;
    }
    if (await dir.exists()) await dir.delete(recursive: true);
    notifyListeners();
  });
}
