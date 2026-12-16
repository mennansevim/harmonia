import 'package:shared_preferences/shared_preferences.dart';

import 'review_notes.dart';

/// Keeps the teacher's notes in the browser (localStorage on the web build).
/// Nothing is uploaded: the teacher sends the exported file themselves.
class ReviewStorage {
  ReviewStorage([this._key = 'vocalart.teacherReview.v1']);
  final String _key;

  Future<ReviewNotes> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return ReviewNotes();
    try {
      return ReviewNotes.decode(raw);
    } on FormatException {
      // An unreadable copy is set aside, never overwritten silently.
      await prefs.setString('$_key.unreadable', raw);
      return ReviewNotes();
    }
  }

  Future<void> save(ReviewNotes notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, notes.encode());
  }
}
