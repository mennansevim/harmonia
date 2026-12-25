import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/domain/perception/melodic_contour.dart';
import 'package:resonia/domain/perception/melodic_dictation.dart';
import 'package:resonia/domain/perception/mixed_round.dart';
import 'package:resonia/domain/perception/pitch_comparison.dart';
import 'package:resonia/domain/perception/scale_choice.dart';
import 'package:resonia/domain/perception/scale_degree.dart';
import 'package:resonia/domain/perception/step_size.dart';
import 'package:resonia/infrastructure/audio/pcm16_wav.dart';
import 'package:resonia/infrastructure/audio/tone_clip.dart';
import 'package:resonia/trainer/audio/lesson_piano.dart';
import 'package:resonia/trainer/audio/piano_notes.dart';
import 'package:resonia/trainer/audio/piano_sampler.dart';
import 'package:resonia/trainer/learn/dictation_pages.dart';

import '../support/fake_clip_player.dart';

/// The app's own recordings, read off the disk.
class _Files extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

class _Nothing extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => throw StateError('missing');
}

/// How far [hz] is from the pitch sounding in [x] from [at] on, in cents: the
/// strongest partial-by-partial match within ±60 cents (first two partials,
/// so a bass note with a weak fundamental still reads).
double _centsOff(List<double> x, double at, double seconds, double hz) {
  final from = ((at + 0.03) * 48000).round();
  final n = ((seconds - 0.03) * 48000).round();
  double power(double f) {
    var re = 0.0, im = 0.0;
    final w = 2 * pi * f / 48000;
    for (var i = 0; i < n; i += 4) {
      final s = x[from + i] * (0.5 - 0.5 * cos(2 * pi * i / n));
      re += s * cos(w * i);
      im += s * sin(w * i);
    }
    return re * re + im * im;
  }

  var best = 0.0, off = 0.0;
  for (var cents = -60.0; cents <= 60; cents += 3) {
    final f = hz * pow(2, cents / 1200);
    final p = power(f) + power(2 * f);
    if (p > best) (best, off) = (p, cents);
  }
  return off;
}

double _db(List<double> x, double at, double seconds) {
  final from = (at * 48000).round(), n = (seconds * 48000).round();
  var sum = 0.0;
  for (var i = from; i < from + n; i++) {
    sum += x[i] * x[i];
  }
  return 10 * log(sum / n) / ln10;
}

typedef _Make = ListenChoiceRound Function(Random rng);

final Map<String, (_Make, int Function(ListenChoiceRound, int))> _rounds = {
  for (final l in draftPitchLevels)
    l.exerciseId: ((r) => PitchPairRound(l, r), (_, _) => 2),
  for (final l in draftContourLevels)
    l.exerciseId: ((r) => ContourChoiceRound(l, r), (_, _) => l.shapes.length),
  for (final l in stepSizeLevels)
    l.exerciseId: ((r) => StepSizeChoiceRound(l, r), (_, _) => l.steps.length),
  for (final l in scaleDegreeLevels)
    l.exerciseId: (
      (r) => ScaleDegreeChoiceRound(l, r),
      (_, _) => l.degrees.length,
    ),
  for (final l in scaleChoiceLevels)
    l.exerciseId: (
      (r) => ScaleChoiceChoiceRound(l, r),
      (_, _) => l.scales.length,
    ),
  for (final l in mixedLevels)
    l.exerciseId: (
      (r) => MixedChoiceRound(l, r),
      (r, i) => l.optionCount((r as MixedChoiceRound).kindOf(i)),
    ),
};

void main() {
  final piano = LessonPiano(PianoNoteBank(bundle: _Files()));

  test('every note of every level sounds at its pitch and its time', () async {
    // Each clip shape once per distinct pitch content; repeats add nothing.
    final heard = <String>{};
    final notes = <double>{};
    for (final MapEntry(key: id, value: (make, _)) in _rounds.entries) {
      if (id == 'draft-perc-highlow-50') continue; // between the keys, below
      for (var seed = 0; seed < 12; seed++) {
        final round = make(Random(seed));
        for (var item = 0; item < round.length; item++) {
          final clip = round.clipAs(item, round.correctOf(item))!;
          // A clip is worth rendering only for a note not measured yet.
          final fresh = clip.tones.any(
            (t) => !notes.contains(t.$1.roundToDouble()),
          );
          if (!fresh || !heard.add('${clip.tones}')) continue;
          final wav = Pcm16Wav.decode(
            Uint8List.fromList((await piano.render(clip))!),
          );
          expect(wav.sampleRateHz, 48000);
          for (final (i, (hz, seconds)) in clip.tones.indexed) {
            if (!notes.add(hz.roundToDouble())) continue;
            expect(
              _centsOff(wav.samples, clip.startOf(i), seconds, hz).abs(),
              lessThanOrEqualTo(18),
              reason: '$id note $i at $hz Hz',
            );
          }
        }
      }
    }
    expect(notes.length, greaterThan(40));
  });

  test('every answer of every question is within the recordings, so the '
      'instrument never gives it away', () async {
    final sampler = PianoSampler(PianoNoteBank(bundle: _Files()));
    final keys = <int>{};
    for (final MapEntry(key: id, value: (make, options)) in _rounds.entries) {
      if (id == 'draft-perc-highlow-50') continue;
      for (var seed = 0; seed < 60; seed++) {
        final round = make(Random(seed));
        for (var item = 0; item < round.length; item++) {
          for (var o = 0; o < options(round, item); o++) {
            for (final (hz, _) in round.clipAs(item, o)!.tones) {
              final key = LessonPiano.keyOf(hz);
              expect(key, isNotNull, reason: '$id $hz Hz');
              keys.add(key!);
            }
          }
        }
      }
    }
    for (final key in keys) {
      expect(await sampler.sourceFor(key), isNotNull, reason: '$key');
    }
    // The high register is in it (A5 and up).
    expect(keys.reduce(max), greaterThan(81));
  });

  test('a pair is evenly loud, also with the softly played D4', () async {
    for (final (a, b) in [(261.63, 293.66), (293.66, 329.63)]) {
      final clip = tonePairClip(a, b);
      final x = Pcm16Wav.decode(
        Uint8List.fromList((await piano.render(clip))!),
      ).samples;
      expect((_db(x, 0, .5) - _db(x, .9, .5)).abs(), lessThan(1.5));
    }
  });

  test('a quarter tone has no piano key and stays a sine', () async {
    final round = PitchPairRound(
      draftPitchLevels.firstWhere((l) => l.centsStep == 50),
      Random(1),
    );
    final clip = round.clipAs(0, 0);
    expect(await piano.render(clip), isNull);
    expect(await soundOf(clip, piano.render), clip.sine());
  });

  test('dictation: every key and melody note is a recording', () async {
    for (final level in melodicDictationLevels) {
      for (final key in level.keys) {
        final clip = melodyClip(key.scale, key: key);
        for (final (hz, _) in clip.tones) {
          expect(LessonPiano.keyOf(hz), lessThanOrEqualTo(96));
        }
        expect(await piano.render(clip), isNotNull);
      }
    }
  });

  test('it is the recordings that sound, not the synth standing in', () async {
    final bare = LessonPiano(PianoNoteBank(bundle: _Nothing()));
    for (final clip in [
      tonePairClip(261.63, 392.0),
      contourClip(const [220.0, 246.94, 261.63]),
      scaleClip([
        for (final s in [0, 2, 4, 5, 7, 9, 11, 12])
          220 * pow(2, s / 12).toDouble(),
      ]),
      melodyClip(const [0, 4, 7]),
      tonePairClip(587.33, 1174.66),
      tonePairClip(587.33, 880),
    ]) {
      final heard = await piano.render(clip);
      final synth = await bare.render(clip);
      expect(heard, hasLength(greaterThan(44)));
      expect(heard, isNot(equals(synth)));
    }
    // Above the recordings (D7): the synth, whole.
    final high = tonePairClip(587.33, 2349.32);
    expect(await piano.render(high), await bare.render(high));
  });

  test('without the recordings the whole clip is the synth piano', () async {
    final bare = LessonPiano(PianoNoteBank(bundle: _Nothing()));
    final clip = tonePairClip(261.63, 392.0);
    final wav = Pcm16Wav.decode(Uint8List.fromList((await bare.render(clip))!));
    expect(_centsOff(wav.samples, 0, .6, 261.63).abs(), lessThan(5));
    expect(await soundOf(clip, (_) => throw StateError('x')), clip.sine());
  });

  group('while a sound is being made', () {
    late FakeClipPlayer player;
    late Completer<List<int>?> made;
    late ListenChoiceController c;
    setUp(() {
      player = FakeClipPlayer();
      made = Completer();
      c = ListenChoiceController(
        player: player,
        newRound: (rng) => PitchPairRound(draftPitchLevels.first, rng),
        tones: (_) => made.future,
        random: Random(1),
      );
    });

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('the piano bytes reach the player and count as a listen', () async {
      final play = c.play();
      expect(player.calls, isEmpty);
      made.complete(List.filled(1044, 0));
      await settle();
      expect(player.calls, ['play']);
      expect(player.lastBytes, 1044);
      player.end.complete();
      await play;
      expect(c.plays.first, 1);
      expect(c.canAnswer, isTrue);
    });

    test('leaving the app: it never starts and is no listen', () async {
      final play = c.play();
      c.setAudioActive(false);
      made.complete(null);
      await play;
      expect(player.calls, ['stop']);
      expect(c.plays.first, 0);
      expect(c.phase, ListenChoicePhase.idle);
    });

    test('closing: it never starts', () async {
      final play = c.play();
      await c.close();
      made.complete(null);
      await play;
      expect(player.calls, isNot(contains('play')));
    });

    test('a replay does not start over the next question', () async {
      made.complete(null);
      final play = c.play();
      await settle();
      player.end.complete();
      await play;
      c.answer(c.round.correctOf(0));
      made = Completer();
      player.calls.clear();
      final replay = c.replayAfterAnswer();
      await c.next();
      made.complete(null);
      await replay;
      expect(player.calls, isEmpty);
      expect(c.canPlay, isTrue);
    });

    test(
      'an example being made keeps the question closed until it ends',
      () async {
        final example = c.playExample(() => made.future.then((_) => [1, 2]));
        expect(c.canPlay, isFalse);
        await c.play();
        expect(player.calls, isEmpty);
        made.complete(null);
        await settle();
        expect(player.calls, ['play']);
        player.end.complete();
        await example;
        expect(c.canPlay, isTrue);
        expect(c.plays.first, 0);
      },
    );

    test('next with autoplay drops a replay still being made', () async {
      made.complete(null);
      player.end.complete();
      await c.play();
      c.answer(c.round.correctOf(0));
      final late = made = Completer();
      final replay = c.replayAfterAnswer();
      made = Completer()..complete(null);
      player.calls.clear();
      await c.next(autoPlay: true);
      expect(player.calls, ['play']);
      expect(c.plays[1], 1);
      late.complete(null);
      await replay;
      expect(player.calls, ['play']);
      expect(c.canAnswer, isTrue);
    });
  });
}
