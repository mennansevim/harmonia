import 'package:flutter/material.dart';

import '../domain/pro_plan.dart';
import '../settings/premium_sheet.dart';
import '../../app/theme/resonia_theme.dart';
import '../../features/rhythm_imitation/rhythm_imitation_screen.dart';
import '../../features/single_tone_session/single_tone_session_screen.dart';
import '../app/scope.dart';
import '../domain/curriculum.dart';
import '../domain/music.dart';
import '../domain/trainers.dart';
import '../exam/mock_exam_screen.dart';
import '../home/home_shell.dart' show focusTrainer, lessonShare;
import '../learn/lesson_flow.dart';
import '../learn/review_cards.dart';
import '../learn/skill_screen.dart';
import '../prepare/breath_screen.dart';
import '../prepare/warm_up_screen.dart';
import '../settings/settings_tab.dart';
import '../stats/stats_tab.dart';
import '../ui/kit.dart';
import '../../domain/content/rhythm_patterns.dart';
import 'clap_rhythm.dart';
import 'dictation.dart';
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
  const KoroHub({super.key, this.asTab = false});

  /// Shown as the home "Egzersizler" tab: no back button, no own scaffold
  /// colour.
  final bool asTab;

  @override
  State<KoroHub> createState() => _KoroHubState();
}

/// The main areas of the library (user decision 2026-11-15). The choir has
/// its own app mode and is not listed here.
/// Ear first (STRAT-04 design 2): the lesson paths and the "pick up" card
/// open the tab; chips and blocks follow this order.
enum _Category { all, ear, rhythm, voice, exam }

extension on _Category {
  String get label => switch (this) {
    _Category.all => tr('Tümü', 'All'),
    _Category.ear => tr('Kulak', 'Ear'),
    _Category.rhythm => tr('Ritim', 'Rhythm'),
    _Category.voice => tr('Ses', 'Voice'),
    _Category.exam => tr('Sınav', 'Exam'),
  };

  /// What the area holds, under its heading.
  String get about => switch (this) {
    _Category.all => '',
    _Category.ear => tr(
      'Kulak ve solfej: nota, aralık, akor ve ezgi',
      'Ear and solfège: notes, intervals, chords and melody',
    ),
    _Category.rhythm => tr(
      'Dinle, dokun ya da alkışla; ritmi tekrar et ve yaz',
      'Listen, tap or clap; echo a rhythm and write it down',
    ),
    _Category.voice => tr(
      'Ses akademisi: nefes, ses aralığı ve doğru perde',
      'Voice academy: breath, vocal range and singing in tune',
    ),
    _Category.exam => tr(
      'Sınav hazırlık: konservatuvar sınavına hazırlık',
      'Exam prep: getting ready for the conservatory exam',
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
        key: const Key('koro_single_tone'),
        category: _Category.voice,
        icon: Ic.speech,
        title: tr('Dinle ve söyle', 'Listen and sing'),
        subtitle: tr(
          'Tek notayı duy, aynı perdeyi söyle',
          'Hear a single note, sing the same pitch',
        ),
        tag: experimental,
        onTap: () => _push(const SingleToneSessionScreen(), legacy: true),
      ),
      _Exercise(
        key: const Key('koro_melody_echo'),
        category: _Category.ear,
        icon: Ic.music2,
        title: tr('Ezgi tekrarı', 'Melody echo'),
        subtitle: tr(
          'Dinle, söyle, karşılaştır; kolaydan zora',
          'Listen, sing, compare; easy to hard',
        ),
        tag: experimental,
        onTap: () => _push(const MelodyEchoScreen(), deviceOnly: true),
      ),
      _Exercise(
        key: const Key('koro_rhythm_echo'),
        category: _Category.rhythm,
        icon: Ic.pointer,
        title: tr('Ritim tekrarı', 'Rhythm echo'),
        subtitle: tr(
          'Duyduğun ritmi dokunarak tekrar et',
          'Tap back the rhythm you hear',
        ),
        tag: draft,
        onTap: () => _push(
          RhythmImitationScreen(
            history: scope.history,
            passPercent: store.passPercent,
            initialPatternId:
                rhythmLadderPatterns[store.rhythmEchoLevel.clamp(
                      0,
                      store.playableRhythmLevel,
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
        category: _Category.rhythm,
        icon: Ic.hand,
        title: tr('Alkışla ritim', 'Clap the rhythm'),
        subtitle: tr(
          'Dinle, sıra sende alkışla; aksak 5/8–10/8 dahil',
          'Listen, then clap it back; odd metres 5/8–10/8 included',
        ),
        tag: draft,
        onTap: () => _push(const ClapRhythmScreen()),
      ),
      _Exercise(
        key: const Key('koro_melodic_dictation'),
        category: _Category.ear,
        icon: Ic.music2,
        title: tr('Ezgi diktesi', 'Melodic dictation'),
        subtitle: tr(
          'Kısa ezgiyi dinle, notalarını klavyeden seç',
          'Hear a short melody, tap its notes',
        ),
        tag: draft,
        onTap: () => _push(const MelodicDictationScreen()),
      ),
      _Exercise(
        key: const Key('koro_rhythm_dictation'),
        category: _Category.rhythm,
        icon: Ic.penLine,
        title: tr('Ritim diktesi', 'Rhythmic dictation'),
        subtitle: tr(
          'Ritmi dinle, üç çizimden doğrusunu seç',
          'Hear a rhythm, pick it from three drawings',
        ),
        tag: draft,
        onTap: () => _push(const RhythmDictationScreen()),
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
    // The range test and the mock exam are cards, not grid items.
    bool cardOf(_Category c) =>
        (c == _Category.voice || c == _Category.exam || c == _Category.all);
    final anyUnfinished = shown.any((e) => e.tag != null && e.skill == null);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        bottom: !widget.asTab,
        child: Column(
          children: [
            if (widget.asTab)
              tabHeader(
                tr('Çalışma alanın', 'Your practice space'),
                tr('Egzersizler', 'Exercises'),
                store.part == null
                    ? tr(
                        'Bir alan seç, kendi hızında çalış.',
                        'Choose an area and practise at your pace.',
                      )
                    : tr(
                        '${store.part!.title} aralığında çalışma',
                        'Practice in the ${store.part!.title.toLowerCase()} range',
                      ),
                trailing: const ProfileButton(),
              )
            else
              TopBar(title: tr('Egzersizler', 'Exercises')),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Wrap(
                key: const Key('lib_categories'),
                spacing: 8,
                runSpacing: 4,
                children: [
                  // The exam area has one ready card, so it gets no chip of its
                  // own: it lives in "Tümü".
                  for (final c in _Category.values)
                    if (c != _Category.exam)
                      _CategoryChip(
                        key: Key('cat_${c.name}'),
                        label: c.label,
                        selected: c == _category,
                        onTap: () => setState(() => _category = c),
                      ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  if (shown.isEmpty && !cardOf(_category)) ...[
                    _Section(_sectionTitle, _countLabel(0)),
                    const _Empty(),
                  ],
                  // One block per main area: its heading, its card (range
                  // test, mock exam) and every exercise in one tile grid,
                  // finished or not. Unfinished work keeps its status tag on
                  // the tile (DENEYSEL, TASLAK) instead of a hidden lab.
                  for (final area in _Category.values.skip(1))
                    if ((_category == _Category.all || _category == area) &&
                        (cardOf(area) ||
                            shown.any((e) => e.category == area))) ...[
                      _Section(
                        area.label,
                        _category == _Category.all
                            ? ''
                            : _countLabel(
                                shown.where((e) => e.category == area).length,
                              ),
                        key: Key('area_${area.name}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(area.about, style: TT.small),
                      ),
                      if (area == _Category.exam) ...[
                        _MockExamCard(
                          onTap: () =>
                              store.isFeatureLocked(ProFeature.mockExam)
                              ? showPremiumSheet(
                                  context,
                                  lead: ProFeature.mockExam,
                                  source: 'mock_exam',
                                )
                              : _push(const MockExamScreen()),
                        ),
                        const SizedBox(height: 10),
                        // Waits for the recorded piano chords (AGENTS.md):
                        // named, never opened.
                        const _SoonRow(),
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
                      ],
                      _TileGrid(
                        tiles: [
                          for (final e in shown)
                            if (e.category == area)
                              e.skill != null
                                  ? _SkillTile(e)
                                  : _PracticeTile(e, tone: shown.indexOf(e)),
                          if (area == _Category.ear &&
                              store.dueReview.isNotEmpty)
                            _ReviewTile(
                              due: store.dueReview.length,
                              onTap: () async {
                                await Navigator.of(context).push<void>(
                                  MaterialPageRoute(
                                    builder: (_) => const ReviewSession(),
                                  ),
                                );
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                    ],
                  if (anyUnfinished)
                    Padding(
                      key: const Key('lib_draft_note'),
                      padding: const EdgeInsets.only(top: 18),
                      child: Text(
                        tr(
                          'DENEYSEL ve TASLAK etiketli çalışmalar henüz '
                              'bitmedi: mikrofon ölçümleri deneyseldir, '
                              'sonuçları puan ya da sınav notu değildir.',
                          'Work tagged EXPERIMENTAL or DRAFT is not finished '
                              'yet: microphone measurements are experimental, '
                              'their results are not scores or exam marks.',
                        ),
                        style: TT.small,
                      ),
                    ),
                  const SizedBox(height: 16),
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
              color: selected ? TC.primarySoft : TC.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? TC.primary : TC.body,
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
                  fontSize: 11,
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
                  fontSize: 11,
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

/// Lessons and practice side by side in one two-column grid of tiles; each
/// row is as tall as its taller tile. Large text or a narrow screen falls
/// back to one column so nothing is squeezed.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final columns = box.maxWidth < 330 || scale > 1.4 ? 1 : 2;
        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final t in tiles)
                Padding(
                  padding: const EdgeInsets.only(bottom: gap),
                  child: t,
                ),
            ],
          );
        }
        return Column(
          children: [
            for (var i = 0; i < tiles.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: gap),
                child: i + 1 < tiles.length
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: tiles[i]),
                            const SizedBox(width: gap),
                            Expanded(child: tiles[i + 1]),
                          ],
                        ),
                      )
                    // An odd last tile takes the whole row.
                    : SizedBox(width: double.infinity, child: tiles[i]),
              ),
          ],
        );
      },
    );
  }
}

/// A practice exercise in the lesson tiles' shape: icon chip, title, one
/// line on what it is and its honest status tag at the foot.
class _PracticeTile extends StatelessWidget {
  const _PracticeTile(this.e, {required this.tone});
  final _Exercise e;

  /// Position among the practice tiles: cycles the three tints.
  final int tone;

  @override
  Widget build(BuildContext context) {
    final (fill, accent) = toneAt(tone);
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
            style: TT.small,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (e.tag != null) ...[
            const SizedBox(height: 10),
            Tag(e.tag!, color: TC.koro),
          ],
        ],
      ),
    );
  }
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
