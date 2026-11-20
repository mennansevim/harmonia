import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/analytics/product_event.dart';
import '../infrastructure/storage/json_file_store.dart';
import '../trainer/home/daily_route.dart';
import '../trainer/state/trainer_store.dart';

abstract interface class ResearchPersistence {
  Future<Map<String, Object?>?> read();
  Future<void> write(Map<String, Object?> document);
  Future<void> delete();
}

class FileResearchPersistence implements ResearchPersistence {
  final _store = JsonFileStore(
    getApplicationSupportDirectory,
    'research_log',
    maxBytes: 1 << 20,
  );
  @override
  Future<Map<String, Object?>?> read() => _store.read();
  @override
  Future<void> write(Map<String, Object?> document) => _store.write(document);
  @override
  Future<void> delete() => _store.delete();
}

class MemoryResearchPersistence implements ResearchPersistence {
  Map<String, Object?>? document;
  @override
  Future<Map<String, Object?>?> read() async => document;
  @override
  Future<void> write(Map<String, Object?> document) async =>
      this.document = document;
  @override
  Future<void> delete() async => document = null;
}

/// Opt-in practice log for research (ANALYTICS-02). Off until the person
/// turns it on in Settings. While on, validated [ProductEvent]s are kept in
/// a file on this device beside a random research code. Nothing is sent:
/// there is no network sink, and sharing the file would be a separate,
/// explicit step. Turning it off, or "Delete my data", removes the file and
/// the code.
class ResearchLog extends ChangeNotifier {
  ResearchLog(
    this.persistence, {
    DateTime Function()? clock,
    Random? random,
    this.capacity = 2000,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure() {
    _sessionId = _hex(16);
  }

  static const schema = 1;

  final ResearchPersistence persistence;
  final DateTime Function() _clock;
  final Random _random;

  /// Oldest events are dropped beyond this.
  final int capacity;

  bool loaded = false;
  bool _consent = false;
  bool get consent => _consent;

  /// Random code made when consent is given; not derived from the device,
  /// the account or the name. Null while the log is off.
  String? researchId;

  late final String _sessionId;
  final _events = <Map<String, Object?>>[];
  List<Map<String, Object?>> get events => List.unmodifiable(_events);

  Future<void> _pending = Future.value();

  String _hex(int bytes) {
    final b = StringBuffer();
    for (var i = 0; i < bytes; i++) {
      b.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return b.toString();
  }

  Future<void> load() async {
    try {
      final doc = await persistence.read();
      if (doc != null && doc['schema'] == schema && doc['consent'] == true) {
        final id = doc['researchId'];
        final rows = doc['events'];
        if (id is String && rows is List) {
          _consent = true;
          researchId = id;
          _events.addAll(rows.whereType<Map<String, Object?>>());
        }
      }
    } on FormatException {
      // An unreadable log is not consent: stay off, write nothing.
    } catch (_) {}
    loaded = true;
    notifyListeners();
  }

  Future<void> _write() {
    final doc = {
      'schema': schema,
      'consent': true,
      'researchId': researchId,
      'events': List.of(_events),
    };
    return _pending = _pending
        .then((_) => persistence.write(doc))
        .catchError((Object _) {});
  }

  /// Turning it off deletes what was kept.
  Future<void> setConsent(bool on) async {
    if (on == _consent) return;
    if (!on) return clear();
    _consent = true;
    researchId = _hex(16);
    notifyListeners();
    await _write();
  }

  /// Keeps one event when the log is on; a malformed one is dropped.
  void record(
    ProductEventName name, [
    Map<String, Object?> properties = const {},
  ]) {
    if (!_consent) return;
    final ProductEvent event;
    try {
      event = ProductEvent(
        name: name,
        sessionId: _sessionId,
        occurredAt: _clock(),
        properties: properties,
      );
    } on ArgumentError {
      return;
    }
    if (_events.length >= capacity) _events.removeAt(0);
    _events.add(event.toJson());
    _write();
  }

  /// Consent off, code and events gone, file removed.
  Future<void> clear() async {
    _consent = false;
    researchId = null;
    _events.clear();
    _seen.clear();
    notifyListeners();
    await (_pending = _pending
        .then((_) => persistence.delete())
        .catchError((Object _) {}));
  }

  // Daily steps

  final _seen = <String>{};
  bool _primed = false;

  Set<String> _doneToday(TrainerStore store) {
    final day = dayKey(store.now);
    return {
      if (store.breathedToday) '$day/breath',
      if (store.reviewedToday) '$day/review',
      if (store.sessionToday) '$day/lesson',
      if (store.echoedToday) '$day/echo',
      if (store.voicedToday) '$day/voice',
    };
  }

  /// Call on every change of [store]: logs a step of today's route the first
  /// time it shows as done. Steps already done when watching began are not
  /// logged again.
  void observe(TrainerStore store) {
    if (!store.loaded || store.loadFailed) return;
    final done = _doneToday(store);
    if (!_primed) {
      _primed = true;
      _seen.addAll(done);
      return;
    }
    for (final key in done.difference(_seen)) {
      _seen.add(key);
      record(ProductEventName.routeStepFinished, {'step': key.split('/').last});
    }
  }

  /// The route goal chosen in onboarding, as an allow-listed token.
  void onboardingFinished(TrainerStore store) => record(
    ProductEventName.onboardingFinished,
    {'goal': PracticeGoalInfo.fromId(store.answers['goal'])?.id},
  );
}
