// ASTRA-01 design directions: the one learner and day every direction
// draws. Programme words come from the app's own data (programmeLevels,
// the pitch-pair prompt, the first clap rhythm); the learner's numbers are a
// sample scenario, never measured student data. Prototype code: it lives
// under test/ and nothing in lib/ imports it.
import 'package:flutter/material.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';

/// One screen of a direction, drawn for a brightness.
typedef AstraScreen = ({
  String slug,
  String label,
  Widget Function(Brightness brightness) build,
});

/// A design direction: its name, its one idea and its six screens in the
/// shared order (Today, Exercises, listening round, voice or clap round,
/// result, Progress).
class AstraDirection {
  const AstraDirection({
    required this.id,
    required this.name,
    required this.idea,
    required this.screens,
  });

  /// "A", "B" or "C": the output folder.
  final String id;
  final String name;

  /// The layout and interaction idea in one sentence (board caption).
  final String idea;
  final List<AstraScreen> screens;
}

/// The phone every screen is drawn on: an iPhone 14/15 logical size with
/// its safe areas.
const astraPhone = Size(390, 844);
const astraSafeTop = 47.0;
const astraSafeBottom = 34.0;

/// State of a programme step on the scenario's day.
enum SceneStepState { cleanOnce, next, notStarted, optional, locked }

/// A Level 1 step as the scenario sees it.
typedef SceneStep = ({
  String title,
  String subtitle,
  SceneStepState state,
  StepSound sound,
});

/// What a step sounds like, for previews that never show an answer.
enum StepSound { twoNotes, beats, melody, voice, check }

/// Day two of a new learner who wants the conservatory exam. Yesterday she
/// did the first lesson (7 of 8, a first clean day) and the breath guide.
/// Today, Exercises and the rounds are drawn before today's lesson; the
/// result and Progress after it (7 of 8 again: the step's second clean day,
/// so the step is done; the level check needs one more such step).
abstract final class Scene {
  static const learner = 'Ayşe';
  static const dateLabel = 'Cuma, 30 Ekim';
  static const dailyMinutes = 10;

  /// Practice days in a row before and after today's session.
  static const streakBefore = 1;
  static const streakAfter = 2;
  static const weekAnswers = 16;

  /// Monday first; Thursday and Friday practised (8 answers each).
  static const weekDays = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];
  static const weekCounts = [0, 0, 0, 8, 8, 0, 0];
  static const todayIndex = 4;

  static PackageLevel get level => programmeLevels.first;
  static LearningPackage get package => packageOfLevel(level);
  static int get levelCount => programmeLevels.length;
  static List<LearningPackage> get packages => learningPackages;

  /// Level 1's steps in programme order, with the scenario's states.
  static List<SceneStep> get steps {
    final out = <SceneStep>[];
    for (final s in level.steps) {
      final kind = s.task?.kind;
      final sound = s.isCheck
          ? StepSound.check
          : switch (kind) {
              PackageTaskKind.pitchPair => StepSound.twoNotes,
              PackageTaskKind.rhythm => StepSound.beats,
              PackageTaskKind.sing => StepSound.voice,
              _ => StepSound.melody,
            };
      final state = s.isCheck
          ? SceneStepState.locked
          : kind == PackageTaskKind.sing
          ? SceneStepState.optional
          : out.isEmpty
          ? SceneStepState.cleanOnce
          : out.length == 1
          ? SceneStepState.next
          : SceneStepState.notStarted;
      out.add((
        title: s.title,
        subtitle: s.subtitle,
        state: state,
        sound: sound,
      ));
    }
    return out;
  }

  /// Today's route for the exam goal at 10 minutes on day two: the lesson
  /// (step 1's second day), the breath guide, then the clap echo.
  static const todaySteps = [
    (
      kind: 'Ders',
      title: 'İki sesin yönünü bul',
      note: 'İkinci gün · başka örneklerle',
      minutes: 4,
    ),
    (kind: 'Nefes', title: 'Nefes', note: 'Mikrofonsuz · puansız', minutes: 2),
    (
      kind: 'Ritim',
      title: 'Alkışla ritim',
      note: 'Dört dörtlük · mikrofonla',
      minutes: 3,
    ),
  ];

  // The listening round: the programme's own words.
  static const listenTitle = 'İki sesin yönünü bul';
  static const listenPrompt = 'İkinci nota daha tiz mi, daha pes mi?';
  static const optionUp = 'Daha tiz';
  static const optionDown = 'Daha pes';
  static const listenItem = 4;
  static const listenItems = 8;

  /// Item 4 was lower; the learner said higher.
  static const answeredUp = true;
  static const correctUp = false;

  // The round's result: 7 of 8, item 4 wrong, the second clean day: step 1
  // is done (two clean rounds on two days); Level 1 has 5 required steps
  // and its check opens when 2 of them are done.
  static const resultRight = 7;
  static const wrongItem = 4;
  static const cleanDaysNeeded = 2;
  static const requiredSteps = 5;
  static const stepsDoneAfter = 1;
  static const checkNeeds = 2;
  static const nextAfterResult = 'Nefes';

  /// Per item: whether the second note was higher, and whether the answer
  /// was right (a sample; the app draws its own items).
  static const items = [
    (up: true, right: true),
    (up: false, right: true),
    (up: false, right: true),
    (up: false, right: false),
    (up: true, right: true),
    (up: true, right: true),
    (up: false, right: true),
    (up: true, right: true),
  ];

  // The clap round: the ladder's first rhythm, mid-take.
  static ClapRhythm get clap => clapLadder.first;
  static const clapsHeard = 2;

  /// Sample offsets (ms) of the claps heard so far: a mock listener's
  /// numbers, drawn to show the layout, not a measurement.
  static const clapOffsetsMs = [-18, 34];

  // The unscored singing step of Level 1 (direction C draws it).
  static String get singTitle => level.singStep!.title;
  static const singTarget = 'Do';
  static const singOctave = 4;

  /// A sample live reading: 30 cents under the target, right octave. The
  /// step shows it and scores nothing.
  static const singCents = -30;

  // Progress after today's lesson. Programme rounds do not feed the four
  // axes today (trainer_store.dart, stats_tab.dart), so every axis is
  // unmeasured, each for its own reason, worded as the learner reads it.
  static const axes = [
    (
      name: 'Kulak',
      status: 'Ölçülmedi',
      reason: 'Serbest dinleme turunda 10 cevaptan sonra ilk değer',
    ),
    (
      name: 'Ritim',
      status: 'Ölçülmüyor',
      reason: 'Mikrofonla alkış cihazda doğrulanmadı',
    ),
    (
      name: 'Hafıza',
      status: 'Ölçülmüyor',
      reason: 'Ezgi yankısı cihazda doğrulanmadı',
    ),
    (name: 'Ses', status: 'Ölçülmedi', reason: 'Ses aralığı testi yapılmadı'),
  ];
}
