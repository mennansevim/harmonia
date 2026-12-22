import 'assignment.dart';
import 'choir_json.dart';

/// One work of the choir's repertoire: what its scores, MIDI files,
/// recordings and assignments have in common (KORO-REF-01 F2). The
/// conductor writes it; every member reads it.
class Work {
  Work({
    required this.id,
    required this.choirId,
    required this.title,
    required this.folder,
    required this.createdAt,
    this.composer = '',
    this.voicing = 'SATB',
    List<String> midiIds = const [],
    List<String> resourceIds = const [],
  }) : midiIds = List.unmodifiable(midiIds.toSet()),
       resourceIds = List.unmodifiable(resourceIds.toSet()) {
    if (id.trim().isEmpty || choirId.trim().isEmpty) {
      throw ArgumentError('Work needs ids');
    }
    if (title.trim().isEmpty) throw ArgumentError('Work needs a title');
    if (folder.trim().isEmpty) throw ArgumentError('Work needs a folder');
  }

  static const maxTitle = 120;

  final String id;
  final String choirId;
  final String title;

  /// Its folder in the choir's Drive (`Eserler/<folder>`). Set once: a new
  /// title does not start a new folder.
  final String folder;
  final DateTime createdAt;
  final String composer;

  /// As the conductor labels it (SATB, SSAA…).
  final String voicing;

  /// [ReferenceAsset] ids, the newest last.
  final List<String> midiIds;

  /// [ChoirResource] ids: scores and rehearsal recordings of this work.
  final List<String> resourceIds;

  Work revised({
    String? title,
    String? composer,
    String? voicing,
    List<String>? midiIds,
    List<String>? resourceIds,
  }) => Work(
    id: id,
    choirId: choirId,
    title: title ?? this.title,
    folder: folder,
    createdAt: createdAt,
    composer: composer ?? this.composer,
    voicing: voicing ?? this.voicing,
    midiIds: midiIds ?? this.midiIds,
    resourceIds: resourceIds ?? this.resourceIds,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'choirId': choirId,
    'title': title,
    'folder': folder,
    'createdAt': writeTime(createdAt),
    'composer': composer,
    'voicing': voicing,
    'midiIds': midiIds,
    'resourceIds': resourceIds,
  };

  factory Work.fromJson(Map<String, Object?> json) => Work(
    id: reqId(json, 'id'),
    choirId: reqId(json, 'choirId'),
    title: req<String>(json, 'title'),
    folder: req<String>(json, 'folder'),
    createdAt: reqTime(json, 'createdAt'),
    composer: opt<String>(json, 'composer') ?? '',
    voicing: opt<String>(json, 'voicing') ?? 'SATB',
    midiIds: idList(json, 'midiIds'),
    resourceIds: idList(json, 'resourceIds'),
  );
}

/// "Gloria", " GLORIA" and "gloria" are one title. Turkish and English
/// i's are not told apart: either could be typed for the same work.
String titleKey(String title) => title
    .replaceAll('İ', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i')
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ');

/// [title] as the server names a Drive folder (`clean` in
/// supabase/functions/_shared/layout.ts), so a work made from existing
/// assignments keeps the folder its files are already in.
String folderName(String title) {
  final t = title
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final short = (t.length > 80 ? t.substring(0, 80) : t).trim();
  return short.isEmpty ? 'Adsız eser' : short;
}

/// A folder for a new work that none of [taken] uses: two different
/// "Gloria"s must not share one.
String freeFolder(String title, String composer, Iterable<String> taken) {
  final used = {for (final f in taken) titleKey(f)};
  bool free(String f) => !used.contains(titleKey(f));
  final plain = folderName(title);
  if (free(plain)) return plain;
  String tagged(String tag) {
    final room = 80 - tag.length - 3;
    final head = plain.length > room ? plain.substring(0, room) : plain;
    return folderName('$head ($tag)');
  }

  final by = folderName(composer);
  if (composer.trim().isNotEmpty) {
    final named = tagged(by.length > 40 ? by.substring(0, 40) : by);
    if (free(named)) return named;
  }
  for (var n = 2; ; n++) {
    if (free(tagged('$n'))) return tagged('$n');
  }
}

/// Where practice of [piece] is remembered: the work and the measures, so
/// it counts wherever the same passage is given again. Null for a piece of
/// no work, and for one whose passage is only described in words: "from
/// letter B" and "from letter D" cannot be told apart safely.
String? passageKey(AssignmentPiece piece) {
  final work = piece.workId;
  if (work == null) return null;
  if (piece.fromMeasure != null) {
    return '${workKeyPrefix(work)}${piece.fromMeasure}-${piece.toMeasure}';
  }
  return piece.sectionNote.trim().isEmpty ? '${workKeyPrefix(work)}all' : null;
}

String workKeyPrefix(String workId) => 'work:$workId/';

/// Pieces that seem to be one work. A proposal only: the conductor renames,
/// merges or splits it before anything is stored.
class WorkGroup {
  const WorkGroup({
    required this.title,
    required this.voicing,
    required this.pieces,
    this.composer = '',
    this.existing,
  });
  final String title;
  final String composer;
  final String voicing;

  /// Oldest assignment first.
  final List<(Assignment, AssignmentPiece)> pieces;

  /// A work already kept that these pieces will join.
  final Work? existing;

  /// The files its pieces use, the newest last.
  List<String> get midiIds => [
    ...{
      for (final (_, p) in pieces)
        if (p.midiReferenceId != null) p.midiReferenceId!,
    },
  ];

  WorkGroup withDetails({
    required String title,
    required String composer,
    required String voicing,
  }) => WorkGroup(
    title: title,
    composer: composer,
    voicing: voicing,
    pieces: pieces,
    existing: existing,
  );

  /// Both as one work, under this group's name.
  WorkGroup merged(WorkGroup other) => WorkGroup(
    title: title,
    composer: composer.isEmpty ? other.composer : composer,
    voicing: voicing,
    pieces: [...pieces, ...other.pieces]..sort(_oldestFirst),
    existing: existing ?? other.existing,
  );

  /// This group without piece [at], and that piece on its own.
  (WorkGroup, WorkGroup) split(int at) {
    final one = pieces[at];
    return (
      WorkGroup(
        title: title,
        composer: composer,
        voicing: voicing,
        pieces: [...pieces]..removeAt(at),
        existing: existing,
      ),
      WorkGroup(title: one.$2.title, voicing: one.$2.voicing, pieces: [one]),
    );
  }

  static int _oldestFirst(
    (Assignment, AssignmentPiece) a,
    (Assignment, AssignmentPiece) b,
  ) => a.$1.createdAt.compareTo(b.$1.createdAt);
}

/// Groups the pieces of [assignments] that belong to no work by title. One
/// whose title a work in [works] already has joins that work.
List<WorkGroup> suggestWorks(
  Iterable<Assignment> assignments,
  Iterable<Work> works,
) {
  final known = {for (final w in works) titleKey(w.title): w};
  final groups = <String, List<(Assignment, AssignmentPiece)>>{};
  for (final a in assignments) {
    for (final p in a.pieces) {
      if (p.workId == null) (groups[titleKey(p.title)] ??= []).add((a, p));
    }
  }
  return [
    for (final e in groups.entries)
      () {
        final pieces = e.value..sort(WorkGroup._oldestFirst);
        final latest = pieces.last.$2;
        final work = known[e.key];
        return WorkGroup(
          title: work?.title ?? latest.title.trim(),
          composer: work?.composer ?? '',
          voicing: work?.voicing ?? latest.voicing,
          pieces: pieces,
          existing: work,
        );
      }(),
  ]..sort((a, b) => titleKey(a.title).compareTo(titleKey(b.title)));
}
