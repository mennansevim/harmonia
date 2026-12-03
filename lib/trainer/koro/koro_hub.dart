import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../settings/settings_tab.dart';
import '../ui/kit.dart';
import '../ui/study_page_header.dart';
import '../ui/mascot_catalog.dart';
import 'exercise_catalog.dart';
import '../domain/learning_package.dart';
import '../learn/package_flow.dart';
import 'exercise_tab_parts.dart';

/// Exercise library ("Egzersizler" tab, for every learner — ADR-035): ear
/// training paths plus single-voice and 2/3/4-voice work built on the
/// Resonia capture/pitch core, filtered by category. Status tags stay honest
/// about what is experimental, draft or still waiting for recordings.
///
/// MOBILE-IA-01: compact shared title over DESIGN-EX10's category squares
/// and list rows; scheduling belongs to Today and its plan detail page.
class KoroHub extends StatefulWidget {
  const KoroHub({super.key, this.asTab = false, this.freePractice = false});

  /// Shown as the home "Egzersizler" tab: no back button, a profile button.
  final bool asTab;

  /// The whole catalog ("Serbest pratik"), opened from the package card.
  /// With an active package the tab itself shows the package first.
  final bool freePractice;

  @override
  State<KoroHub> createState() => _KoroHubState();
}

class _KoroHubState extends State<KoroHub> {
  var _area = ExerciseArea.ear;
  final _search = TextEditingController();
  var _query = '';

  /// The round area buttons, in the study's order (ENVATO-ADAPT-01).
  static const _areas = [
    ExerciseArea.ear,
    ExerciseArea.voice,
    ExerciseArea.rhythm,
    ExerciseArea.exam,
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static String _countLabel(int n) =>
      tr('$n egzersiz', n == 1 ? '1 exercise' : '$n exercises');

  /// Turkish-aware lower case for the search ("İ" → "i", "I" → "ı").
  static String _fold(String s) =>
      s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

  /// Every row of the tab with its area and kind: the catalog plus the
  /// rows that are not plain catalog entries (review, range test, mock exam
  /// and the closed 2/3/4-part echo).
  List<_Row> _rows(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final rangeText = rangeLabel(store);
    final due = store.dueReview.length;
    return [
      for (final e in exerciseEntries(context))
        _Row(
          e.category,
          e.title,
          e.skill != null
              ? _Kind.path
              : e.lab
              ? _Kind.lab
              : _Kind.practice,
          ExerciseRow.entry(e),
        ),
      if (due > 0)
        _Row(
          ExerciseArea.ear,
          tr('Tekrar', 'Review'),
          _Kind.practice,
          ExerciseRow(
            key: const Key('lib_review'),
            icon: Ic.repeat,
            fill: TC.sun,
            ink: TC.onSun,
            title: tr('Tekrar', 'Review'),
            subtitle: tr('$due kart hazır', '$due cards ready'),
            onTap: () async {
              await openReview(context);
              setState(() {});
            },
          ),
        ),
      _Row(
        ExerciseArea.voice,
        tr('Ses aralığını ölç', 'Measure your range'),
        _Kind.practice,
        ExerciseRow(
          key: const Key('koro_range'),
          icon: Ic.ruler,
          fill: TC.primarySoft,
          ink: TC.primary,
          title: tr('Ses aralığını ölç', 'Measure your range'),
          subtitle: rangeText == null
              ? tr(
                  'Piyanoyu dinle, tekrar et · mikrofon gerekli',
                  'Hear the piano, repeat it · microphone needed',
                )
              : tr(
                  'Son ölçüm: $rangeText · taslak',
                  'Last measured: $rangeText · draft',
                ),
          tag: tr('DENEYSEL', 'EXPERIMENTAL'),
          onTap: () => openRangeTest(context),
        ),
      ),
      _Row(
        ExerciseArea.exam,
        tr('Konservatuvar denemesi', 'Conservatory mock exam'),
        _Kind.practice,
        ExerciseRow(
          key: const Key('lib_mock_exam'),
          icon: Ic.graduationCap,
          fill: TC.warnSoft,
          ink: TC.warn,
          eyebrow: trCaps(
            tr('Deneme sınavı · puansız', 'Mock exam · unscored'),
          ),
          title: tr('Konservatuvar denemesi', 'Conservatory mock exam'),
          subtitle: tr(
            'Tek ses, çok ses, ezgi, ritim ve eser; jüri sırasıyla',
            'Single note, chords, melody, rhythm and piece; in jury order',
          ),
          onTap: () => openMockExam(context),
        ),
      ),
      // Waits for the recorded piano chords (AGENTS.md): named, never
      // opened.
      _Row(
        ExerciseArea.exam,
        tr('2 / 3 / 4 sesli tekrar', '2 / 3 / 4-part echo'),
        _Kind.soon,
        const _SoonRow(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final cursor = store.packageCursor;
    if (!widget.freePractice && cursor != null) {
      return _PackageHome(cursor: cursor, asTab: widget.asTab);
    }
    final rows = _rows(context);
    final query = _fold(_query.trim());
    final found = query.isEmpty
        ? const <_Row>[]
        : [
            for (final r in rows)
              if (_fold(r.title).contains(query) ||
                  _fold(r.area.label).contains(query))
                r,
          ];
    final inArea = [
      for (final r in rows)
        if (r.area == _area) r,
    ];
    final shown = query.isEmpty ? inArea : found;
    final anyLab = shown.any((r) => r.kind == _Kind.lab);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: softStageGradient()),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SoftPageHeader(
              title: widget.freePractice
                  ? tr('Serbest pratik', 'Free practice')
                  : tr('Egzersizler', 'Exercises'),
              subtitle: tr(
                'Bir alan seç, çalışmaya başla.',
                'Pick an area and start practising.',
              ),
              leading: widget.asTab
                  ? null
                  : BackSquare(onTap: () => Navigator.of(context).maybePop()),
              actions: widget.asTab ? const [ProfileButton()] : const [],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // PKG-01: learners who did not say they know music can
                  // start the package here (with a confirmation).
                  if (cursor == null &&
                      store.offersPackageStart &&
                      query.isEmpty) ...[
                    const SizedBox(height: 8),
                    const PackageStartCard(),
                  ],
                  _SearchField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  if (query.isEmpty) ...[
                    _Section(tr('Alanlar', 'Areas'), ''),
                    // One row of four; two rows of two only with large
                    // text, so an area never sits alone on a line.
                    LayoutBuilder(
                      key: const Key('lib_categories'),
                      builder: (context, box) {
                        final scale =
                            MediaQuery.textScalerOf(context).scale(16) / 16;
                        final perRow = scale > 1.4 && box.maxWidth < 360
                            ? 2
                            : 4;
                        final circles = [
                          for (final a in _areas)
                            AreaCircle(
                              area: a,
                              count: rows.where((r) => r.area == a).length,
                              selected: a == _area,
                              onTap: () => setState(() => _area = a),
                            ),
                        ];
                        return Column(
                          children: [
                            for (var r = 0; r < circles.length; r += perRow)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var i = r; i < r + perRow; i++)
                                    Expanded(child: circles[i]),
                                ],
                              ),
                          ],
                        );
                      },
                    ),
                    _Section(
                      _area.label,
                      _countLabel(inArea.length),
                      key: Key('area_${_area.name}'),
                      big: true,
                    ),
                    for (final (kind, label) in [
                      (_Kind.path, tr('Ders yolları', 'Lesson paths')),
                      (_Kind.practice, tr('Alıştırmalar', 'Practice')),
                      (_Kind.soon, null),
                      (_Kind.lab, tr('Laboratuvar', 'Lab')),
                    ])
                      if (inArea.any((r) => r.kind == kind)) ...[
                        if (label != null)
                          _SubSection(
                            label,
                            kind == _Kind.lab
                                ? tr('henüz bitmedi', 'not finished yet')
                                : null,
                          ),
                        for (final r in inArea)
                          if (r.kind == kind) r.child,
                      ],
                  ] else ...[
                    _Section(
                      tr('Arama', 'Search'),
                      tr('${found.length} sonuç', '${found.length} results'),
                      key: const Key('lib_search_results'),
                    ),
                    if (found.isEmpty) const _Empty(),
                    for (final r in found) r.child,
                  ],
                  if (anyLab)
                    Padding(
                      key: const Key('lib_draft_note'),
                      padding: const EdgeInsets.only(top: 18),
                      child: Text(draftNoteText, style: TT.small),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Kind { path, practice, soon, lab }

class _Row {
  const _Row(this.area, this.title, this.kind, this.child);
  final ExerciseArea area;
  final String title;
  final _Kind kind;
  final Widget child;
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: TextField(
      key: const Key('lib_search'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: TT.body,
      decoration: InputDecoration(
        hintText: tr(
          'Egzersiz ara: akor, ritim, nefes…',
          'Search: chords, rhythm, breath…',
        ),
        hintStyle: TT.body.copyWith(color: TC.muted),
        prefixIcon: Icon(Ic.search, color: TC.muted, size: 20),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: tr('Aramayı temizle', 'Clear search'),
                icon: Icon(Ic.x, color: TC.muted, size: 18),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
        filled: true,
        fillColor: TC.card,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: TC.primary, width: 1.5),
        ),
      ),
    ),
  );
}

class _SubSection extends StatelessWidget {
  const _SubSection(this.text, this.note);
  final String text;
  final String? note;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: TT.title.copyWith(color: TC.body)),
          ),
        ),
        if (note != null) Text(note!, style: TT.small),
      ],
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Column(
      children: [
        if (mascotEnabled(context)) ...[
          const MascotView(MascotState.quiet, size: 72, still: true),
          const SizedBox(height: 12),
        ],
        Text(
          tr('Egzersiz bulunamadı', 'No exercise found'),
          style: TT.title.copyWith(color: TC.body),
        ),
        const SizedBox(height: 4),
        Text(
          tr('Başka bir kelime dene.', 'Try another word.'),
          style: TT.small,
        ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.text, this.count, {super.key, this.big = false});
  final String text;
  final String count;
  final bool big;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: big ? TT.h3 : TT.section),
          ),
        ),
        Text(count, style: TT.small),
      ],
    ),
  );
}

/// "Coming soon" line for work that waits on recordings: muted, not a
/// button, so the placeholder stays closed.
class _SoonRow extends StatelessWidget {
  const _SoonRow();
  @override
  Widget build(BuildContext context) => Opacity(
    key: const Key('lib_soon_chords'),
    opacity: 0.7,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          Icon(Ic.piano, size: 18, color: TC.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tr('2 / 3 / 4 sesli tekrar', '2 / 3 / 4-part echo'),
              style: TT.small.copyWith(color: TC.body),
            ),
          ),
          const SizedBox(width: 8),
          Tag(tr('YAKINDA', 'COMING SOON'), color: TC.muted),
        ],
      ),
    ),
  );
}

/// Exercises with an active package (PKG-01): the package's one next step
/// first, then its level and free practice; the catalog sits behind
/// "Serbest pratik".
class _PackageHome extends StatelessWidget {
  const _PackageHome({required this.cursor, required this.asTab});
  final PackageCursor cursor;
  final bool asTab;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TC.canvas,
    body: DecoratedBox(
      decoration: BoxDecoration(gradient: softStageGradient()),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          SoftPageHeader(
            title: tr('Egzersizler', 'Exercises'),
            subtitle: tr('Programın', 'Your programme'),
            leading: asTab
                ? null
                : BackSquare(onTap: () => Navigator.of(context).maybePop()),
            actions: asTab ? const [ProfileButton()] : const [],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            child: PackageHero(cursor: cursor),
          ),
        ],
      ),
    ),
  );
}
