import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/choir/domain/guided_practice_blocks.dart';
import 'package:resonia/teacher_review/review_catalog.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';
import 'package:resonia/trainer/koro/melody_echo_levels.dart';

void main() {
  setUp(() => Lang.use('tr'));

  test('every id is unique', () {
    final ids = [for (final i in buildReviewCatalog()) i.id];
    expect(ids.toSet().length, ids.length);
  });

  test('every programme step, check and consolidation is listed once', () {
    final ids = [for (final i in buildReviewCatalog()) i.id];
    for (final level in programmeLevels) {
      for (final step in level.steps) {
        expect(
          ids.where((id) => id == 'step.${step.id}').length,
          1,
          reason: step.id,
        );
      }
      expect(ids, contains('step.${consolidationOf(level).id}'));
    }
  });

  test('a check row offers each of its parts', () {
    final items = {for (final i in buildReviewCatalog()) i.id: i};
    for (final level in programmeLevels) {
      expect(
        items['step.${level.check.id}']!.parts.length,
        level.check.parts.length,
      );
    }
  });

  test('skill paths, echo melodies and both rhythm ladders are listed', () {
    final ids = buildReviewCatalog().map((i) => i.id).toSet();
    for (final kind in TrainerKind.values) {
      for (final node in trainerPaths[kind]!.nodes) {
        expect(ids, contains('node.${kind.id}.${node.id}'));
      }
    }
    for (final level in echoLevels) {
      for (final m in level.melodies) {
        expect(ids, contains('echo.${m.id}'));
      }
    }
    for (final p in rhythmLadderPatterns) {
      expect(ids, contains('rhythm-echo.${p.exercise.exercise.id}'));
    }
    for (final r in clapLadder) {
      expect(ids, contains('clap.${r.id}'));
    }
  });

  test('the programme keeps the app order: steps of a level, then checks', () {
    final items = buildReviewCatalog();
    final stepIds = [
      for (final i in items)
        if (i.id.startsWith('step.')) i.id.substring(5),
    ];
    final expected = [
      for (final level in programmeLevels) ...[
        for (final s in level.steps) s.id,
        consolidationOf(level).id,
      ],
    ];
    expect(stepIds, expected);
  });

  test('singing steps are marked as microphone steps', () {
    for (final i in buildReviewCatalog()) {
      if (i.id.startsWith('echo.') || i.id.startsWith('clap.')) {
        expect(i.input, ReviewInput.microphone, reason: i.id);
      }
    }
    final sing = programmeLevels
        .map((l) => l.singStep)
        .whereType<PackageStep>()
        .first;
    final row = buildReviewCatalog().firstWhere(
      (i) => i.id == 'step.${sing.id}',
    );
    expect(row.input, ReviewInput.microphone);
  });

  test('every guided choir block is on the board', () {
    final ids = {for (final i in buildReviewCatalog()) i.id};
    for (final b in allGuidedBlocks) {
      expect(ids, contains('guided.${b.id}'));
    }
  });

  test('left-out screens are named with a reason', () {
    expect(reviewExclusions, isNotEmpty);
    for (final e in reviewExclusions) {
      expect(e.reason, isNotEmpty);
    }
  });
}
