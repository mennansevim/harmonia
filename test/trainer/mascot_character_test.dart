// Swappable helper characters: Settings picks one, paid ones need a
// server-verified ownership, a missing or unowned pick draws the default.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/settings/mascot_picker_screen.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/mascot_characters.dart';
import 'package:resonia/trainer/ui/mascot_clip.dart';
import 'package:resonia/trainer/ui/motion.dart';

import 'trainer_app_test.dart' show memoryStore;

const _fox = MascotCharacter(
  id: 'fox',
  nameTr: 'Tilki',
  nameEn: 'Fox',
  root: 'assets/mascot/characters/fox',
  clips: {MascotClip.hello},
);

final _audio = TrainerAudio.silent();

Widget _picker(TrainerStore store) => MaterialApp(
  home: TrainerScope(
    store: store,
    audio: _audio,
    child: const MascotPickerScreen(
      characters: [MascotCharacter.standard, _fox],
    ),
  ),
);

void main() {
  test('the default bird is free and keeps the original asset paths', () {
    const c = MascotCharacter.standard;
    expect(c.paid, isFalse);
    expect(mascotCharacters.first, same(c));
    for (final p in MascotPose.values) {
      expect(c.still(p), p.asset);
    }
    for (final clip in MascotClip.values) {
      expect(c.clip(clip), clip.asset);
    }
  });

  test('every registered character has all its pictures in the bundle', () {
    final ids = <String>{};
    for (final c in mascotCharacters) {
      expect(ids.add(c.id), isTrue, reason: 'duplicate id ${c.id}');
      for (final p in MascotPose.values) {
        expect(File(c.still(p)).existsSync(), isTrue, reason: c.still(p));
      }
      for (final clip in c.clips) {
        expect(File(c.clip(clip)!).existsSync(), isTrue, reason: '$clip');
      }
      final rig = c.clapRig;
      if (rig != null) {
        for (final a in [rig.body, rig.wingLeftAsset, rig.wingRightAsset]) {
          expect(File(a).existsSync(), isTrue, reason: a);
        }
      }
    }
  });

  test('a paid character draws only when the server says it is owned', () {
    const all = [MascotCharacter.standard, _fox];
    expect(resolveMascot('fox', const {}, all), MascotCharacter.standard);
    expect(resolveMascot('fox', const {'fox'}, all), _fox);
    expect(
      resolveMascot('gone', const {'gone'}, all),
      MascotCharacter.standard,
    );
    expect(
      _fox.clip(MascotClip.hello),
      'assets/mascot/characters/fox/anim/05_hello.webp',
    );
    expect(_fox.clip(MascotClip.listen), isNull);
    expect(
      _fox.still(MascotPose.dinle),
      'assets/mascot/characters/fox/dinle.png',
    );
  });

  test('the pick is saved; ownership is not', () async {
    final p = MemoryTrainerPersistence();
    final owned = ValueNotifier<Set<String>>({'fox'});
    final a = TrainerStore(p)
      ..attachMascotOwnership(owned)
      ..mascotId = 'fox';
    expect(a.ownedMascots, {'fox'});
    a.save();
    await a.flush();

    final b = TrainerStore(p);
    await b.load();
    expect(b.mascotId, 'fox');
    expect(b.ownedMascots, isEmpty);

    final old = memoryStore({'onboardingDone': true});
    await old.load();
    expect(old.mascotId, MascotCharacter.standard.id);
  });

  test('ownership changes rebuild listeners', () {
    final store = memoryStore();
    final owned = ValueNotifier<Set<String>>(const {});
    var calls = 0;
    store
      ..addListener(() => calls++)
      ..attachMascotOwnership(owned);
    owned.value = {'fox'};
    expect(calls, 2);
    store.attachMascotOwnership(null);
    owned.value = const {};
    expect(calls, 2);
  });

  testWidgets('picker: a locked character is never picked', (tester) async {
    final store = memoryStore();
    await tester.pumpWidget(_picker(store));
    await tester.pump();
    expect(find.bySemanticsLabel('Vocalart, Seçili'), findsOneWidget);
    expect(find.bySemanticsLabel('Tilki, Kilitli'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mascot_pick_fox')));
    await tester.pump();
    expect(store.mascotId, MascotCharacter.standard.id);
    expect(find.text('Bu karakter yakında satışta.'), findsOneWidget);
  });

  testWidgets('picker: an owned character is picked and saved', (tester) async {
    final store = memoryStore()..attachMascotOwnership(ValueNotifier({'fox'}));
    await tester.pumpWidget(_picker(store));
    await tester.pump();
    await tester.tap(find.byKey(const Key('mascot_pick_fox')));
    await tester.pump();
    expect(store.mascotId, 'fox');
    expect(find.bySemanticsLabel('Tilki, Seçili'), findsOneWidget);
  });
}
