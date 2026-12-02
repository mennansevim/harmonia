/// Standalone design study (DESIGN-EX10): flutter run -t lib/exercise_gallery.dart
/// Ten layouts of the Exercises page on an in-memory store with sample
/// progress. No microphone, audio, account or saved data; the sample lessons
/// are seed data for looking at the layouts, not a learner's results.
library;

import 'package:flutter/material.dart';

import 'trainer/app/scope.dart';
import 'trainer/audio/trainer_audio.dart';
import 'trainer/domain/curriculum.dart';
import 'trainer/domain/trainers.dart';
import 'trainer/koro/exercise_designs/exercise_designs.dart';
import 'trainer/state/trainer_store.dart';
import 'trainer/ui/kit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ExerciseGalleryApp(store: await sampleExerciseStore()));
}

/// A memory store with a little sample progress so the layouts are not
/// empty: a few answers (which also make review cards due later) and a
/// range. Never saved anywhere.
Future<TrainerStore> sampleExerciseStore({DateTime Function()? clock}) async {
  final store = TrainerStore(
    MemoryTrainerPersistence({'onboardingDone': true, 'setupDone': true}),
    clock: clock,
  );
  await store.load();
  for (final (kind, count) in const [
    (TrainerKind.pitch, 4),
    (TrainerKind.interval, 2),
    (TrainerKind.chord, 1),
  ]) {
    for (final node in trainerPaths[kind]!.nodes.take(count)) {
      store.completeNode(node, 1);
    }
  }
  store.koroRange = '48-67';
  return store;
}

class ExerciseGalleryApp extends StatefulWidget {
  const ExerciseGalleryApp({
    super.key,
    required this.store,
    this.initial = ExerciseDesign.showcase,
  });
  final TrainerStore store;
  final ExerciseDesign initial;
  @override
  State<ExerciseGalleryApp> createState() => _ExerciseGalleryAppState();
}

class _ExerciseGalleryAppState extends State<ExerciseGalleryApp> {
  @override
  Widget build(BuildContext context) => TrainerScope(
    store: widget.store,
    audio: TrainerAudio.silent(),
    liveAudio: false,
    child: MaterialApp(
      title: 'Vocalart · Egzersiz tasarımları',
      debugShowCheckedModeBanner: false,
      theme: trainerTheme(),
      home: ExerciseDesignGallery(initial: widget.initial),
    ),
  );
}
