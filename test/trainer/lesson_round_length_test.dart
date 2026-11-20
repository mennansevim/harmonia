import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/placement.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/quiz/quiz.dart';

void main() {
  test('a lesson round is 8, 6 or 5 questions by stated level', () {
    expect(lessonRoundLength(ExperienceLevel.beginner), 8);
    expect(lessonRoundLength(ExperienceLevel.some), 6);
    expect(lessonRoundLength(ExperienceLevel.experienced), 5);
    expect(lessonRoundLength(null), 8, reason: 'unstated counts as beginner');
  });

  test('checkpoints and the final exam keep their own length', () {
    final nodes = trainerPaths[TrainerKind.pitch]!.nodes;
    final checkpoint = nodes.firstWhere((n) => n.kind == NodeKind.checkpoint);
    final exam = nodes.firstWhere((n) => n.kind == NodeKind.finalExam);
    expect(QuizConfig.forNode(checkpoint).length, 12);
    expect(QuizConfig.forNode(exam).length, 20);
  });
}
