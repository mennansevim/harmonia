import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/teacher_review/review_notes.dart';
import 'package:resonia/teacher_review/review_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('notes and order survive encode / decode', () {
    final notes = ReviewNotes(order: ['b', 'a', 'c'], reviewer: 'Öğretmen')
      ..general = 'Genel olarak iyi'
      ..setNote('a', const ReviewNote(status: ReviewStatus.change, text: 'X'))
      ..setNote('c', const ReviewNote(status: ReviewStatus.ok));
    final back = ReviewNotes.decode(notes.encode());
    expect(back.order, ['b', 'a', 'c']);
    expect(back.reviewer, 'Öğretmen');
    expect(back.general, 'Genel olarak iyi');
    expect(back.noteOf('a').status, ReviewStatus.change);
    expect(back.noteOf('a').text, 'X');
    expect(back.noteOf('c').status, ReviewStatus.ok);
    expect(back.noteOf('b').isEmpty, isTrue);
  });

  test('an empty note is not stored', () {
    final notes = ReviewNotes()
      ..setNote('a', const ReviewNote(status: ReviewStatus.ok))
      ..setNote('a', const ReviewNote());
    expect(notes.notes, isEmpty);
  });

  test('another file is refused', () {
    expect(() => ReviewNotes.decode('{"x":1}'), throwsFormatException);
    expect(() => ReviewNotes.decode('[]'), throwsFormatException);
  });

  test('resolve keeps the saved order and slots new steps in', () {
    final notes = ReviewNotes(order: ['c', 'a', 'gone']);
    // The app gained "b" (after "a") and "d" (after "c"); "gone" left.
    expect(notes.resolve(['a', 'b', 'c', 'd']), ['c', 'd', 'a', 'b']);
  });

  test('resolve with no saved order is the app order', () {
    expect(ReviewNotes().resolve(['a', 'b']), ['a', 'b']);
  });

  test('moved marks only the steps the teacher moved', () {
    final app = ['a', 'b', 'c', 'd', 'e'];
    expect(ReviewNotes.moved(app, app), isEmpty);
    expect(ReviewNotes.moved(app, ['e', 'a', 'b', 'c', 'd']), {'e': 4});
    // Swapping two neighbours marks one of them.
    expect(ReviewNotes.moved(app, ['a', 'c', 'b', 'd', 'e']).length, 1);
  });

  test('a note on a step the app dropped is kept', () {
    final notes = ReviewNotes(order: ['old'])
      ..setNote('old', const ReviewNote(text: 'keep'));
    notes.resolve(['new']);
    expect(ReviewNotes.decode(notes.encode()).noteOf('old').text, 'keep');
  });

  test('markdown report lists status, note and moves', () {
    final notes = ReviewNotes(reviewer: 'A')
      ..setNote(
        'x',
        const ReviewNote(status: ReviewStatus.change, text: 'daha yavaş'),
      );
    final md = reviewMarkdown(notes, [
      (id: 'x', group: 'G', path: 'Seviye 1', title: 'Adım', movedFrom: 4),
      (id: 'y', group: 'G', path: 'Seviye 1', title: 'Diğer', movedFrom: null),
    ], now: DateTime(2026, 12, 15));
    expect(md, contains('İnceleyen: A'));
    expect(md, contains('2026-12-15'));
    expect(md, contains('**Adım**'));
    expect(md, contains('`Değişmeli`'));
    expect(md, contains('> daha yavaş'));
    expect(md, contains('uygulamada 5. sıra'));
    expect(md, isNot(contains('Diğer** — Seviye 1 · `Bakılmadı` _(')));
  });

  test('storage round trip and an unreadable copy set aside', () async {
    SharedPreferences.setMockInitialValues({
      'vocalart.teacherReview.v1': 'not json at all',
    });
    final storage = ReviewStorage();
    expect((await storage.load()).notes, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString('vocalart.teacherReview.v1.unreadable'),
      'not json at all',
    );
    final notes = ReviewNotes(order: ['a'])
      ..setNote('a', const ReviewNote(status: ReviewStatus.remove));
    await storage.save(notes);
    expect((await storage.load()).noteOf('a').status, ReviewStatus.remove);
  });
}
