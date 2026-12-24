import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/learning_package.dart';
import '../learn/package_flow.dart';
import '../settings/settings_tab.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';
import '../ui/study_page_header.dart';
import 'exercise_catalog.dart';
import 'exercise_tab_parts.dart';
import 'wrong_note_screen.dart';

/// The "Egzersizler" tab (every learner, ADR-035) with its two sides:
/// "Programım" (the package's one next step) and "Serbest çalışma".
///
/// SERBEST-01 (2026-12-22): free practice used to be a catalog that a
/// learner with a programme could not reach from the tab. It now sits one
/// tap away and asks one question at a time: a game to start at once, then
/// four things to do; the lists wait behind them. Status tags stay honest
/// about what is experimental, draft or still waiting for recordings.
class KoroHub extends StatefulWidget {
  const KoroHub({super.key, this.asTab = false, this.freePractice = false});

  /// Shown as the home "Egzersizler" tab: no back button, a profile button.
  final bool asTab;

  /// Opens on "Serbest çalışma" alone, without the switch: for links that
  /// mean free practice.
  final bool freePractice;

  @override
  State<KoroHub> createState() => _KoroHubState();
}

class _KoroHubState extends State<KoroHub> {
  var _free = false;

  @override
  Widget build(BuildContext context) {
    final cursor = TrainerScope.of(context).store.packageCursor;
    final both = !widget.freePractice && cursor != null;
    final free = !both || _free;
    return _Page(
      title: widget.freePractice
          ? freePracticeTitle
          : tr('Egzersizler', 'Exercises'),
      subtitle: free
          ? tr('Canın ne çalışmak istiyor?', 'What do you feel like doing?')
          : tr('Programın', 'Your programme'),
      asTab: widget.asTab,
      children: [
        if (both) ...[
          _SideSwitch(free: free, onChanged: (v) => setState(() => _free = v)),
          const SizedBox(height: 18),
        ],
        if (free)
          _FreePractice(cursor: cursor)
        else
          PackageHero(cursor: cursor),
      ],
    );
  }
}

/// One name for it everywhere.
String get freePracticeTitle => tr('Serbest çalışma', 'Free practice');

/// The areas in the order they are offered, each as something to do.
const _areas = [
  ExerciseArea.ear,
  ExerciseArea.rhythm,
  ExerciseArea.voice,
  ExerciseArea.exam,
];

extension _AreaAction on ExerciseArea {
  String get action => switch (this) {
    ExerciseArea.rhythm => tr('Ritim tut', 'Keep the beat'),
    ExerciseArea.voice => tr('Sesini çalıştır', 'Use your voice'),
    ExerciseArea.exam => tr('Sınava hazırlan', 'Prepare for an exam'),
    _ => tr('Dinle ve bul', 'Listen and find'),
  };

  String get detail => switch (this) {
    ExerciseArea.rhythm => tr('Dokun, alkışla, yaz', 'Tap, clap, write'),
    ExerciseArea.voice => tr('Nefes, ısınma, ezgi', 'Breath, warm-up, melody'),
    ExerciseArea.exam => tr('Deneme sınavı, eser', 'Mock exam, piece'),
    _ => tr('Oyunlar, nota, aralık', 'Games, notes, intervals'),
  };
}

/// Shared frame of the tab and its lists.
class _Page extends StatelessWidget {
  const _Page({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.asTab = false,
  });
  final String title, subtitle;
  final List<Widget> children;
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
            title: title,
            subtitle: subtitle,
            leading: asTab
                ? null
                : BackSquare(onTap: () => Navigator.of(context).maybePop()),
            actions: asTab ? const [ProfileButton()] : const [],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    ),
  );
}

/// "Programım | Serbest çalışma". Its own widget because the labels must
/// shrink, not wrap, with very large text.
class _SideSwitch extends StatelessWidget {
  const _SideSwitch({required this.free, required this.onChanged});
  final bool free;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: TC.card,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        for (final v in const [false, true])
          Expanded(
            child: Semantics(
              button: true,
              selected: v == free,
              child: GestureDetector(
                key: Key(v ? 'side_free' : 'side_programme'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  tapHaptic(context);
                  onChanged(v);
                },
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: v == free ? TC.primarySoft : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      v ? freePracticeTitle : tr('Programım', 'My programme'),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: v == free ? TC.primary : TC.body,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// First screen of free practice: start a game now, or pick what to do.
class _FreePractice extends StatelessWidget {
  const _FreePractice({required this.cursor});
  final PackageCursor? cursor;

  @override
  Widget build(BuildContext context) {
    final rows = _rows(context);
    final recent = [
      for (final id in _recentIds(TrainerScope.of(context).store))
        for (final r in rows)
          if (r.id == id && r.open != null) r,
    ];
    final review = rows.where((r) => r.id == 'lib_review').firstOrNull;
    // Two tiles side by side need room for their names.
    final wide =
        MediaQuery.sizeOf(context).width /
            (MediaQuery.textScalerOf(context).scale(16) / 16) >=
        300;
    Widget tile(ExerciseArea a) => AreaTile(
      area: a,
      title: a.action,
      detail: a.detail,
      onTap: () => _push(context, _AreaPage(area: a)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GameHero(level: TrainerScope.of(context).store.wrongNoteLevel),
        if (review != null) ...[const SizedBox(height: 6), review.child],
        _Section(tr('Ne yapmak istersin?', 'What would you like to do?'), ''),
        Column(
          key: const Key('lib_categories'),
          children: [
            if (wide)
              for (var i = 0; i < _areas.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: tile(_areas[i])),
                        const SizedBox(width: 10),
                        Expanded(child: tile(_areas[i + 1])),
                      ],
                    ),
                  ),
                )
            else
              for (final a in _areas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: tile(a),
                ),
          ],
        ),
        if (recent.isNotEmpty) ...[
          _Section(tr('Son açtıkların', 'Opened recently'), ''),
          Wrap(
            key: const Key('lib_recent'),
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in recent)
                _RecentPill(
                  key: Key('recent_${r.id}'),
                  title: r.title,
                  onTap: r.open!,
                ),
            ],
          ),
        ],
        // PKG-01: a learner who left the package can start it again here
        // (with a confirmation).
        if (cursor == null) ...[
          const SizedBox(height: 14),
          const PackageStartCard(),
        ],
        const SizedBox(height: 6),
        Center(
          child: TextLink(
            key: const Key('lib_all'),
            tr('Tüm egzersizler ve arama', 'All exercises and search'),
            onTap: () => _push(context, const _AllPage()),
          ),
        ),
      ],
    );
  }
}

void _push(BuildContext context, Widget page) =>
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));

/// The game that needs nothing but ears, one tap away.
class _GameHero extends StatelessWidget {
  const _GameHero({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) => HeroCard(
    key: const Key('free_hero'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          trCaps(
            tr('Oyun · zorluk ${level + 1}', 'Game · difficulty ${level + 1}'),
          ),
          style: TT.heroCaps,
        ),
        const SizedBox(height: 8),
        Text(
          tr('Yanlış notayı bul', 'Find the wrong note'),
          style: TT.title.copyWith(
            color: TC.onHero,
            fontSize: 20,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          tr(
            'Bildiğin ezgide tek nota değişti. Hangisi?',
            'One note changed in a tune you know. Which one was it?',
          ),
          style: TextStyle(color: TC.heroMuted, fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 14),
        BigButton(
          key: const Key('free_hero_start'),
          label: tr('Oyna', 'Play'),
          icon: Ic.play,
          onPressed: () {
            _remember(TrainerScope.of(context).store, 'koro_wrong_note');
            pushExercise(context, const WrongNoteScreen());
          },
        ),
      ],
    ),
  );
}

class _RecentPill extends StatelessWidget {
  const _RecentPill({super.key, required this.title, required this.onTap});
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () {
      tapHaptic(context);
      onTap();
    },
    style: TextButton.styleFrom(
      backgroundColor: TC.card,
      foregroundColor: TC.ink,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    icon: Icon(Ic.history, size: 16, color: TC.primary),
    label: Text(title, style: TT.title.copyWith(height: 1.2)),
  );
}

/// One area's exercises: games first, unfinished work last and named so.
class _AreaPage extends StatelessWidget {
  const _AreaPage({required this.area});
  final ExerciseArea area;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final r in _rows(context))
        if (r.area == area) r,
    ];
    return _Page(
      key: Key('area_${area.name}'),
      title: area.action,
      subtitle: area.detail,
      children: [
        for (final (kind, label) in [
          (_Kind.game, tr('Oyunlar', 'Games')),
          (_Kind.path, tr('Konu seç', 'Pick a topic')),
          (_Kind.practice, tr('Alıştırmalar', 'Practice')),
          (_Kind.lab, tr('Deneme aşamasında', 'Still being tested')),
          (_Kind.soon, null),
        ])
          if (rows.any((r) => r.kind == kind)) ...[
            if (label != null) _SubSection(label),
            for (final r in rows)
              if (r.kind == kind) r.child,
          ],
        if (rows.any((r) => r.kind == _Kind.lab)) const _DraftNote(),
      ],
    );
  }
}

/// Everything in one list, with a search by name.
class _AllPage extends StatefulWidget {
  const _AllPage();
  @override
  State<_AllPage> createState() => _AllPageState();
}

class _AllPageState extends State<_AllPage> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Turkish-aware lower case for the search ("İ" → "i", "I" → "ı").
  static String _fold(String s) =>
      s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

  @override
  Widget build(BuildContext context) {
    final rows = _rows(context);
    final query = _fold(_query.trim());
    final found = [
      for (final r in rows)
        if (_fold(r.title).contains(query) ||
            _fold(r.area.label).contains(query) ||
            _fold(r.area.action).contains(query))
          r,
    ];
    return _Page(
      title: tr('Tüm egzersizler', 'All exercises'),
      subtitle: tr('Adını yaz ya da listeden seç', 'Type a name or pick one'),
      children: [
        _SearchField(
          controller: _search,
          onChanged: (v) => setState(() => _query = v),
        ),
        if (query.isEmpty)
          for (final a in _areas) ...[
            _Section(a.action, ''),
            for (final r in rows)
              if (r.area == a) r.child,
          ]
        else ...[
          _Section(
            tr('Arama', 'Search'),
            tr('${found.length} sonuç', '${found.length} results'),
            key: const Key('lib_search_results'),
          ),
          if (found.isEmpty) const _Empty(),
          for (final r in found) r.child,
        ],
        if (found.any((r) => r.kind == _Kind.lab)) const _DraftNote(),
      ],
    );
  }
}

class _DraftNote extends StatelessWidget {
  const _DraftNote();
  @override
  Widget build(BuildContext context) => Padding(
    key: const Key('lib_draft_note'),
    padding: const EdgeInsets.only(top: 18),
    child: Text(draftNoteText, style: TT.small),
  );
}

const _recentKey = 'free_recent';

/// The last three exercises opened from free practice, newest first. Opened,
/// not finished: nothing about practice is claimed from it.
List<String> _recentIds(TrainerStore store) =>
    switch (store.answers[_recentKey]) {
      final List<Object?> ids => ids.whereType<String>().take(3).toList(),
      _ => const [],
    };

void _remember(TrainerStore store, String id) {
  store.answers[_recentKey] = [
    id,
    ..._recentIds(store).where((e) => e != id).take(2),
  ];
  store.save();
}

enum _Kind { game, path, practice, soon, lab }

class _Row {
  const _Row(this.id, this.area, this.title, this.kind, this.child, this.open);

  /// The row's key as text, also what "Son açtıkların" stores.
  final String id;
  final ExerciseArea area;
  final String title;
  final _Kind kind;
  final Widget child;

  /// Null for work that is not open yet.
  final VoidCallback? open;
}

/// Every row with its area and kind: the catalog plus the rows that are not
/// plain catalog entries (review, range test, mock exam and the closed
/// 2/3/4-part echo).
List<_Row> _rows(BuildContext context) {
  final store = TrainerScope.of(context).store;
  final rangeText = rangeLabel(store);
  final due = store.dueReview.length;
  _Row row(
    String id,
    ExerciseArea area,
    _Kind kind,
    String title,
    VoidCallback onTap,
    ExerciseRow Function(VoidCallback open) child,
  ) {
    void open() {
      _remember(store, id);
      onTap();
    }

    return _Row(id, area, title, kind, child(open), open);
  }

  return [
    for (final e in exerciseEntries(context))
      row(
        (e.key! as ValueKey<String>).value,
        e.category,
        e.game
            ? _Kind.game
            : e.skill != null
            ? _Kind.path
            : e.lab
            ? _Kind.lab
            : _Kind.practice,
        e.title,
        e.onTap,
        (open) => ExerciseRow.entry(e, onTap: open),
      ),
    if (due > 0)
      row(
        'lib_review',
        ExerciseArea.ear,
        _Kind.practice,
        tr('Tekrar', 'Review'),
        () => openReview(context),
        (open) => ExerciseRow(
          key: const Key('lib_review'),
          icon: Ic.repeat,
          fill: TC.sun,
          ink: TC.onSun,
          title: tr('Tekrar', 'Review'),
          subtitle: tr('$due kart hazır', '$due cards ready'),
          onTap: open,
        ),
      ),
    row(
      'koro_range',
      ExerciseArea.voice,
      _Kind.practice,
      tr('Ses aralığını ölç', 'Measure your range'),
      () => openRangeTest(context),
      (open) => ExerciseRow(
        key: const Key('koro_range'),
        icon: Ic.ruler,
        fill: familyTint(StageTone.voice).$1,
        ink: familyTint(StageTone.voice).$2,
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
        onTap: open,
      ),
    ),
    row(
      'lib_mock_exam',
      ExerciseArea.exam,
      _Kind.practice,
      tr('Konservatuvar denemesi', 'Conservatory mock exam'),
      () => openMockExam(context),
      (open) => ExerciseRow(
        key: const Key('lib_mock_exam'),
        icon: Ic.graduationCap,
        fill: TC.warnSoft,
        ink: TC.warn,
        eyebrow: trCaps(tr('Deneme sınavı · puansız', 'Mock exam · unscored')),
        title: tr('Konservatuvar denemesi', 'Conservatory mock exam'),
        subtitle: tr(
          'Tek ses, çok ses, ezgi, ritim ve eser; jüri sırasıyla',
          'Single note, chords, melody, rhythm and piece; in jury order',
        ),
        onTap: open,
      ),
    ),
    // Waits for the recorded piano chords (AGENTS.md): named, never opened.
    _Row(
      'lib_soon_chords',
      ExerciseArea.exam,
      tr('2 / 3 / 4 sesli tekrar', '2 / 3 / 4-part echo'),
      _Kind.soon,
      const _SoonRow(),
      null,
    ),
  ];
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
  const _SubSection(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 10),
    child: Semantics(
      header: true,
      child: Text(text, style: TT.title.copyWith(color: TC.body)),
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
  const _Section(this.text, this.count, {super.key});
  final String text;
  final String count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(text, style: TT.section)),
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
