/// Serializes player setup and resource cleanup, not playback duration.
/// New requests and stops invalidate setup that has not started playback.
class ClipPlaybackQueue {
  Future<void> _tail = Future.value();
  Future<void>? _closing;
  int _revision = 0;

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<T> prepare<T>(Future<T> Function(void Function()) action) {
    final revision = ++_revision;
    void requireCurrent() {
      if (revision != _revision || _closing != null) {
        throw StateError('Clip playback request no longer current');
      }
    }

    return _enqueue(() {
      requireCurrent();
      return action(requireCurrent);
    });
  }

  Future<void> stop(Future<void> Function() action) {
    if (_closing case final closing?) return closing;
    _revision++;
    return _enqueue(action);
  }

  Future<void> close(Future<void> Function() action) =>
      _closing ??= _enqueue(action);
}
