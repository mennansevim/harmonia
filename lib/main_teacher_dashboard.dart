/// Teacher review dashboard (REVIEW-01), the web build:
///
///   flutter run -d chrome -t lib/main_teacher_dashboard.dart
///   flutter build web -t lib/main_teacher_dashboard.dart
///
/// Every training screen of the app as one flat list; each opens the real
/// screen in a phone-sized frame. Progress and results live in memory only
/// (a reload starts clean); the teacher's order and notes stay in this
/// browser until exported. No account, server, payment or upload.
library;

import 'package:flutter/material.dart';

import 'application/result_history.dart';
import 'domain/lang.dart';
import 'teacher_review/teacher_dashboard.dart';
import 'trainer/audio/trainer_audio.dart';
import 'trainer/state/trainer_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Lang.use('tr');
  final store = TrainerStore(
    MemoryTrainerPersistence({'onboardingDone': true, 'setupDone': true}),
  );
  await store.load();
  runApp(
    TeacherDashboardApp(
      store: store,
      audio: TrainerAudio(),
      history: InMemoryResultHistory(),
    ),
  );
}
