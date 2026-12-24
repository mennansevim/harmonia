import '../app/scope.dart';

/// Saved ladder step of [key], kept inside its [count] levels.
int storedDictationLevel(TrainerScope scope, String key, int count) {
  final v = scope.store.answers[key];
  return (v is int ? v : 0).clamp(0, count - 1);
}

/// Saves ladder step [level] of [key]; a step never goes back.
void saveDictationLevel(TrainerScope scope, String key, int level) {
  final v = scope.store.answers[key];
  if (v is int && v >= level) return;
  scope.store.answers[key] = level;
  scope.store.save();
}
