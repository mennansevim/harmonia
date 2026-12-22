import '../domain/assignment.dart';
import '../domain/resource.dart';
import '../domain/work.dart';
import '../online/choir_backend.dart';
import 'choir_store.dart';

/// The choir's repertoire (KORO-REF-01 F2): works, the assignments that use
/// them, and the way from old assignments to works. The lists themselves
/// stay in [ChoirStore].
class WorkRepo {
  WorkRepo(this._store);
  final ChoirStore _store;

  /// Works can be kept in [choirId]. An online choir needs a server that
  /// knows them; until then the screens offer nothing new.
  bool supported(String choirId) =>
      !_store.onlineChoirIds.contains(choirId) ||
      _store.workServers.contains(choirId);

  /// By title.
  List<Work> of(String choirId) =>
      _store.works.where((w) => w.choirId == choirId).toList()
        ..sort((a, b) => titleKey(a.title).compareTo(titleKey(b.title)));

  Work? work(String? id) =>
      id == null ? null : _store.works.where((w) => w.id == id).firstOrNull;

  /// Soonest due first, like the assignment list.
  List<Assignment> assignmentsWith(Work w) => [
    for (final a in _store.assignmentsOf(w.choirId))
      if (a.pieces.any((p) => p.workId == w.id)) a,
  ];

  /// Its files that are on hand to every member, the newest first.
  List<ReferenceAsset> midiOf(Work w) => [
    for (final id in w.midiIds.reversed)
      if (_store.reference(id) case final r? when r.shareable) r,
  ];

  List<ChoirResource> resourcesOf(Work w) => [
    for (final r in _store.resourcesOf(w.choirId))
      if (w.resourceIds.contains(r.id)) r,
  ];

  /// The Drive folder for the files of [piece].
  String folderOf(AssignmentPiece piece) =>
      work(piece.workId)?.folder ?? piece.title;

  /// Pieces that belong to no work yet, grouped by title. A proposal.
  List<WorkGroup> suggestions(String choirId) =>
      suggestWorks(_store.assignmentsOf(choirId), of(choirId));

  void _check(String choirId) {
    _store.needConductor(choirId);
    if (!supported(choirId)) throw StateError('No works on this server');
  }

  /// [folderTitle] names the Drive folder when it is not the title: files
  /// sent before the work was made are under the name used then.
  Future<Work> create({
    required String choirId,
    required String title,
    String composer = '',
    String voicing = 'SATB',
    List<String> midiIds = const [],
    String? folderTitle,
  }) async {
    final work = Work(
      id: _store.newHex(),
      choirId: choirId,
      title: title.trim(),
      folder: freeFolder(
        folderTitle ?? title,
        composer,
        of(choirId).map((w) => w.folder),
      ),
      createdAt: _store.now.toUtc(),
      composer: composer.trim(),
      voicing: voicing,
      midiIds: midiIds,
    );
    await save(work);
    return work;
  }

  /// Adds or replaces [work].
  Future<void> save(Work work) async {
    _check(work.choirId);
    if (_store.isOnline(work.choirId)) await _store.remote!.putWork(work);
    _store.works
      ..removeWhere((w) => w.id == work.id)
      ..add(work);
    await _store.save();
  }

  /// Applies [change] to the work as it stands now: an online choir is read
  /// first, so what another phone saved is kept.
  Future<void> update(Work w, Work Function(Work now) change) async {
    _check(w.choirId);
    if (_store.isOnline(w.choirId)) await _store.syncOnline(w.choirId);
    final now = work(w.id);
    if (now == null) {
      throw const ChoirBackendException(BackendProblem.outOfDate, 'work gone');
    }
    await save(change(now));
  }

  /// Keeps [referenceId] with the work, as its newest file.
  Future<void> addMidi(Work w, String referenceId) => update(
    w,
    (now) => now.revised(
      midiIds: [
        for (final id in now.midiIds)
          if (id != referenceId) id,
        referenceId,
      ],
    ),
  );

  bool canRemove(Work w) => assignmentsWith(w).isEmpty;

  /// Only a work no assignment uses can go. Its files stay in the library
  /// and in Drive.
  Future<void> remove(Work w) async {
    _check(w.choirId);
    if (_store.isOnline(w.choirId)) await _store.syncOnline(w.choirId);
    if (!canRemove(w)) {
      throw const ChoirBackendException(BackendProblem.outOfDate, 'in use');
    }
    if (_store.isOnline(w.choirId)) await _store.remote!.deleteWork(w);
    _store.works.removeWhere((x) => x.id == w.id);
    await _store.save();
  }

  /// Makes the works the conductor confirmed and points their pieces at
  /// them. Titles, takes and "ready" marks stay as they are. Works go
  /// first, so a run cut short can simply be started again: what is linked
  /// is no longer proposed, and a work without its pieces yet is found by
  /// its title.
  Future<void> link(String choirId, List<WorkGroup> groups) async {
    _check(choirId);
    if (_store.isOnline(choirId)) await _store.syncOnline(choirId);
    final workOf = <(String, String), String>{};
    final made = <String>{};
    for (final g in groups) {
      // A file the choir no longer has would only be refused.
      final midi = [
        for (final id in g.midiIds)
          if (_store.reference(id) != null) id,
      ];
      // A run cut short may have linked some of these pieces already, or
      // left a work with this title that no piece has yet.
      final kept =
          work(g.existing?.id) ??
          g.pieces
              .map(
                (at) => work(
                  _store.assignments
                      .where((a) => a.id == at.$1.id)
                      .firstOrNull
                      ?.piece(at.$2.id)
                      ?.workId,
                ),
              )
              .nonNulls
              .firstOrNull ??
          of(choirId)
              .where(
                (w) =>
                    titleKey(w.title) == titleKey(g.title) &&
                    !made.contains(w.id) &&
                    canRemove(w),
              )
              .firstOrNull;
      final Work w;
      if (kept == null) {
        w = await create(
          choirId: choirId,
          title: g.title,
          composer: g.composer,
          voicing: g.voicing,
          midiIds: midi,
          folderTitle: g.pieces.last.$2.title,
        );
      } else {
        w = kept.revised(
          title: g.title,
          // Emptied on purpose only where the conductor saw the composer.
          composer: g.composer.isEmpty && g.existing == null
              ? kept.composer
              : g.composer,
          voicing: g.voicing,
          midiIds: [...midi, ...kept.midiIds.where((id) => !midi.contains(id))],
        );
        await save(w);
      }
      for (final (a, p) in g.pieces) {
        workOf[(a.id, p.id)] = w.id;
      }
      made.add(w.id);
    }
    for (final a in _store.assignmentsOf(choirId)) {
      if (!a.pieces.any((p) => workOf.containsKey((a.id, p.id)))) continue;
      await _store.replaceAssignment(
        a.withPieces([
          for (final p in a.pieces)
            // One linked meanwhile keeps its work.
            p.workId == null ? p.withWork(workOf[(a.id, p.id)]) : p,
        ]),
      );
    }
  }
}
