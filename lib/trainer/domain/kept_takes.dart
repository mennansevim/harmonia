import 'package:flutter/foundation.dart';

/// "Hear two takes" (P3): a melody-echo take the learner chose to keep on
/// this device, so a later take of the very same melody can be heard right
/// after it. Listening only: a kept take is never analysed again, scored,
/// uploaded or turned into a progress figure. Off on the exam route.
class KeptTake {
  const KeptTake({
    required this.id,
    required this.melodyId,
    required this.melodyName,
    required this.contentVersion,
    required this.notes,
    required this.level,
    required this.recordedAt,
    required this.sampleRateHz,
  });

  static const schemaVersion = 1;

  final String id;

  /// The echo melody and its content version, so a changed melody shows.
  final String melodyId;
  final String melodyName;
  final String contentVersion;

  /// The melody exactly as it was placed (MIDI): same notes, same key.
  /// Singing it again replays these, never a newly placed copy.
  final List<int> notes;

  /// Echo level (0-based) the melody was sung at.
  final int level;

  /// Local time the take was kept.
  final DateTime recordedAt;
  final int sampleRateHz;

  /// Same melody, same content version and the same placed notes.
  bool sameConditions(KeptTake other) =>
      melodyId == other.melodyId &&
      contentVersion == other.contentVersion &&
      _sameNotes(notes, other.notes);

  /// Whether a round of [melodyId] at [notes] may join these takes.
  bool matches(String melodyId, String contentVersion, List<int> notes) =>
      this.melodyId == melodyId &&
      this.contentVersion == contentVersion &&
      _sameNotes(this.notes, notes);

  Map<String, Object?> toJson() => {
    'schema': schemaVersion,
    'id': id,
    'melodyId': melodyId,
    'melodyName': melodyName,
    'contentVersion': contentVersion,
    'notes': notes,
    'level': level,
    'recordedAt': recordedAt.toIso8601String(),
    'sampleRateHz': sampleRateHz,
  };

  /// Null for anything that is not a complete take of this schema.
  static KeptTake? fromJson(Object? json) {
    if (json is! Map) return null;
    if (json['schema'] != schemaVersion) return null;
    final id = json['id'], melodyId = json['melodyId'];
    final name = json['melodyName'], version = json['contentVersion'];
    final notes = json['notes'], level = json['level'];
    final at = DateTime.tryParse('${json['recordedAt']}');
    final rate = json['sampleRateHz'];
    if (id is! String ||
        melodyId is! String ||
        name is! String ||
        version is! String ||
        notes is! List ||
        notes.isEmpty ||
        notes.any((n) => n is! int) ||
        level is! int ||
        at == null ||
        rate is! int ||
        rate <= 0) {
      return null;
    }
    return KeptTake(
      id: id,
      melodyId: melodyId,
      melodyName: name,
      contentVersion: version,
      notes: List.unmodifiable(notes.cast<int>()),
      level: level,
      recordedAt: at,
      sampleRateHz: rate,
    );
  }
}

bool _sameNotes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// At most this many takes are kept: the first one and the latest.
const keptTakeLimit = 2;

/// What keeping a new take does to the kept ones.
sealed class KeepPlan {
  const KeepPlan();
}

/// Keep it; drop [replaces] first (the older "latest"), if any.
class KeepAllowed extends KeepPlan {
  const KeepAllowed({this.replaces});
  final String? replaces;
}

/// The kept takes are of another melody (or another placement of it): the
/// learner deletes them first, so two takes always share their conditions.
class KeepOtherMelody extends KeepPlan {
  const KeepOtherMelody(this.kept);
  final KeptTake kept;
}

/// The first kept take stays as the baseline; a new take beyond the limit
/// replaces the latest one, so the pair is always "first" and "now".
KeepPlan planKeep(
  List<KeptTake> kept, {
  required String melodyId,
  required String contentVersion,
  required List<int> notes,
}) {
  if (kept.isEmpty) return const KeepAllowed();
  final sorted = sortedTakes(kept);
  final first = sorted.first;
  if (!first.matches(melodyId, contentVersion, notes)) {
    return KeepOtherMelody(first);
  }
  if (sorted.length < keptTakeLimit) return const KeepAllowed();
  return KeepAllowed(replaces: sorted.last.id);
}

/// Oldest first.
List<KeptTake> sortedTakes(Iterable<KeptTake> takes) =>
    [...takes]..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

/// Why a take could not be kept or read.
enum KeptTakeFailure { storage, missing }

class KeptTakeException implements Exception {
  const KeptTakeException(this.failure, [this.detail]);
  final KeptTakeFailure failure;
  final Object? detail;
  @override
  String toString() => 'KeptTakeException($failure, $detail)';
}

/// Local storage of kept takes. Implementations keep audio on this device
/// only and must never upload it. Listeners hear every keep and delete.
abstract class KeptTakeStore with ChangeNotifier {
  /// Kept takes, oldest first; unreadable entries are left out.
  Future<List<KeptTake>> list();

  /// Stores [take] with its [samples]; throws [KeptTakeException] when the
  /// device cannot store it (nothing half-written is left).
  Future<void> keep(KeptTake take, List<double> samples);

  /// The samples of a kept take; throws [KeptTakeException] when gone.
  Future<List<double>> samples(String id);

  Future<void> delete(String id);

  /// Deletes every kept take (also used by "delete my data").
  Future<void> deleteAll();
}

/// In-memory store for tests and previews; nothing outlives the process.
class InMemoryKeptTakeStore extends KeptTakeStore {
  final Map<String, (KeptTake, List<double>)> _takes = {};

  /// Makes the next [keep] fail as a full device would.
  bool failNextKeep = false;

  @override
  Future<List<KeptTake>> list() async =>
      sortedTakes([for (final t in _takes.values) t.$1]);

  @override
  Future<void> keep(KeptTake take, List<double> samples) async {
    if (failNextKeep) {
      failNextKeep = false;
      throw const KeptTakeException(KeptTakeFailure.storage);
    }
    _takes[take.id] = (take, List.unmodifiable(samples));
    notifyListeners();
  }

  @override
  Future<List<double>> samples(String id) async {
    final t = _takes[id];
    if (t == null) throw const KeptTakeException(KeptTakeFailure.missing);
    return t.$2;
  }

  @override
  Future<void> delete(String id) async {
    _takes.remove(id);
    notifyListeners();
  }

  @override
  Future<void> deleteAll() async {
    _takes.clear();
    notifyListeners();
  }
}
