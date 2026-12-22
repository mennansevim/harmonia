// OYUN-HATA-01: the tune catalogue is well formed and every question has
// exactly one changed note that the level's own rules allow.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/perception/famous_tunes.dart';
import 'package:resonia/domain/perception/wrong_note.dart';

void main() {
  group('catalogue', () {
    test('has many tunes with unique ids, a source and an origin', () {
      expect(famousTunes.length, greaterThanOrEqualTo(30));
      expect({for (final t in famousTunes) t.id}.length, famousTunes.length);
      for (final t in famousTunes) {
        expect(t.source, contains('rev '), reason: t.id);
        expect(t.origin, isNotEmpty, reason: t.id);
        expect(t.titleTr, isNotEmpty);
        expect(t.titleEn, isNotEmpty);
      }
    });

    test('every tune fits the screen, the piano range and the ear', () {
      for (final t in famousTunes) {
        final notes = t.notes;
        expect(notes.length, inInclusiveRange(7, 16), reason: t.id);
        for (final n in notes) {
          expect(
            n.midi,
            inInclusiveRange(wrongNoteLowest, wrongNoteHighest),
            reason: t.id,
          );
        }
        final last = notes.last;
        final seconds = (last.startBeat + last.beats) * 60 / t.bpm;
        expect(seconds, inInclusiveRange(3, 13), reason: t.id);
        for (var i = 1; i < notes.length; i++) {
          expect(
            notes[i].startBeat,
            greaterThanOrEqualTo(notes[i - 1].startBeat + notes[i - 1].beats),
          );
        }
      }
    });

    test('only the two chromatic tunes leave their written key', () {
      const chromatic = {'fur-elise', 'mountain-king'};
      for (final t in famousTunes) {
        expect(t.chromatic, chromatic.contains(t.id), reason: t.id);
      }
    });

    test('a typing mistake throws instead of sounding wrong', () {
      expect(() => parseTune('C4 H4'), throwsFormatException);
      expect(() => parseTune('C4:0'), throwsFormatException);
      expect(parseTune('C4 r:2 Bb4:0.5').last.startBeat, 3);
      expect(parseTune('Bb4').single.midi, 70);
      expect(parseTune('F#5').single.midi, 78);
    });

    test('national anthems stay out', () {
      final text = File(
        'lib/domain/perception/famous_tunes.dart',
      ).readAsStringSync().toLowerCase();
      expect(text, isNot(contains('istiklal')));
      expect(text, isNot(contains('anthem')));
    });
  });

  group('questions', () {
    test('exactly one note differs, never the first, always as ruled', () {
      for (var level = 0; level < wrongNoteLevels.length; level++) {
        final rules = wrongNoteLevels[level];
        for (var seed = 0; seed < 300; seed++) {
          final round = buildWrongNoteRound(level, math.Random(seed));
          expect(round.length, 6);
          expect({for (final q in round) q.tune.id}.length, 6);
          for (final q in round) {
            final changed = [
              for (var i = 0; i < q.length; i++)
                if (q.played[i].midi != q.correct[i].midi) i,
            ];
            expect(changed, [q.wrongIndex]);
            expect(q.wrongIndex, greaterThan(0));
            expect(q.wrongNumber, q.wrongIndex + 1);
            expect(rules.steps, contains((q.wrongMidi - q.rightMidi).abs()));
            final scale = {
              for (final pc in q.tune.scale) (pc + q.transpose) % 12,
            };
            expect(scale.contains(q.wrongMidi % 12), rules.inKey);
            expect(
              q.correct[q.wrongIndex].beats * q.secondsPerBeat,
              greaterThanOrEqualTo(rules.minSeconds),
            );
            for (final n in [...q.played, ...q.correct]) {
              expect(
                n.midi,
                inInclusiveRange(wrongNoteLowest, wrongNoteHighest),
              );
            }
            for (var i = 0; i < q.length; i++) {
              expect(q.played[i].startBeat, q.correct[i].startBeat);
              expect(q.played[i].beats, q.correct[i].beats);
            }
          }
        }
      }
    });

    test('black keys are written as the key writes them', () {
      for (var seed = 0; seed < 200; seed++) {
        for (final q in buildWrongNoteRound(1, math.Random(seed))) {
          final tonic = (q.tune.tonic + q.transpose) % 12;
          if (q.tune.minor) {
            expect(q.sharpFor(60 + (tonic + 11) % 12), isTrue);
          } else {
            // G, D, A, E, B, F♯ major take sharps; the others flats.
            expect(q.sharpFor(61), {7, 2, 9, 4, 11, 6}.contains(tonic));
          }
        }
      }
    });

    test('the same seed gives the same round', () {
      String key(List<WrongNoteQuestion> r) => [
        for (final q in r)
          '${q.tune.id}/${q.transpose}/${q.wrongIndex}/${q.wrongMidi}',
      ].join(' ');
      expect(
        key(buildWrongNoteRound(1, math.Random(4))),
        key(buildWrongNoteRound(1, math.Random(4))),
      );
      expect(
        key(buildWrongNoteRound(1, math.Random(4))),
        isNot(key(buildWrongNoteRound(1, math.Random(5)))),
      );
    });

    test('every level has two rounds of fresh tunes', () {
      for (var level = 0; level < wrongNoteLevels.length; level++) {
        final open = famousTunes.where(
          (t) => wrongNoteOptions(t, wrongNoteLevels[level]).isNotEmpty,
        );
        expect(open.length, greaterThanOrEqualTo(12), reason: '$level');
        final first = buildWrongNoteRound(level, math.Random(1));
        final ids = {for (final q in first) q.tune.id};
        final second = buildWrongNoteRound(level, math.Random(2), recent: ids);
        expect(second.any((q) => ids.contains(q.tune.id)), isFalse);
      }
    });

    test('the answer is spread over the tune, not stuck in one place', () {
      final seen = <int, int>{};
      for (var seed = 0; seed < 400; seed++) {
        for (final q in buildWrongNoteRound(1, math.Random(seed))) {
          seen.update(q.wrongIndex, (n) => n + 1, ifAbsent: () => 1);
        }
      }
      expect(seen.length, greaterThanOrEqualTo(10));
      expect(seen.values.reduce(math.max), lessThan(2400 * 0.2));
    });
  });
}
