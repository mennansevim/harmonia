import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/assignment_screen.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_screen.dart';
import 'package:resonia/choir/app/choir_text.dart';
import 'package:resonia/choir/app/choir_tab.dart';
import 'package:resonia/choir/app/practice_screen.dart';
import 'package:resonia/choir/app/review_screen.dart';
import 'package:resonia/choir/app/take_screen.dart';
import 'package:resonia/choir/audio/take_engine.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/part_ladder.dart';
import 'package:resonia/choir/domain/submission.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/features/rhythm_imitation/rhythm_imitation_screen.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

final t0 = DateTime(2026, 11, 2, 18);

class FakePlayer implements ChoirPlayer {
  final _positions = StreamController<Duration>.broadcast();
  final _playing = StreamController<bool>.broadcast();
  var plays = 0;
  @override
  Stream<Duration> get positions => _positions.stream;
  @override
  Stream<bool> get playingChanges => _playing.stream;
  @override
  Future<Duration?> open(String path, {bool loop = false}) async =>
      const Duration(seconds: 30);
  @override
  Future<void> play() async => plays++;
  @override
  Future<void> pause() async {}
  @override
  Future<void> seek(Duration to) async {}
  @override
  Future<void> setSpeed(double speed) async {}
  @override
  Future<void> close() async {}
}

class FakeCapture implements TakeCapture {
  FakeCapture(this.output);
  final AudioRouteKind Function() output;
  @override
  Stream<TakeInterruption> get interruptions => const Stream.empty();
  @override
  Stream<double> get levelsDb => const Stream.empty();
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<AudioRouteSnapshot> route() async =>
      AudioRouteSnapshot(input: AudioRouteKind.builtIn, output: output());
  @override
  Future<int> start({
    required String vocalPath,
    String? accompanimentPath,
  }) async => 0;
  @override
  Future<void> stop() async {}
  @override
  Future<void> cancel() async {}
  @override
  Future<void> close() async {}
}

class FakeFiles implements ChoirFiles {
  final shared = <String>[];
  @override
  Future<PickedFile?> pick() async => null;
  @override
  Future<bool> share(String path, {Rect? origin}) async {
    shared.add(path);
    return true;
  }

  @override
  Future<bool> open(String path) async => true;
}

void main() {
  late Directory tmp;
  late ChoirStore store;
  late FakeFiles files;
  var output = AudioRouteKind.wired;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('choir-ui-');
    output = AudioRouteKind.wired;
    files = FakeFiles();
    store = ChoirStore(
      persistence: MemoryChoirPersistence(),
      mediaRoot: () async => tmp,
      clock: () => t0,
    );
    await store.load();
    await store.setConsent();
  });

  tearDown(() => tmp.delete(recursive: true));

  Widget app(Widget home, {Locale locale = const Locale('tr')}) => ChoirScope(
    store: store,
    bundles: ChoirBundles(store, () async => tmp),
    files: files,
    newPlayer: FakePlayer.new,
    newCapture: () => FakeCapture(() => output),
    workDirectory: () async => tmp,
    child: MaterialApp(
      theme: trainerTheme(),
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: home,
    ),
  );

  /// A singer in a choir with a two-piece assignment.
  Future<(Choir, Assignment)> singerSetup() async {
    final choir = Choir(
      id: 'c1',
      name: 'Oda Korosu',
      conductorId: 'sef',
      createdAt: t0.toUtc(),
    );
    store.choirs.add(choir);
    store.members.add(
      ChoirMember(
        userId: store.myId,
        choirId: 'c1',
        displayName: 'Mert',
        role: ChoirRole.singer,
        part: ChoirPart.alto,
        joinedAt: t0.toUtc(),
      ),
    );
    final midi = '${'a' * 16}.mid';
    final a = Assignment(
      id: 'a1',
      choirId: 'c1',
      title: 'Hafta ödevi',
      parts: const [ChoirPart.alto],
      pieces: [
        AssignmentPiece(
          id: 'p1',
          title: 'Gloria',
          mode: PieceMode.solfege,
          fromMeasure: 12,
          toMeasure: 30,
          withAccompaniment: true,
          midiReferenceId: midi,
        ),
        AssignmentPiece(id: 'p2', title: 'Kyrie', mode: PieceMode.lyrics),
      ],
      createdAt: t0.toUtc(),
      dueAt: t0.add(const Duration(days: 2)).toUtc(),
    );
    store.assignments.add(a);
    return (choir, a);
  }

  test('section labels capitalise Turkish correctly', () {
    expect(const CT(false).caps('Hangi bölüm?'), 'HANGİ BÖLÜM?');
    expect(
      const CT(false).caps('Sesin eşlikle aynı mı?'),
      'SESİN EŞLİKLE AYNI MI?',
    );
    expect(const CT(true).caps('Which passage?'), 'WHICH PASSAGE?');
  });

  testWidgets('with no choir the tab explains itself and offers both ways', (
    tester,
  ) async {
    await tester.pumpWidget(app(const Scaffold(body: ChoirTab())));
    expect(find.textContaining('daha güçlü'), findsOneWidget);
    expect(find.byKey(const Key('choir_open_package')), findsOneWidget);
    expect(find.text('Davet dosyasını aç'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('choir_create')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('choir_create')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('create_choir_name')), 'Oda');
    await tester.enterText(find.byKey(const Key('create_my_name')), 'Ayşe');
    await tester.pump();
    await tester.tap(find.byKey(const Key('create_confirm')));
    await tester.pumpAndSettle();
    expect(store.choirs.single.name, 'Oda');
    expect(find.text('Oda'), findsOneWidget);
  });

  testWidgets('a singer sees each piece, how to sing it and when it is due', (
    tester,
  ) async {
    await singerSetup();
    await tester.pumpWidget(app(const AssignmentScreen(assignmentId: 'a1')));
    await tester.pump();
    expect(find.text('gün kaldı'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Gloria'), findsOneWidget);
    expect(
      find.textContaining('SATB · Solfej · Ölçü 12–30 · Eşlikli'),
      findsOneWidget,
    );
    expect(find.text('Nota değerleriyle oku.'), findsOneWidget);
    expect(find.byKey(const Key('piece_practise_p1')), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Kyrie'), 100);
    expect(find.textContaining('Sözlü · Tamamı · Eşliksiz'), findsOneWidget);
    await tester.tap(find.text('Kyrie'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('piece_practise_p2')), findsNothing);
    expect(find.byKey(const Key('piece_record_p2')), findsOneWidget);
  });

  testWidgets('it reads in English on a non-Turkish device', (tester) async {
    await singerSetup();
    await tester.pumpWidget(
      app(
        const AssignmentScreen(assignmentId: 'a1'),
        locale: const Locale('en'),
      ),
    );
    await tester.pump();
    expect(find.text('days left'), findsOneWidget);
    expect(find.textContaining('Bars 12–30'), findsOneWidget);
  });

  group('the accompanied take', () {
    Future<void> open(WidgetTester tester, Assignment a) async {
      await tester.pumpWidget(
        app(TakeScreen(assignment: a, piece: a.piece('p1')!)),
      );
      await tester.pumpAndSettle();
    }

    bool startEnabled(WidgetTester tester) =>
        tester
            .widget<BigButton>(find.byKey(const Key('take_start')))
            .onPressed !=
        null;

    testWidgets('wired headphones go straight on', (tester) async {
      final (_, a) = await singerSetup();
      await open(tester, a);
      expect(find.byKey(const Key('take_route_ready')), findsOneWidget);
      expect(find.text('Tek telefon yeter.'), findsOneWidget);
      expect(find.text('Kablolu kulaklık bağlı.'), findsOneWidget);
      expect(startEnabled(tester), isTrue);
    });

    testWidgets('the speaker is blocked, with a way forward', (tester) async {
      output = AudioRouteKind.builtIn;
      final (_, a) = await singerSetup();
      await open(tester, a);
      expect(find.byKey(const Key('take_route_speaker')), findsOneWidget);
      expect(startEnabled(tester), isFalse);
      // The Figma buttons are 56 dp tall, so the way forward sits lower in
      // the 600 px test viewport: scroll to it.
      await tester.scrollUntilVisible(
        find.text('Başka cihazdaki kaydı ekle'),
        120,
      );
      expect(find.text('Başka cihazdaki kaydı ekle'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('take_check_route')),
        -120,
      );
      output = AudioRouteKind.wired;
      await tester.tap(find.byKey(const Key('take_check_route')));
      await tester.pumpAndSettle();
      expect(startEnabled(tester), isTrue);
    });

    testWidgets('Bluetooth warns about delay but stays allowed', (
      tester,
    ) async {
      output = AudioRouteKind.bluetooth;
      final (_, a) = await singerSetup();
      await open(tester, a);
      expect(find.text('Bluetooth kulaklık gecikme ekler.'), findsOneWidget);
      expect(startEnabled(tester), isTrue);
    });

    testWidgets('an unknown route needs the singer\'s word', (tester) async {
      output = AudioRouteKind.unknown;
      final (_, a) = await singerSetup();
      await open(tester, a);
      expect(startEnabled(tester), isFalse);
      await tester.tap(find.byKey(const Key('take_confirm_headphones')));
      await tester.pump();
      expect(startEnabled(tester), isTrue);
    });

    testWidgets('recording asks for consent once, and backing out leaves', (
      tester,
    ) async {
      final (_, a) = await singerSetup();
      store.recordingConsent = false;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      TakeScreen(assignment: a, piece: a.piece('p1')!),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Kayıt izni'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(find.text('go'), findsOneWidget);
      expect(store.recordingConsent, isFalse);
    });
  });

  group('the conductor', () {
    Future<Submission> received() async {
      final (choir, a) = await singerSetup();
      final conductorId = store.myId;
      store.choirs
        ..clear()
        ..add(
          Choir(
            id: choir.id,
            name: choir.name,
            conductorId: conductorId,
            createdAt: choir.createdAt,
          ),
        );
      store.members
        ..clear()
        ..add(
          ChoirMember(
            userId: conductorId,
            choirId: 'c1',
            displayName: 'Ayşe',
            role: ChoirRole.conductor,
            joinedAt: t0.toUtc(),
          ),
        )
        ..add(
          ChoirMember(
            userId: 'mert',
            choirId: 'c1',
            displayName: 'Mert',
            role: ChoirRole.singer,
            part: ChoirPart.alto,
            joinedAt: t0.toUtc(),
          ),
        );
      final sent =
          Submission.start(
                id: 's1',
                assignment: a,
                pieceId: 'p1',
                member: store.members.last,
              )
              .attachRecording(
                assignment: a,
                recordingId: '${'b' * 16}.wav',
                durationMs: 30000,
                kind: TakeKind.accompaniedMix,
              )
              .submit(t0.toUtc());
      store.submissions.add(sent);
      return sent;
    }

    testWidgets('sees the queue and who is waiting', (tester) async {
      await received();
      await tester.pumpWidget(app(const ChoirScreen(choirId: 'c1')));
      await tester.pump();
      expect(find.text('1 kayıt bekliyor'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Mert'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Mert'), findsOneWidget);
    });

    testWidgets('must say something, then the feedback can be shared', (
      tester,
    ) async {
      await received();
      await tester.pumpWidget(app(const ReviewScreen(submissionId: 's1')));
      await tester.pump();
      expect(find.textContaining('Eşlikli'), findsWidgets);
      await tester.tap(find.byKey(const Key('review_send')));
      await tester.pump();
      expect(find.textContaining('Yorum, etiket'), findsOneWidget);
      expect(store.submissions.single.status, SubmissionStatus.submitted);
      ScaffoldMessenger.of(
        tester.element(find.byType(ReviewScreen)),
      ).removeCurrentSnackBar();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('review_add_mark')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mark_breathLeak')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('Nefes kaçağı'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Nefes kaçağı'), findsWidgets);
      await tester.tap(find.byKey(const Key('review_send')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('review_redo')));
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
      }
      await tester.pump();
      final s = store.submissions.single;
      expect(s.status, SubmissionStatus.revisionRequested);
      expect(s.latestFeedback!.marks.single.tag, FeedbackTag.breathLeak);
      expect(files.shared, hasLength(1));
    });
  });

  group('in the app shell', () {
    Widget shell(TrainerStore trainer) => TrainerScope(
      store: trainer,
      audio: TrainerAudio(),
      liveAudio: false,
      child: app(const HomeShell()),
    );

    Future<TrainerStore> trainer(String? role) async {
      final s = TrainerStore(MemoryTrainerPersistence());
      await s.load();
      if (role != null) s.answers['role'] = role;
      return s;
    }

    testWidgets('everyone can switch to the choir mode; voice has 3 tabs', (
      tester,
    ) async {
      final t = await trainer('solo');
      await tester.pumpWidget(shell(t));
      await tester.pump();
      expect(find.byKey(const Key('tab_koro')), findsNothing);
      expect(find.byKey(const Key('tab_2')), findsOneWidget);
      // The switch is in Settings now, not on top of Today.
      expect(find.byKey(const Key('mode_choir')), findsNothing);
      await tester.tap(
        find.byKey(const Key('open_settings')).hitTestable().first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mode_choir')));
      await tester.pumpAndSettle();
      expect(t.appMode, 'choir');
      // No choir yet: the way in, without a bottom bar.
      expect(find.text('Davet dosyasını aç'), findsOneWidget);
      expect(find.byKey(const Key('tab_2')), findsNothing);
      await tester.tap(find.byKey(const Key('mode_voice')));
      await tester.pumpAndSettle();
      expect(t.appMode, 'voice');
      expect(find.byKey(const Key('tab_2')), findsOneWidget);
    });

    testWidgets('a singer gets the choir bar and the deadline on Today', (
      tester,
    ) async {
      await singerSetup();
      final t = await trainer('singer');
      await tester.pumpWidget(shell(t));
      await tester.pump();
      // The assignment is due in two days: the app opens in the choir mode.
      expect(t.appMode, 'choir');
      expect(find.text('Oda Korosu'), findsWidgets);
      for (final key in [
        'choir_tab_home',
        'choir_tab_work',
        'choir_tab_exercises',
        'choir_tab_calendar',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.byKey(const Key('choir_tab_listen')), findsNothing);
      expect(find.byKey(const Key('choir_tab_members')), findsNothing);
      // KORO-EX-01: the library moved to the choir page; the tab holds the
      // grouped exercises from the shared catalog.
      expect(find.byKey(const Key('choir_tab_library')), findsNothing);
      await tester.tap(find.byKey(const Key('choir_tab_exercises')));
      await tester.pumpAndSettle();
      expect(find.text('Egzersiz'), findsWidgets);
      // Said once at the top, not on every row (user decision 2026-12-22).
      expect(find.byKey(const Key('choir_ex_draft_note')), findsOneWidget);
      // KORO-YIL-01: no week is assumed until the singer picks one.
      expect(find.byKey(const Key('choir_week_empty')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('NEFES VE ISINMA'),
        60,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('NEFES VE ISINMA'), findsOneWidget);
      // Faz 2a: ready routines on top, guided blocks in the groups.
      expect(find.text('HAZIR RUTİN'), findsOneWidget);
      for (final key in [
        'choir_ex_routine-5',
        'choir_ex_routine-10',
        'choir_ex_body',
        'choir_ex_palate',
        'choir_ex_lib_breath',
        'choir_ex_straw',
        'choir_ex_siren',
        'choir_ex_lib_warmup',
        'choir_ex_nasal',
        'choir_ex_vowel-set',
        'choir_ex_missed-letter',
      ]) {
        await tester.scrollUntilVisible(
          find.byKey(Key(key)),
          60, // Less than a row, or a short row is stepped over.
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
        expect(find.text('TASLAK'), findsNothing, reason: key);
      }
      // The alto gets the range row and the alto block, not another part's.
      for (final key in [
        'choir_ex_range',
        'choir_ex_part-alto',
        'choir_ex_memory',
      ]) {
        await tester.scrollUntilVisible(
          find.byKey(Key(key)),
          60, // Less than a row, or a short row is stepped over.
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.byKey(const Key('choir_ex_part-bass')), findsNothing);
      for (final key in ['choir_ex_single_note', 'choir_ex_koro_wrong_note']) {
        await tester.scrollUntilVisible(
          find.byKey(Key(key)),
          60, // Less than a row, or a short row is stepped over.
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      await tester.scrollUntilVisible(
        find.byKey(const Key('choir_ex_koro_rhythm_echo')),
        60,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.scrollUntilVisible(
        find.text('RİTİM VE AKSAK'),
        -50,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('RİTİM VE AKSAK'), findsOneWidget);
      for (final key in [
        'choir_ex_pulse_attack',
        'choir_ex_pulse_count',
        'choir_ex_pulse_inner',
      ]) {
        await tester.scrollUntilVisible(
          find.byKey(Key(key)),
          60, // Less than a row, or a short row is stepped over.
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.text('İç tempo (tıksız)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('choir_ex_koro_rhythm_dictation')),
        60,
        scrollable: find.byType(Scrollable).last,
      );
      // Syncopation opens the existing echo screen with that one pattern.
      final syncopation = find.byKey(const Key('choir_ex_syncopation'));
      await tester.scrollUntilVisible(
        syncopation,
        60,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(syncopation);
      await tester.pumpAndSettle();
      await tester.tap(syncopation);
      await tester.pumpAndSettle();
      final echo = tester.widget<RhythmImitationScreen>(
        find.byType(RhythmImitationScreen),
      );
      expect(echo.patterns!.single.exercise.exercise.id, 'concept-syncopation');
      Navigator.of(tester.element(find.byType(RhythmImitationScreen))).pop();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('choir_ex_aksak-part')),
        60,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('choir_ex_health')),
        60,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byKey(const Key('choir_ex_cooldown')), findsOneWidget);
      expect(find.textContaining('kulak burun boğaz'), findsOneWidget);
      await tester.tap(find.byKey(const Key('choir_tab_work')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('work_a1')), findsOneWidget);
      // The mode switch lives on the choir's first tab only.
      expect(find.byKey(const Key('mode_voice')), findsNothing);
      await tester.tap(find.byKey(const Key('choir_tab_home')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mode_voice')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('today_choir_due')),
        60,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Hafta ödevi'), findsOneWidget);
    });

    testWidgets('the conductor gets listening and members, no back arrow', (
      tester,
    ) async {
      store.choirs.add(
        Choir(
          id: 'c2',
          name: 'Şehir Korosu',
          conductorId: store.myId,
          createdAt: t0.toUtc(),
        ),
      );
      store.members.addAll([
        ChoirMember(
          userId: store.myId,
          choirId: 'c2',
          displayName: 'Şef',
          role: ChoirRole.conductor,
          joinedAt: t0.toUtc(),
        ),
        ChoirMember(
          userId: 'ayse',
          choirId: 'c2',
          displayName: 'Ayşe',
          role: ChoirRole.singer,
          part: ChoirPart.soprano,
          joinedAt: t0.toUtc(),
        ),
      ]);
      final t = await trainer('conductor');
      t.appMode = 'choir';
      await tester.pumpWidget(shell(t));
      await tester.pump();
      for (final key in [
        'choir_tab_home',
        'choir_tab_work',
        'choir_tab_listen',
        'choir_tab_calendar',
        'choir_tab_members',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.byKey(const Key('choir_tab_library')), findsNothing);
      // A tab is not a pushed page: no back arrow.
      expect(find.byType(BackSquare), findsNothing);
      await tester.tap(find.byKey(const Key('choir_tab_listen')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Bekleyen kayıt yok. Gönderilen kayıtlar burada sıraya girer.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('choir_tab_members')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('members_ayse')), findsOneWidget);
      await tester.tap(find.byKey(const Key('choir_tab_work')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('work_new_assignment')), findsOneWidget);
    });

    testWidgets('with two choirs the picker switches the choir shown', (
      tester,
    ) async {
      await singerSetup();
      store.choirs.add(
        Choir(
          id: 'c3',
          name: 'Gençlik Korosu',
          conductorId: 'baska',
          createdAt: t0.toUtc(),
        ),
      );
      store.members.add(
        ChoirMember(
          userId: store.myId,
          choirId: 'c3',
          displayName: 'Mert',
          role: ChoirRole.singer,
          part: ChoirPart.tenor,
          joinedAt: t0.toUtc(),
        ),
      );
      final t = await trainer('singer');
      t.appMode = 'choir';
      await tester.pumpWidget(shell(t));
      await tester.pump();
      await tester.tap(find.byKey(const Key('choir_picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick_choir_c3')));
      await tester.pumpAndSettle();
      expect(t.choirModeId, 'c3');
      expect(find.text('Gençlik Korosu'), findsWidgets);
    });
  });

  testWidgets('holds up on a narrow screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (_, a) = await singerSetup();
    for (final screen in <Widget>[
      const AssignmentScreen(assignmentId: 'a1'),
      TakeScreen(assignment: a, piece: a.piece('p1')!),
      PracticeScreen(piece: a.piece('p1')!, part: ChoirPart.alto),
      const ChoirScreen(choirId: 'c1'),
    ]) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.8),
          ),
          child: app(screen),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  test('part steps fade the own part out, ending in a part-missing mix', () {
    final steps = PartStep.values;
    expect(steps.first.sing, isFalse);
    expect(steps.last.ownGain, 0);
    for (var i = 2; i < steps.length; i++) {
      expect(steps[i].ownGain, lessThan(steps[i - 1].ownGain));
    }
    expect(PartStep.lead.next, PartStep.together);
    expect(PartStep.alone.next, isNull);
    expect(PartStep.matching(0.25, 0.8, 100), PartStep.carry);
    expect(PartStep.matching(0.5, 0.5, 100), isNull);
  });

  testWidgets('practice starts on the listen step and walks the ladder', (
    tester,
  ) async {
    final (_, a) = await singerSetup();
    await tester.pumpWidget(
      app(PracticeScreen(piece: a.piece('p1')!, part: ChoirPart.alto)),
    );
    await tester.pumpAndSettle();
    expect(find.text('1/5. basamak · Dinle'), findsOneWidget);
    await tester.tap(find.byKey(const Key('practice_next_step')));
    await tester.pumpAndSettle();
    expect(find.text('2/5. basamak · Partin önde'), findsOneWidget);
    expect(find.text('%80'), findsOneWidget);
    await tester.tap(find.byKey(const Key('practice_step_alone')));
    await tester.pumpAndSettle();
    expect(find.text('5/5. basamak · Partin yok'), findsOneWidget);
    expect(find.byKey(const Key('practice_next_step')), findsNothing);
    // Full choir has no own part, so the ladder waits for a part.
    await tester.tap(find.byKey(const Key('practice_full')));
    await tester.pumpAndSettle();
    expect(find.text('Basamaklar için partini seç.'), findsOneWidget);
  });
}
