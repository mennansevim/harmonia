import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/music.dart';
import 'package:resonia/trainer/koro/transition_drill.dart';

const _m = TransitionNote.matched,
    _o = TransitionNote.off,
    _u = TransitionNote.unclear;

void main() {
  group('suggestTransition', () {
    test('stays closed until a real-microphone check', () {
      expect(transitionSuggestionEnabled, isFalse);
    });

    test('a matched note into an off note is the step to practise', () {
      expect(suggestTransition([_m, _m, _o, _m]), 1);
      expect(suggestTransition([_m, _o, _o, _m]), 0);
    });

    test('an off opening note suggests the opening step', () {
      expect(suggestTransition([_o, _o, _o]), 0);
    });

    test('nothing off, anything unclear or too short suggests nothing', () {
      expect(suggestTransition([_m, _m, _m]), isNull);
      expect(suggestTransition([_m, _u, _o]), isNull);
      expect(suggestTransition([_u, _u, _u]), isNull);
      expect(suggestTransition([_o]), isNull);
      expect(suggestTransition(const []), isNull);
    });
  });

  Future<List<(int, bool)>> pumpSheet(
    WidgetTester tester, {
    int? suggested,
    double textScale = 1,
  }) async {
    final plays = <(int, bool)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: TransitionDrillSheet(
              notes: const [60, 64, 67, 65],
              notation: NoteNotation.solfege,
              suggested: suggested,
              onPlay: (i, {required slow}) => plays.add((i, slow)),
            ),
          ),
        ),
      ),
    );
    return plays;
  }

  testWidgets('a suggestion is a hint; the learner still picks', (
    tester,
  ) async {
    final plays = await pumpSheet(tester, suggested: 1);
    expect(find.byKey(const Key('drill_suggestion')), findsOneWidget);
    final hint = tester.widget<Text>(find.byKey(const Key('drill_suggestion')));
    expect(hint.data, allOf(contains('Mi'), contains('Sol'), contains('→')));
    expect(plays, isEmpty, reason: 'nothing plays or is selected for them');
    expect(find.byKey(const Key('drill_cue')), findsNothing);
    await tester.tap(find.byKey(const Key('drill_pair_2')));
    await tester.pump();
    expect(plays, [(2, true)]);
  });

  testWidgets('without a suggestion there is no hint', (tester) async {
    await pumpSheet(tester);
    expect(find.byKey(const Key('drill_suggestion')), findsNothing);
    expect(find.byKey(const Key('drill_pair_2')), findsOneWidget);
  });

  testWidgets('large text keeps every row and action reachable', (
    tester,
  ) async {
    final plays = await pumpSheet(tester, textScale: 2);
    await tester.tap(find.byKey(const Key('drill_pair_0')));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const Key('drill_back')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('drill_back')).hitTestable(), findsOneWidget);
    expect(plays, [(0, true)]);
    expect(tester.takeException(), isNull);
  });
}
