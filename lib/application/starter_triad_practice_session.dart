import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/audio/audio_capture.dart';
import '../domain/perception/starter_triad_round.dart';
import 'starter_triad_practice.dart';

enum StarterTriadPhase {
  waiting,
  playing,
  canAnswer,
  answered,
  complete,
  stopping,
  failed,
  closed,
}

/// Private QA only. No automatic playback, microphone or progress writes.
class StarterTriadPracticeSession extends ChangeNotifier {
  StarterTriadPracticeSession({required this.practice, required this._player})
    : _answers = List.filled(practice.round.questions.length, null);

  final StarterTriadPractice practice;
  final ReferenceClipPlayer _player;
  final List<StarterTriadQuality?> _answers;
  Future<void> _tail = Future<void>.value();
  Future<void>? _closing;
  Completer<void>? _cancelPlayback;
  int _epoch = 0;
  int _index = 0;
  bool _disposed = false;
  bool _cleanupBlocked = false;
  StarterTriadPhase _phase = StarterTriadPhase.waiting;

  StarterTriadPhase get phase => _phase;
  int get index => _index;
  bool get needsCleanup => _cleanupBlocked;
  bool get canPlay =>
      _closing == null &&
      !_disposed &&
      !_cleanupBlocked &&
      const {
        StarterTriadPhase.waiting,
        StarterTriadPhase.canAnswer,
        StarterTriadPhase.failed,
      }.contains(_phase);

  ({int correct, int total, bool meetsPracticeTarget})? get score =>
      _phase == StarterTriadPhase.complete
      ? practice.round.score(_answers)
      : null;

  Future<T> _queue<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  void _set(StarterTriadPhase phase) {
    _phase = phase;
    if (!_disposed) notifyListeners();
  }

  bool _current(int epoch) => _closing == null && !_disposed && epoch == _epoch;

  Future<void> play() async {
    if (!canPlay) return;
    final epoch = ++_epoch;
    final cancel = _cancelPlayback = Completer<void>();
    _set(StarterTriadPhase.playing);
    try {
      final handle = await _queue(() async {
        if (!_current(epoch)) return null;
        final handle = await _player.playWav(practice.wavForQuestion(_index));
        handle.completed.ignore();
        return handle;
      });
      if (!_current(epoch) || handle == null) return;
      await Future.any([
        handle.completed,
        cancel.future,
      ]).timeout(const Duration(seconds: 15));
      if (_current(epoch)) _set(StarterTriadPhase.canAnswer);
    } catch (_) {
      if (!_current(epoch)) return;
      try {
        await _queue(_player.stop);
      } catch (_) {
        if (_current(epoch)) _cleanupBlocked = true;
      } finally {
        if (_current(epoch)) _set(StarterTriadPhase.failed);
      }
    } finally {
      if (identical(_cancelPlayback, cancel)) _cancelPlayback = null;
    }
  }

  bool answer(StarterTriadQuality choice) {
    if (_phase != StarterTriadPhase.canAnswer ||
        !practice.round.level.options.contains(choice)) {
      return false;
    }
    _answers[_index] = choice;
    _set(StarterTriadPhase.answered);
    return true;
  }

  void next() {
    if (_phase != StarterTriadPhase.answered) return;
    if (_index == _answers.length - 1) {
      _set(StarterTriadPhase.complete);
    } else {
      _index++;
      _set(StarterTriadPhase.waiting);
    }
  }

  void _invalidatePlayback() {
    _epoch++;
    final cancel = _cancelPlayback;
    _cancelPlayback = null;
    cancel?.complete();
  }

  /// For route exit/background interruption; incomplete audio is not counted.
  Future<void> stop() async {
    if (_closing != null ||
        !const {
          StarterTriadPhase.playing,
          StarterTriadPhase.canAnswer,
          StarterTriadPhase.failed,
        }.contains(_phase)) {
      return;
    }
    _invalidatePlayback();
    final epoch = _epoch;
    _set(StarterTriadPhase.stopping);
    try {
      await _queue(_player.stop);
      if (_current(epoch)) {
        _cleanupBlocked = false;
        _set(StarterTriadPhase.waiting);
      }
    } catch (_) {
      if (_current(epoch)) {
        _cleanupBlocked = true;
        _set(StarterTriadPhase.failed);
      }
    }
  }

  Future<void> close() {
    if (_closing case final pending?) return pending;
    _invalidatePlayback();
    final pending = _closing = _queue(_player.close);
    _set(StarterTriadPhase.closed);
    return pending;
  }

  @override
  void dispose() {
    _disposed = true;
    close().ignore();
    super.dispose();
  }
}
