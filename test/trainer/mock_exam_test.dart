// Conservatory mock exam: stations in jury order, 2/3/4-note stations closed
// until the user's piano recordings exist, and no mark anywhere.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/exam/mock_exam.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

void main() {
  group('sitting', () {
    test('jury order; chord stations await recordings', () {
      expect(ExamStation.values.map((s) => s.name), [
        'singleTone',
        'twoVoices',
        'threeVoices',
        'fourVoices',
        'melody',
        'rhythm',
        'piece',
      ]);
      final sitting = MockExamSitting();
      expect(sitting.open, [
        ExamStation.singleTone,
        ExamStation.melody,
        ExamStation.rhythm,
        ExamStation.piece,
      ]);
      expect(sitting.next, ExamStation.singleTone);
    });

    test('a closed station can be neither done nor skipped', () {
      final sitting = MockExamSitting()
        ..markDone(ExamStation.threeVoices)
        ..skip(ExamStation.fourVoices);
      expect(
        sitting.stateOf(ExamStation.threeVoices),
        ExamStationState.pending,
      );
      expect(sitting.stateOf(ExamStation.fourVoices), ExamStationState.pending);
      expect(sitting.doneCount, 0);
    });

    test('skip moves on; done is not undone by a later skip', () {
      final sitting = MockExamSitting()..skip(ExamStation.singleTone);
      expect(sitting.next, ExamStation.melody);
      sitting
        ..markDone(ExamStation.melody)
        ..skip(ExamStation.melody);
      expect(sitting.stateOf(ExamStation.melody), ExamStationState.done);
      expect(sitting.doneCount, 1);
    });
  });

  testWidgets('library card opens the exam; piece station counts as done', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_1');
    await tapKey(tester, 'cat_exam');
    await tapKey(tester, 'lib_mock_exam');
    // The list builds lazily; the model test pins all three closed stations.
    expect(find.text('KAYIT BEKLENİYOR'), findsWidgets);
    expect(find.text('SIRADAKİ'), findsOneWidget);

    // Closed chord station does not open anything.
    await tapKey(tester, 'exam_twoVoices');
    expect(find.byKey(const Key('exam_finish')), findsOneWidget);

    await tapKey(tester, 'exam_piece');
    await tapKey(tester, 'piece_action');
    await tapKey(tester, 'piece_action');
    await tapKey(tester, 'piece_check_0');
    await tapKey(tester, 'piece_action');
    expect(find.text('YAPILDI'), findsOneWidget);

    await tapKey(tester, 'exam_finish');
    expect(find.byKey(const Key('exam_summary')), findsOneWidget);
    expect(find.text('1 / 4 istasyon yapıldı'), findsOneWidget);
  });
}
