import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/app/theme/resonia_theme.dart';
import 'package:resonia/domain/learning/skill_graph.dart';
import 'package:resonia/domain/models/learner_profile.dart';
import 'package:resonia/features/home/home_data.dart';
import 'package:resonia/features/home/skill_path.dart';

void main() {
  testWidgets('path rows and stage banners are keyed by node id', (
    tester,
  ) async {
    final data = HomeData.build(
      graph: draftSkillGraph,
      goal: PracticeGoal.conservatory,
      results: const [],
      now: DateTime(2026, 11, 20, 12),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ResoniaTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SkillPath(nodes: data.path, focusId: null, onOpen: (_) {}),
          ),
        ),
      ),
    );
    for (final p in data.path) {
      expect(find.byKey(ValueKey(('node', p.node.id))), findsOneWidget);
    }
    // One banner per stage run, keyed by the run's first node.
    SkillStage? stage;
    var banners = 0;
    for (final p in data.path) {
      if (p.node.stage == stage) continue;
      stage = p.node.stage;
      banners++;
      expect(find.byKey(ValueKey(('stage', p.node.id))), findsOneWidget);
    }
    expect(banners, greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}
