import 'package:flutter/widgets.dart';

import '../../application/coach_service.dart';
import '../../application/practice_reminder.dart';
import '../../application/research_log.dart';
import '../../application/result_history.dart';
import '../../domain/audio/audio_session_port.dart';
import '../../infrastructure/audio/orphan_audio_cleaner.dart';
import '../../infrastructure/audio/welcome_sound.dart';
import '../../infrastructure/storage/file_review_pilot_log.dart';
import '../audio/trainer_audio.dart';
import '../domain/kept_takes.dart';
import '../state/trainer_store.dart';

/// App-wide trainer services, placed above the navigator. Widgets using
/// [of] rebuild when the store changes, including the const tab bodies.
class TrainerScope extends InheritedNotifier<TrainerStore> {
  const TrainerScope({
    super.key,
    required TrainerStore store,
    required this.audio,
    this.reminders,
    this.history,
    this.research,
    this.reviewPilot,
    this.purgeTempAudio,
    this.coach,
    this.keptTakes,
    this.liveAudio = true,
    this.audioSession,
    this.welcome,
    required super.child,
  }) : super(notifier: store);

  TrainerStore get store => notifier!;
  final TrainerAudio audio;
  final PracticeReminderCoordinator? reminders;
  final ResultHistoryRepository? history;

  /// The opt-in research log; null where the app runs without one.
  final ResearchLog? research;
  final FileReviewPilotLog? reviewPilot;

  /// "Delete my data" for recordings still in the temp folder.
  final Future<OrphanCleanupReport> Function()? purgeTempAudio;

  /// AI explanation of the progress card; null without a server (the card
  /// then shows only the app's own text).
  final CoachService? coach;

  /// Melody-echo takes the learner chose to keep on this device (P3);
  /// null hides "keep this take" and the two-takes card.
  final KeptTakeStore? keptTakes;

  /// False in widget tests: choir screens must not open real microphones.
  final bool liveAudio;

  /// The platform audio session (R12). Null where none is wired (widget
  /// tests): a screen that must watch interruptions then does not start.
  final AudioSessionPort? audioSession;

  /// The greeting at launch; Settings offers its switch only when this
  /// build carries the recording.
  final WelcomeSound? welcome;

  static TrainerScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TrainerScope>()!;

  /// Null where the trainer is not part of the tree (choir-only tests).
  static TrainerScope? maybeRead(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TrainerScope>();

  /// Lookup without a rebuild dependency; safe in initState.
  static TrainerScope read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TrainerScope>()!;

  @override
  bool updateShouldNotify(covariant TrainerScope oldWidget) =>
      super.updateShouldNotify(oldWidget) ||
      audio != oldWidget.audio ||
      reviewPilot != oldWidget.reviewPilot ||
      reminders != oldWidget.reminders;
}
