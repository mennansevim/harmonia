import 'dart:convert';

/// A teacher's verdict on one step.
enum ReviewStatus { pending, ok, change, remove }

extension ReviewStatusLabel on ReviewStatus {
  String get label => switch (this) {
    ReviewStatus.pending => 'Bakılmadı',
    ReviewStatus.ok => 'Uygun',
    ReviewStatus.change => 'Değişmeli',
    ReviewStatus.remove => 'Çıkarılmalı',
  };
}

class ReviewNote {
  const ReviewNote({this.status = ReviewStatus.pending, this.text = ''});
  final ReviewStatus status;
  final String text;

  bool get isEmpty => status == ReviewStatus.pending && text.trim().isEmpty;

  ReviewNote copyWith({ReviewStatus? status, String? text}) =>
      ReviewNote(status: status ?? this.status, text: text ?? this.text);

  Map<String, Object?> toJson() => {'status': status.name, 'text': text};

  static ReviewNote fromJson(Object? json) {
    if (json is! Map) return const ReviewNote();
    final status = ReviewStatus.values
        .where((s) => s.name == json['status'])
        .firstOrNull;
    final text = json['text'];
    return ReviewNote(
      status: status ?? ReviewStatus.pending,
      text: text is String ? text : '',
    );
  }
}

/// The teacher's proposal: an order of step ids and a note per step id.
/// Kept apart from the curriculum: nothing here changes what the app plays.
///
/// Ids the app no longer has are kept (a note is never lost); ids the app
/// gained since are placed after the step that precedes them in the app's
/// own order.
class ReviewNotes {
  ReviewNotes({
    List<String>? order,
    Map<String, ReviewNote>? notes,
    this.reviewer = '',
    this.general = '',
  }) : order = order ?? [],
       notes = notes ?? {};

  static const schema = 'vocalart-teacher-review-v1';

  final List<String> order;
  final Map<String, ReviewNote> notes;
  String reviewer;

  /// A note on the whole flow, not on one step.
  String general;

  ReviewNote noteOf(String id) => notes[id] ?? const ReviewNote();

  void setNote(String id, ReviewNote note) {
    if (note.isEmpty) {
      notes.remove(id);
    } else {
      notes[id] = note;
    }
  }

  /// The order to show for [appOrder] (the catalog's ids): the saved order
  /// first, new ids slotted after their predecessor in [appOrder].
  List<String> resolve(List<String> appOrder) {
    final known = appOrder.toSet();
    final out = [
      for (final id in order)
        if (known.contains(id)) id,
    ];
    final placed = out.toSet();
    for (final (i, id) in appOrder.indexed) {
      if (placed.contains(id)) continue;
      var at = 0;
      for (var j = i - 1; j >= 0; j--) {
        final k = out.indexOf(appOrder[j]);
        if (k >= 0) {
          at = k + 1;
          break;
        }
      }
      out.insert(at, id);
      placed.add(id);
    }
    return out;
  }

  /// Steps the teacher moved: the fewest steps that, taken out, leave the
  /// rest in the app's order (outside the longest run kept in app order).
  /// Swapping two neighbours marks one step, not every step after it.
  /// Maps each moved id to its position in the app's order.
  static Map<String, int> moved(List<String> appOrder, List<String> shown) {
    final app = {for (final (i, id) in appOrder.indexed) id: i};
    final seq = [
      for (final id in shown)
        if (app.containsKey(id)) id,
    ];
    // Longest increasing subsequence of app positions (patience sorting).
    final tails = <int>[]; // index into seq of the smallest tail per length
    final prev = List<int>.filled(seq.length, -1);
    for (var i = 0; i < seq.length; i++) {
      final v = app[seq[i]]!;
      var lo = 0, hi = tails.length;
      while (lo < hi) {
        final mid = (lo + hi) >> 1;
        if (app[seq[tails[mid]]]! < v) {
          lo = mid + 1;
        } else {
          hi = mid;
        }
      }
      if (lo > 0) prev[i] = tails[lo - 1];
      if (lo == tails.length) {
        tails.add(i);
      } else {
        tails[lo] = i;
      }
    }
    final kept = <String>{};
    for (var i = tails.isEmpty ? -1 : tails.last; i >= 0; i = prev[i]) {
      kept.add(seq[i]);
    }
    return {
      for (final id in seq)
        if (!kept.contains(id)) id: app[id]!,
    };
  }

  Map<String, Object?> toJson() => {
    'schema': schema,
    'reviewer': reviewer,
    'general': general,
    'order': order,
    'notes': {for (final e in notes.entries) e.key: e.value.toJson()},
  };

  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  /// Reads [source]; throws [FormatException] for another schema or shape.
  static ReviewNotes decode(String source) {
    final json = jsonDecode(source);
    if (json is! Map || json['schema'] != schema) {
      throw const FormatException('Not a Vocalart teacher review file');
    }
    final order = json['order'];
    final notes = json['notes'];
    return ReviewNotes(
      order: order is List
          ? [
              for (final o in order)
                if (o is String) o,
            ]
          : [],
      notes: notes is Map
          ? {
              for (final e in notes.entries)
                if (e.key is String)
                  e.key as String: ReviewNote.fromJson(e.value),
            }
          : {},
      reviewer: json['reviewer'] is String ? json['reviewer'] as String : '',
      general: json['general'] is String ? json['general'] as String : '',
    );
  }
}

/// One row of the Markdown report.
typedef ReportRow = ({
  String id,
  String group,
  String path,
  String title,

  /// The step's position in the app's own order when the teacher moved it;
  /// null when it is where the app has it.
  int? movedFrom,
});

/// A readable report for the product owner: the teacher's order with each
/// step's status and note, moved steps marked with their app position.
String reviewMarkdown(
  ReviewNotes notes,
  List<ReportRow> shown, {
  required DateTime now,
}) {
  final b = StringBuffer()
    ..writeln('# Vocalart öğretmen incelemesi')
    ..writeln()
    ..writeln(
      '- İnceleyen: ${notes.reviewer.trim().isEmpty ? '—' : notes.reviewer.trim()}',
    )
    ..writeln('- Tarih: ${now.toIso8601String().substring(0, 10)}')
    ..writeln('- Adım sayısı: ${shown.length}');
  final counts = <ReviewStatus, int>{};
  for (final r in shown) {
    final s = notes.noteOf(r.id).status;
    counts[s] = (counts[s] ?? 0) + 1;
  }
  b.writeln(
    '- Durum: ${[for (final s in ReviewStatus.values) '${s.label} ${counts[s] ?? 0}'].join(' · ')}',
  );
  if (notes.general.trim().isNotEmpty) {
    b
      ..writeln()
      ..writeln('## Genel not')
      ..writeln()
      ..writeln(notes.general.trim());
  }
  String? group;
  for (final (i, r) in shown.indexed) {
    if (r.group != group) {
      group = r.group;
      b
        ..writeln()
        ..writeln('## $group')
        ..writeln();
    }
    final note = notes.noteOf(r.id);
    final movedMark = r.movedFrom == null
        ? ''
        : ' _(taşındı; uygulamada ${r.movedFrom! + 1}. sıra)_';
    b.writeln(
      '${i + 1}. **${r.title}** — ${r.path} · `${note.status.label}`$movedMark',
    );
    if (note.text.trim().isNotEmpty) {
      for (final line in note.text.trim().split('\n')) {
        b.writeln('   > $line');
      }
    }
  }
  return b.toString();
}
