import 'package:flutter/material.dart';

import '../../app/theme/resonia_theme.dart';
import '../../features/chord_exercise/chord_placeholder_screen.dart';
import '../../features/rhythm_imitation/rhythm_imitation_screen.dart';
import '../../features/single_tone_session/single_tone_session_screen.dart';
import '../app/scope.dart';
import '../domain/curriculum.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../exam/mock_exam_screen.dart';
import '../home/home_shell.dart' show focusTrainer, lessonShare;
import '../learn/lesson_flow.dart';
import '../learn/package_flow.dart';
import '../domain/learning_package.dart';
import '../learn/review_cards.dart';
import '../domain/pro_plan.dart';
import '../learn/skill_screen.dart';
import '../prepare/breath_screen.dart';
import '../prepare/warm_up_screen.dart';
import '../settings/settings_tab.dart';
import '../stats/stats_tab.dart';
import '../ui/kit.dart';
import '../../domain/content/rhythm_patterns.dart';
import 'clap_rhythm.dart';
import 'melody_echo.dart';
import 'range_test.dart';
import 'voice_count.dart';
import '../../domain/lang.dart';
import '../ui/mascot_catalog.dart';

/// Exercise library ("Egzersizler" tab, for every learner — ADR-035): ear
/// training paths plus single-voice and 2/3/4-voice work built on the
/// Resonia capture/pitch core, filtered by category. Status tags stay honest
/// about what is experimental, draft or still waiting for recordings.
class KoroHub extends StatefulWidget {
  const KoroHub({super.key, this.asTab = false, this.freePractice = false});

  /// Shown as the home "Egzersizler" tab: no back button, no own scaffold
  /// colour.
  final bool asTab;

  /// The whole catalog ("Serbest pratik"), opened from the package card.
  /// With an active package the tab itself shows the package first.
  final bool freePractice;

  @override
  State<KoroHub> createState() => _KoroHubState();
}

/// The main areas of the library (user decision 2026-11-15). The choir has
/// its own app mode and is not listed here.
/// Ear first (STRAT-04 design 2): the lesson paths and the "pick up" card
/// open the tab; chips and blocks follow this order.
enum _Category { all, ear, voice, exam }

extension on _Category {
  String get label => switch (this) {
    _Category.all => tr('Tümü', 'All'),
    _Category.ear => tr('Kulak ve Solfej', 'Ear & Solfège'),
    _Category.voice => tr('Ses Akademisi', 'Voice Academy'),
    _Category.exam => tr('Sınav Hazırlık', 'Exam Prep'),
  };

  /// What the area holds, under its heading.
  String get about => switch (this) {
    _Category.all => '',
    _Category.ear => tr(
      'Nota, aralık, akor, ezgi ve ritim',
      'Notes, intervals, chords, melody and rhythm',
    ),
    _Category.voice => tr(
      'Nefes, ses aralığı ve doğru perde',
      'Breath, vocal range and singing in tune',
    ),
    _Category.exam => tr(
      'Konservatuvar sınavına hazırlık',
      'Getting ready for the conservatory exam',
    ),
  };
}

class _Exercise {
  const _Exercise({
    this.key,
    required this.category,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.tag,
    this.progress,
    this.muted = false,
    this.lab = false,
    this.skill,
  });
  final Key? key;
  final _Category category;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Status label (DENEYSEL, TASLAK …); null for measured lesson paths.
  final String? tag;

  /// Lesson-path completion; only ear-training paths have one.
  final double? progress;
  final bool muted;

  /// Not finished yet (experimental, draft or coming soon): listed under
  /// the Laboratuvar heading, after the ready exercises.
  final bool lab;

  /// A lesson path: drawn as a coloured tile in the skill grid.
  final TrainerKind? skill;
}

class _KoroHubState extends State<KoroHub> {
  var _category = _Category.all;

  void _push(Widget screen, {bool legacy = false, bool deviceOnly = false}) {
    final scope = TrainerScope.of(context);
    if (!scope.liveAudio && (legacy || deviceOnly)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Bu çalışma yalnız cihazda açılır.',
              'This exercise opens on a device only.',
            ),
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            legacy ? Theme(data: ResoniaTheme.light(), child: screen) : screen,
      ),
    );
  }

  List<_Exercise> _exercises() {
    final scope = TrainerScope.of(context);
    final store = scope.store;
    final experimental = tr('DENEYSEL', 'EXPERIMENTAL');
    final draft = tr('TASLAK', 'DRAFT');
    return [
      _Exercise(
        key: const Key('lib_breath'),
        category: _Category.voice,
        icon: Ic.wind,
        title: tr('Nefes', 'Breath'),
        subtitle: tr(
          '2 dk · adım adım, mikrofonsuz',
          '2 min · guided, no microphone',
        ),
        onTap: () => _push(const BreathScreen()),
      ),
      _Exercise(
        key: const Key('lib_warmup'),
        category: _Category.voice,
        icon: Ic.music2,
        title: tr('Ses ısınması', 'Vocal warm-up'),
        subtitle: tr(
          '3 kısa kalıp · senin aralığında, mikrofonsuz',
          '3 short patterns · in your range, no microphone',
        ),
        tag: draft,
        lab: true,
        onTap: () => _push(const WarmUpScreen()),
      ),
      for (final kind in TrainerKind.values)
        _Exercise(
          key: Key('skill_${kind.id}'),
          category: _Category.ear,
          icon: trainerIcon(kind),
          title: kind.shortTitle,
          subtitle: tr(
            '${store.completedCount(kind)} / '
                '${trainerPaths[kind]!.lessonCount} ders · '
                '${lessonShare(store, kind)}',
            '${store.completedCount(kind)} / '
                '${trainerPaths[kind]!.lessonCount} lessons · '
                '${lessonShare(store, kind)}',
          ),
          progress: store.mastery(kind),
          skill: kind,
          onTap: () => openSkill(context, kind),
        ),
      _Exercise(
        category: _Category.voice,
        icon: Ic.speech,
        title: tr('Dinle ve söyle', 'Listen and sing'),
        subtitle: tr(
          'Tek notayı duy, aynı perdeyi söyle',
          'Hear a single note, sing the same pitch',
        ),
        tag: experimental,
        lab: true,
        onTap: () => _push(const SingleToneSessionScreen(), legacy: true),
      ),
      _Exercise(
        category: _Category.ear,
        icon: Ic.music2,
        title: tr('Ezgi tekrarı', 'Melody echo'),
        subtitle: tr(
          'Dinle, söyle, karşılaştır; kolaydan zora',
          'Listen, sing, compare; easy to hard',
        ),
        tag: experimental,
        lab: true,
        onTap: () => _push(const MelodyEchoScreen(), deviceOnly: true),
      ),
      _Exercise(
        category: _Category.ear,
        icon: Ic.pointer,
        title: tr('Ritim tekrarı', 'Rhythm echo'),
        subtitle: tr(
          'Duyduğun ritmi dokunarak tekrar et',
          'Tap back the rhythm you hear',
        ),
        tag: draft,
        lab: true,
        onTap: () => _push(
          RhythmImitationScreen(
            history: scope.history,
            passPercent: store.passPercent,
            initialPatternId:
                rhythmLadderPatterns[store.rhythmEchoLevel.clamp(
                      0,
                      rhythmLadderPatterns.length - 1,
                    )]
                    .exercise
                    .exercise
                    .id,
            onLevelPassed: (index) {
              if (index + 1 > store.rhythmEchoLevel &&
                  index + 1 < rhythmLadderPatterns.length) {
                store.rhythmEchoLevel = index + 1;
                store.save();
              }
            },
          ),
          legacy: true,
        ),
      ),
      _Exercise(
        key: const Key('koro_clap'),
        category: _Category.ear,
        icon: Ic.hand,
        title: tr('Alkışla ritim', 'Clap the rhythm'),
        subtitle: tr(
          'Dinle, sıra sende alkışla; aksak 5/8–10/8 dahil',
          'Listen, then clap it back; odd metres 5/8–10/8 included',
        ),
        tag: draft,
        lab: true,
        onTap: () => _push(const ClapRhythmScreen()),
      ),
      _Exercise(
        key: const Key('koro_voices'),
        category: _Category.ear,
        icon: Ic.layers,
        title: tr('Kaç ses duyuyorsun?', 'How many voices do you hear?'),
        subtitle: tr(
          '2, 3 ya da 4 sesli dokuyu ayırt et',
          'Tell 2, 3 or 4-part textures apart',
        ),
        tag: tr('DİNLEME', 'LISTENING'),
        onTap: () => _push(const VoiceCountScreen()),
      ),
      _Exercise(
        category: _Category.exam,
        icon: Ic.piano,
        title: tr('2 / 3 / 4 sesli tekrar', '2 / 3 / 4-part echo'),
        subtitle: tr(
          'Piyano kaydındaki sesleri tek tek söyle',
          'Sing each part of a piano recording in turn',
        ),
        tag: tr('YAKINDA', 'COMING SOON'),
        muted: true,
        lab: true,
        onTap: () => _push(const ChordPlaceholderScreen(), legacy: true),
      ),
    ];
  }

  String get _sectionTitle => _category == _Category.all
      ? tr('Tüm egzersizler', 'All exercises')
      : _category.label;

  static String _countLabel(int n) =>
      tr('$n egzersiz', n == 1 ? '1 exercise' : '$n exercises');

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final cursor = store.packageCursor;
    if (!widget.freePractice && cursor != null) {
      return _PackageHome(cursor: cursor, asTab: widget.asTab);
    }
    final range = store.koroRange?.split('-').map(int.tryParse).toList();
    final rangeText =
        range != null && range.length == 2 && range.every((m) => m != null)
        ? '${PitchClass.midiName(range[0]!, store.notation)} – ${PitchClass.midiName(range[1]!, store.notation)}'
        : null;
    final shown = [
      for (final c in _Category.values.skip(1))
        for (final e in _exercises())
          if (e.category == c && (_category == _Category.all || _category == c))
            e,
    ];
    final ready = [
      for (final e in shown)
        if (!e.lab) e,
    ];
    final lab = [
      for (final e in shown)
        if (e.lab) e,
    ];
    // The range test and the mock exam are cards, not grid items.
    bool cardOf(_Category c) =>
        (c == _Category.voice || c == _Category.exam || c == _Category.all);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        bottom: !widget.asTab,
        child: Column(
          children: [
            if (widget.asTab)
              tabHeader(
                tr('Ses laboratuvarı', 'Voice lab'),
                tr('Egzersizler', 'Exercises'),
                store.part == null
                    ? ''
                    : tr(
                        '${store.part!.title} aralığında çalışma',
                        'Practice in the ${store.part!.title.toLowerCase()} range',
                      ),
                trailing: const ProfileButton(),
              )
            else
              TopBar(
                title: widget.freePractice
                    ? tr('Serbest pratik', 'Free practice')
                    : tr('Egzersizler', 'Exercises'),
              ),
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              key: const Key('lib_categories'),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final c in _Category.values) ...[
                    if (c != _Category.all) const SizedBox(width: 8),
                    _CategoryChip(
                      key: Key('cat_${c.name}'),
                      label: c.label,
                      selected: c == _category,
                      onTap: () => setState(() => _category = c),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  if (cursor == null &&
                      store.offersPackageStart &&
                      _category == _Category.all) ...[
                    const SizedBox(height: 8),
                    const PackageStartCard(),
                    const SizedBox(height: 4),
                  ],
                  if (shown.isEmpty && !cardOf(_category)) ...[
                    _Section(_sectionTitle, _countLabel(0)),
                    const _Empty(),
                  ],
                  // One block per main area: its heading, its card (range
                  // test, mock exam) and its ready exercises.
                  for (final area in _Category.values.skip(1))
                    if ((_category == _Category.all || _category == area) &&
                        (cardOf(area) ||
                            ready.any((e) => e.category == area))) ...[
                      _Section(
                        area.label,
                        _category == _Category.all
                            ? ''
                            : _countLabel(
                                ready.where((e) => e.category == area).length,
                              ),
                        key: Key('area_${area.name}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(area.about, style: TT.small),
                      ),
                      if (area == _Category.exam) ...[
                        _MockExamCard(
                          onTap: () => _push(const MockExamScreen()),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (area == _Category.voice) ...[
                        _RangeCard(
                          rangeText: rangeText,
                          onTap: () => _push(const RangeTestScreen()),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (area == _Category.ear) ...[
                        _ContinueHero(onChanged: () => setState(() {})),
                        const SizedBox(height: 12),
                        _SkillGrid(
                          skills: [
                            for (final e in ready)
                              if (e.skill != null) e,
                          ],
                          onChanged: () => setState(() {}),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _Grid([
                        for (final e in ready)
                          if (e.category == area && e.skill == null) e,
                      ]),
                    ],
                  if (lab.isNotEmpty) ...[
                    _Section(
                      tr('Laboratuvar', 'Lab'),
                      _countLabel(lab.length),
                      key: const Key('lib_lab'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        tr(
                          'Henüz bitmemiş çalışmalar. Deneyebilirsin; '
                              'sonuçları taslaktır.',
                          'Work that is not finished yet. You can try it; '
                              'results are drafts.',
                        ),
                        style: TT.small,
                      ),
                    ),
                    _Grid(lab),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    tr(
                      'Mikrofon ölçümleri deneyseldir; cihaz ve insan sesi doğrulaması tamamlanmadı. '
                          'Sonuçlar puan ya da sınav notu değildir.',
                      'Microphone measurements are experimental; device and human voice validation is not complete. '
                          'Results are not scores or exam marks.',
                    ),
                    style: TT.small,
                    textAlign: TextAlign.center,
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
          tr('Başka bir kategori seç.', 'Pick another category.'),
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
    padding: const EdgeInsets.only(top: 20, bottom: 10),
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

/// Filter pill; 48 dp tall hit area around a 38 dp pill.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: () {
        tapHaptic();
        onTap();
      },
      customBorder: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Center(
          widthFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? TC.sun : TC.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? TC.onSun : TC.body,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Wide coral card on top: the (experimental) range test and its last
/// result.
class _MockExamCard extends StatelessWidget {
  const _MockExamCard({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => AppCard(
    key: const Key('lib_mock_exam'),
    padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
    onTap: onTap,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trCaps(tr('Deneme sınavı · puansız', 'Mock exam · unscored')),
                style: TT.caps.copyWith(
                  color: TC.primary,
                  fontSize: 9,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr('Konservatuvar denemesi', 'Conservatory mock exam'),
                style: TT.title.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 3),
              Text(
                tr(
                  'Tek ses, çok ses, ezgi, ritim ve eser; jüri sırasıyla',
                  'Single note, chords, melody, rhythm and piece; in jury '
                      'order',
                ),
                style: TT.small,
              ),
            ],
          ),
        ),
        if (mascotEnabled(context)) ...[
          const SizedBox(width: 8),
          const MascotView(MascotState.choir, size: 64, badge: true),
        ],
      ],
    ),
  );
}

class _RangeCard extends StatelessWidget {
  const _RangeCard({required this.rangeText, required this.onTap});
  final String? rangeText;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => AppCard(
    key: const Key('koro_range'),
    color: TC.primarySoft,
    border: TC.primary,
    padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
    onTap: onTap,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trCaps(
                  tr(
                    'Sesli egzersiz · deneysel',
                    'Voice exercise · experimental',
                  ),
                ),
                style: TT.caps.copyWith(
                  color: TC.primary,
                  fontSize: 9,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr('Ses aralığını ölç', 'Measure your range'),
                style: TT.title.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 3),
              Text(
                rangeText == null
                    ? tr(
                        'Piyanoyu dinle, tekrar et · mikrofon gerekli',
                        'Hear the piano, repeat it · microphone needed',
                      )
                    : tr(
                        'Son ölçüm: $rangeText · taslak',
                        'Last measured: $rangeText · draft',
                      ),
                style: TT.small,
              ),
            ],
          ),
        ),
        if (mascotEnabled(context)) ...[
          const SizedBox(width: 8),
          const MascotView(MascotState.lessonStart, size: 64, badge: true),
        ],
      ],
    ),
  );
}

/// Figma 35-37: one full-width pastel row per exercise, its icon in a white
/// tile on the right.
class _Grid extends StatelessWidget {
  const _Grid(this.items);
  final List<_Exercise> items;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _ExerciseCard(items[i], tone: i),
        ),
    ],
  );
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard(this.e, {required this.tone});
  final _Exercise e;
  final int tone;
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: e.muted ? 0.7 : 1,
    child: AppCard(
      key: e.key,
      color: TC.deckFills[tone % TC.deckFills.length],
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: e.onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.title, style: TT.title.copyWith(height: 1.3)),
                const SizedBox(height: 2),
                Text(e.subtitle, style: TT.small),
                if (e.tag != null && e.progress == null) ...[
                  const SizedBox(height: 8),
                  Tag(e.tag!, color: e.muted ? TC.muted : TC.koro),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(e.icon, color: TC.onSun, size: 24),
          ),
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
    body: SafeArea(
      bottom: !asTab,
      child: Column(
        children: [
          if (asTab)
            tabHeader(
              tr('Programın', 'Your programme'),
              tr('Egzersizler', 'Exercises'),
              '',
              trailing: const ProfileButton(),
            )
          else
            TopBar(title: tr('Egzersizler', 'Exercises')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [PackageHero(cursor: cursor)],
            ),
          ),
        ],
      ),
    ),
  );
}

/// STRAT-04 design 2: the lesson to go on with, as one hero card on top of
/// the ear area. The skill is the one the Today route would pick.
class _ContinueHero extends StatelessWidget {
  const _ContinueHero({required this.onChanged});
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final kind = focusTrainer(store);
    final next = store.nextNode(kind);
    final done = store.completedCount(kind);
    final total = trainerPaths[kind]!.lessonCount;
    final stage = next == null ? null : ProPlan.lessonStage(next) + 1;
    Future<void> open() async {
      if (next == null) {
        await openSkill(context, kind);
      } else {
        await Navigator.of(
          context,
        ).push<bool>(MaterialPageRoute(builder: (_) => LessonFlow(node: next)));
      }
      onChanged();
    }

    return HeroCard(
      key: const Key('lib_continue'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('KALDIĞIN YER', 'PICK UP WHERE YOU LEFT'),
                      style: TT.heroCaps,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      next == null
                          ? kind.shortTitle
                          : '${kind.shortTitle} · ${next.title}',
                      style: TT.title.copyWith(
                        color: TC.onHero,
                        fontSize: 19,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stage == null
                          ? tr(
                              '$done / $total ders · tamamlandı',
                              '$done / $total lessons · finished',
                            )
                          : tr(
                              '$done / $total ders · '
                                  '${lessonShare(store, kind)} · '
                                  'Basamak $stage',
                              '$done / $total lessons · '
                                  '${lessonShare(store, kind)} · '
                                  'Stage $stage',
                            ),
                      style: TextStyle(
                        color: TC.heroMuted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (mascotEnabled(context)) ...[
                const SizedBox(width: 8),
                const MascotView(MascotState.reading, size: 64, badge: true),
              ],
            ],
          ),
          const SizedBox(height: 12),
          ProgressBar(
            value: total == 0 ? 0 : done / total,
            color: TC.sun,
            track: TC.heroTrack,
            height: 6,
          ),
          const SizedBox(height: 14),
          BigButton(
            key: const Key('lib_continue_go'),
            label: next == null
                ? tr('Beceriyi aç', 'Open the skill')
                : tr('Derse devam et', 'Continue the lesson'),
            onPressed: open,
          ),
        ],
      ),
    );
  }
}

/// STRAT-04 design 2: lesson paths as a two-column grid of coloured tiles,
/// each with its own icon chip, count and progress; due review cards join
/// the grid as a gold-edged tile.
class _SkillGrid extends StatelessWidget {
  const _SkillGrid({required this.skills, required this.onChanged});
  final List<_Exercise> skills;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final due = store.dueReview.length;
    final tiles = <Widget>[
      for (final e in skills) _SkillTile(e),
      if (due > 0)
        _ReviewTile(
          due: due,
          onTap: () async {
            await Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const ReviewSession()),
            );
            onChanged();
          },
        ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final w = (box.maxWidth - gap) / 2;
        // An odd last tile takes the whole row instead of leaving a hole.
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < tiles.length; i++)
              SizedBox(
                width: tiles.length.isOdd && i == tiles.length - 1
                    ? box.maxWidth
                    : w,
                child: tiles[i],
              ),
          ],
        );
      },
    );
  }
}

class _SkillTile extends StatelessWidget {
  const _SkillTile(this.e);
  final _Exercise e;

  @override
  Widget build(BuildContext context) {
    final (fill, accent) = skillTone(e.skill!);
    return AppCard(
      key: e.key,
      color: fill,
      padding: const EdgeInsets.all(14),
      onTap: e.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(e.icon, color: TC.canvas, size: 22),
          ),
          const SizedBox(height: 12),
          Text(e.title, style: TT.title.copyWith(height: 1.25)),
          const SizedBox(height: 2),
          Text(
            e.subtitle,
            style: TT.small.copyWith(color: accent),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          ProgressBar(
            value: e.progress ?? 0,
            color: accent,
            track: TC.canvas,
            height: 4,
          ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.due, required this.onTap});
  final int due;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    key: const Key('lib_review'),
    color: TC.streak,
    border: TC.sun,
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: TC.sun,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Ic.repeat, color: TC.onSun, size: 22),
        ),
        const SizedBox(height: 12),
        Text(tr('Tekrar', 'Review'), style: TT.title.copyWith(height: 1.25)),
        const SizedBox(height: 2),
        Text(
          tr('$due kart hazır', '$due cards ready'),
          style: TT.small.copyWith(color: TC.onStreak),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),
      ],
    ),
  );
}
