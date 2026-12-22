import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_exercises_tab.dart';
import 'package:resonia/choir/app/choir_mode.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/year_program.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

// A Wednesday.
final today = DateTime(2026, 12, 23, 18);

void main() {
  group('programme', () {
    test('has 52 weeks in order, with both languages', () {
      expect([
        for (final w in choirYearProgram) w.number,
      ], List.generate(52, (i) => i + 1));
      for (final w in choirYearProgram) {
        final targets = [for (final i in w.items) i.target];
        expect(targets.toSet().length, targets.length, reason: '${w.number}');
        for (final i in w.items) {
          expect(i.detailTr == null, i.detailEn == null);
          expect(i.detailTr ?? '', isNot(contains('10/8')));
        }
        if (w.tasks.isNotEmpty) expect(w.tasks.length, 4);
      }
    });

    test('voice-rest weeks hold no singing work', () {
      final rest = choirYearProgram.where((w) => !w.singing);
      expect([for (final w in rest) w.number], [40, 41, 47]);
      const silent = {
        'body',
        'lib_breath',
        'koro_voices',
        'koro_rhythm_dictation',
      };
      for (final w in rest) {
        expect(silent, containsAll([for (final i in w.items) i.target]));
        expect(w.tasks, isEmpty);
      }
    });

    test('the clap rows name rhythms the clap screen knows', () {
      final known = {for (final r in clapLadder) r.id};
      final used = {
        for (final w in choirYearProgram)
          for (final i in w.items)
            if (i.target.startsWith('clap_')) i.target.substring(5),
      };
      expect(used, hasLength(4));
      expect(known, containsAll(used));
    });

    test('the week moves on every Monday and ends after week 52', () {
      final sunday = DateTime(2026, 12, 27, 23);
      final monday = DateTime(2026, 12, 28);
      expect(programWeekOn(5, today, today), 5);
      expect(programWeekOn(5, today, sunday), 5);
      expect(programWeekOn(5, today, monday), 6);
      // Clock turned back: never before the pick.
      expect(programWeekOn(5, today, DateTime(2026, 11, 1)), 5);
      expect(programWeekOn(51, today, monday), 52);
      expect(programWeekOn(52, today, monday), isNull);
    });

    test('the pick is per choir and survives a restart', () async {
      final disk = MemoryTrainerPersistence();
      final a = TrainerStore(disk, clock: () => today);
      await a.load();
      chooseProgramWeek(a.answers, 'c1', 5, today);
      chooseProgramWeek(a.answers, 'c2', 20, today);
      a.save();
      await a.flush();
      final b = TrainerStore(disk, clock: () => today);
      await b.load();
      expect(chosenProgramWeek(b.answers, 'c1', today), 5);
      expect(chosenProgramWeek(b.answers, 'c2', today), 20);
      expect(chosenProgramWeek(b.answers, 'c3', today), isNull);
      for (final bad in [
        'x',
        {'c1': 3},
        {
          'c1': {'week': 60, 'on': '2026-12-21'},
        },
        {
          'c1': {'week': 3, 'on': 'dün'},
        },
      ]) {
        expect(
          chosenProgramWeek({'choirWeek': bad}, 'c1', today),
          isNull,
          reason: '$bad',
        );
      }
    });
  });

  group('card', () {
    late Directory tmp;
    late ChoirStore choirs;
    late TrainerStore trainer;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('choir-week-');
      choirs = ChoirStore(
        persistence: MemoryChoirPersistence(),
        mediaRoot: () async => tmp,
        clock: () => today,
      );
      await choirs.load();
      trainer = TrainerStore(MemoryTrainerPersistence(), clock: () => today);
      await trainer.load();
    });
    tearDown(() {
      Lang.use('tr');
      return tmp.delete(recursive: true);
    });

    void join(ChoirPart? part) {
      choirs.choirs
        ..clear()
        ..add(
          Choir(
            id: 'c1',
            name: 'Deneme Korosu',
            conductorId: 'sef',
            createdAt: today.toUtc(),
          ),
        );
      choirs.members
        ..clear()
        ..add(
          ChoirMember(
            userId: choirs.myId,
            choirId: 'c1',
            displayName: 'Korist',
            role: ChoirRole.singer,
            part: part,
            joinedAt: today.toUtc(),
          ),
        );
    }

    Widget app({String lang = 'tr'}) {
      Lang.use(lang);
      return ChoirScope(
        store: choirs,
        bundles: ChoirBundles(choirs, () async => tmp),
        files: PluginChoirFiles(),
        newPlayer: () => throw UnimplementedError(),
        newCapture: () => throw UnimplementedError(),
        workDirectory: () async => tmp,
        child: TrainerScope(
          store: trainer,
          audio: TrainerAudio(),
          liveAudio: false,
          child: MaterialApp(
            theme: trainerTheme(),
            locale: Locale(lang),
            supportedLocales: const [Locale('en'), Locale('tr')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const ChoirTabFrame(child: ChoirExercisesTab(choirId: 'c1')),
          ),
        ),
      );
    }

    testWidgets('pick a week, see its work, change it', (tester) async {
      tester.view.physicalSize = const Size(390, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      join(ChoirPart.alto);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('choir_week_card')), findsNothing);
      await tester.tap(find.byKey(const Key('choir_week_empty')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('choir_week_n_9')));
      await tester.pumpAndSettle();
      expect(find.text('9. hafta'), findsOneWidget);
      expect(find.byKey(const Key('choir_week_opener')), findsOneWidget);
      // The alto's own task, and the part card it needs.
      expect(
        find.text('“Üst bölgeyi koru”: partindeki en tiz yer (2. eser).'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('choir_week_part')), findsOneWidget);
      // The week's odd metre opens that one rhythm.
      final clap = find.byKey(const Key('choir_week_clap_draft-aksak-5-8'));
      await tester.tap(clap);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester
            .widget<ClapRhythmScreen>(find.byType(ClapRhythmScreen))
            .lessonRhythmId,
        'draft-aksak-5-8',
      );
      Navigator.of(tester.element(find.byType(ClapRhythmScreen))).pop();
      await tester.pumpAndSettle();
      final work = find.byKey(const Key('choir_week_work_ladder'));
      await tester.tap(work);
      await tester.pumpAndSettle();
      expect(find.byType(ChoirWorkTab), findsOneWidget);
      Navigator.of(tester.element(find.byType(ChoirWorkTab))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('choir_week_change')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('choir_week_n_47')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('choir_week_rest')), findsOneWidget);
      expect(find.byKey(const Key('choir_week_opener')), findsNothing);
    });

    testWidgets('every item of every week has a row, for every part', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 5000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final part in [...ChoirPart.values, null]) {
        join(part);
        for (final w in choirYearProgram) {
          chooseProgramWeek(trainer.answers, 'c1', w.number, today);
          await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app()));
          await tester.pump();
          for (final i in w.items) {
            if (i.target == 'part' && part == null) continue;
            expect(
              find.byKey(Key('choir_week_${i.target}')),
              findsOneWidget,
              reason: 'week ${w.number}, $part',
            );
          }
          expect(
            find.byKey(const Key('choir_week_task')),
            part != null && w.tasks.isNotEmpty ? findsOneWidget : findsNothing,
          );
        }
      }
    });

    for (final lang in ['tr', 'en']) {
      testWidgets('fits a small phone at 2x text ($lang)', (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        join(ChoirPart.bass);
        chooseProgramWeek(trainer.answers, 'c1', 9, today);
        await tester.pumpWidget(app(lang: lang));
        await tester.pumpAndSettle();
        final change = find.byKey(const Key('choir_week_change'));
        await tester.scrollUntilVisible(change, 200);
        await tester.ensureVisible(change);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(change);
        await tester.pumpAndSettle();
        final last = find.byKey(const Key('choir_week_n_52'));
        await tester.ensureVisible(last);
        await tester.pumpAndSettle();
        await tester.tap(last);
        await tester.pumpAndSettle();
        expect(chosenProgramWeek(trainer.answers, 'c1', today), 52);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
