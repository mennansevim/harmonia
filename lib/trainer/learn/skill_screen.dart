import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../domain/curriculum.dart';
import '../domain/trainers.dart';
import '../practice/practice_setup.dart';
import '../state/trainer_store.dart';
import '../stats/stats_tab.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';
import '../ui/motion.dart';
import 'lesson_flow.dart';
import '../../domain/lang.dart';

/// Opens a skill's page (lessons + free practice in one place).
Future<void> openSkill(BuildContext context, TrainerKind kind) => Navigator.of(
  context,
).push<void>(MaterialPageRoute(builder: (_) => SkillScreen(trainer: kind)));

/// One skill: summary, the next lesson, free practice and the lesson list
/// grouped into stages ("Basamak") split by checkpoints ("Ara durak").
class SkillScreen extends StatefulWidget {
  const SkillScreen({super.key, required this.trainer});
  final TrainerKind trainer;
  @override
  State<SkillScreen> createState() => _SkillScreenState();
}

class _SkillScreenState extends State<SkillScreen> {
  TrainerKind get kind => widget.trainer;

  /// DESIGN-27: "BASAMAK 2 · 3 / 8 DERS", the stage of [next] and how many
  /// of its stops are done (its checkpoint included).
  String _stageLine(TrainerStore store, LessonNode next) {
    final path = trainerPaths[kind]!;
    final stage = path.stageOf(next.id);
    final nodes = path.stageNodes(stage);
    final done = nodes.where((n) => store.progressOf(n.id) != null).length;
    return tr(
      'BASAMAK $stage · $done / ${nodes.length} DERS',
      'STAGE $stage · $done / ${nodes.length} LESSONS',
    );
  }

  Future<void> _open(LessonNode node) async {
    await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => LessonFlow(node: node)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final path = trainerPaths[kind]!;
    final color = trainerColor(kind);
    final done = store.completedCount(kind);
    final next = store.nextNode(kind);
    final rows = <Widget>[];
    var stage = 1;
    final nodes = path.nodes;
    // STRAT-04 D4: each stage says what it brings, and a Premium stage says
    // so once in its header instead of only through row locks.
    Widget header(int from) {
      final stageNodes = <LessonNode>[];
      for (var j = from; j < nodes.length; j++) {
        stageNodes.add(nodes[j]);
        if (nodes[j].kind == NodeKind.checkpoint) break;
      }
      return _StageHeader(
        tr('BASAMAK $stage', 'STAGE $stage'),
        adds: [
          for (final n in stageNodes)
            for (final id in n.newItems) itemLabel(kind, id, long: true),
        ],
        premium: stageNodes.any(store.isProLocked),
      );
    }

    rows.add(header(0));
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      rows.add(
        // Nodes rise in along the path once, when first shown.
        Entrance(
          key: ValueKey('enter_${node.id}'),
          index: i,
          child: _PathNode(
            key: ValueKey(node.id),
            node: node,
            color: color,
            x: pathX(i),
            prevX: i == 0 || nodes[i - 1].kind == NodeKind.checkpoint
                ? null
                : pathX(i - 1),
            nextX: i == nodes.length - 1 || node.kind == NodeKind.checkpoint
                ? null
                : pathX(i + 1),
            walked: store.progressOf(node.id) != null,
            current: node.id == next?.id,
            starting: done == 0,
            progress: store.progressOf(node.id),
            unlocked: store.isUnlocked(node),
            proLocked: store.isProLocked(node),
            consolidated:
                node.isGate &&
                (store.gateEvidence(node.id)?.consolidated ?? false),
            onTap: () => _open(node),
          ),
        ),
      );
      if (node.kind == NodeKind.checkpoint && i + 1 < nodes.length) {
        stage++;
        rows.add(header(i + 1));
      }
    }
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CrumbBar(
              crumb: trCaps(
                tr(
                  'Beceriler / ${kind.shortTitle}',
                  'Skills / ${kind.shortTitle}',
                ),
              ),
              trailing: IconButton(
                key: const Key('skill_stats'),
                tooltip: tr('İstatistik', 'Statistics'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TrainerStatsScreen(trainer: kind),
                  ),
                ),
                icon: Icon(Ic.chartNoAxesCombined, color: TC.body, size: 20),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 40),
                children: [
                  PageTitle(kind.title),
                  const SizedBox(height: 26),
                  _Summary(
                    kind: kind,
                    stageLine: next == null ? null : _stageLine(store, next),
                    mastery: store.mastery(kind),
                    done: done,
                    total: path.lessonCount,
                    next: next,
                    onNext: next == null ? null : () => _open(next),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr(
                      'Ara duraklar her zaman açık: %80 ile geçersen öncesindeki dersler tamamlanır.',
                      'Checkpoints are always open: pass with 80% and the lessons before it are completed.',
                    ),
                    style: TT.small,
                  ),
                  ...rows,
                ],
              ),
            ),
            // Figma 11: free practice is a lavender button pinned below.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: SoftButton(
                key: const Key('skill_free'),
                label: tr('Serbest çalışma', 'Free practice'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PracticeSetupScreen(trainer: kind),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.kind,
    required this.stageLine,
    required this.mastery,
    required this.done,
    required this.total,
    required this.next,
    required this.onNext,
  });
  final TrainerKind kind;

  /// Where the next lesson sits; null once every lesson is done.
  final String? stageLine;
  final double mastery;
  final int done;
  final int total;
  final LessonNode? next;
  final VoidCallback? onNext;
  @override
  Widget build(BuildContext context) => HeroCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          next == null
              ? tr('TÜM DERSLER TAMAM', 'ALL LESSONS DONE')
              : stageLine == null
              ? tr('SIRADAKİ DERS', 'NEXT LESSON')
              : tr('SIRADAKİ DERS · $stageLine', 'NEXT LESSON · $stageLine'),
          key: const Key('skill_stage_line'),
          style: TT.heroCaps,
        ),
        const SizedBox(height: 14),
        Text(
          next?.title ?? kind.tagline,
          style: TT.display.copyWith(color: TC.onHero, fontSize: 30),
        ),
        const SizedBox(height: 10),
        Text(
          tr(
            '$done / $total ders tamamlandı · ${percent(mastery)} ustalık',
            '$done / $total lessons done · ${percent(mastery)} mastery',
          ),
          style: TextStyle(color: TC.heroMuted, fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 12),
        ProgressBar(
          value: mastery,
          color: TC.sun,
          track: TC.heroTrack,
          height: 6,
        ),
        const SizedBox(height: 16),
        BigButton(
          key: const Key('skill_next'),
          label: next == null
              ? tr('Tüm dersler tamam', 'All lessons done')
              : tr('Derse başla', 'Start the lesson'),
          onPressed: onNext,
        ),
      ],
    ),
  );
}

/// PATH-01: horizontal place of the [i]th node on the winding path, as an
/// [Alignment.x] (-1 left edge … 1 right edge). A gentle S-curve that
/// repeats every eight nodes, like a trail down the page.
double pathX(int i) =>
    const [0.0, 0.42, 0.62, 0.42, 0.0, -0.42, -0.62, -0.42][i % 8];

class _StageHeader extends StatelessWidget {
  const _StageHeader(this.text, {this.adds = const [], this.premium = false});
  final String text;

  /// Items this stage introduces, in order; empty for drill-only stages.
  final List<String> adds;

  /// The stage lies past the free stages and the learner has no Premium.
  final bool premium;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(text, style: TT.caps),
            if (premium) ...[
              const SizedBox(width: 8),
              Tag(
                tr('PREMIUM', 'PREMIUM'),
                key: Key('stage_premium_$text'),
                color: TC.amber,
              ),
            ],
          ],
        ),
        if (adds.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            adds.join(' · '),
            style: TT.small,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    ),
  );
}

/// One lesson as a row (Figma 11-13): title over a status line, a small tile
/// on the right. Done rows carry a tick and their stars, the current one is
/// lavender with a purple border, gates are always open and locked rows say
/// what unlocks them.
class _PathNode extends StatelessWidget {
  const _PathNode({
    super.key,
    required this.node,
    required this.color,
    required this.x,
    required this.prevX,
    required this.nextX,
    required this.walked,
    required this.current,
    required this.starting,
    required this.progress,
    required this.unlocked,
    this.proLocked = false,
    this.consolidated = false,
    required this.onTap,
  });
  final LessonNode node;
  final Color color;
  final double x;
  final double? prevX, nextX;
  final bool walked;
  final bool current;
  final bool starting;
  final NodeProgress? progress;
  final bool unlocked;

  /// Past the free stage without Premium. Stays tappable: the tap opens the
  /// lock page that explains what Premium adds.
  final bool proLocked;

  /// Gate attempts add up to the consolidated indicator (never a lock).
  final bool consolidated;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final complete = progress != null;
    final open = complete || current || node.isGate || unlocked;
    final (IconData icon, Color fg, Color bg) = complete
        ? (Ic.check, TC.green, TC.greenSoft)
        : proLocked
        // A Premium row wears a crown, never the grey order lock (D4).
        ? (Ic.crown, TC.amber, TC.primarySoft)
        : current
        ? (Ic.chevronRight, TC.primary, TC.heroMuted)
        : node.isGate
        ? (
            node.kind == NodeKind.finalExam ? Ic.trophy : Ic.flag,
            TC.primary,
            TC.primarySoft,
          )
        : unlocked
        ? (Ic.chevronRight, TC.green, TC.greenSoft)
        : (Ic.lock, TC.muted, TC.line);
    final state = complete
        ? tr(
            'tamamlandı, ${progress!.stars}/3 yıldız'
                '${consolidated ? ', iki ayrı günde doğrulandı' : ''}'
                '${progress!.review ? ', tekrar önerilir' : ''}',
            'done, ${progress!.stars} of 3 stars'
                '${consolidated ? ', confirmed on two separate days' : ''}'
                '${progress!.review ? ', a review is suggested' : ''}',
          )
        : proLocked
        ? tr('Premium dersi, kilitli', 'Premium lesson, locked')
        : current
        ? tr('sıradaki ders', 'next lesson')
        : open
        ? tr('açık', 'open')
        : tr('kilitli', 'locked');
    final status = complete
        ? null
        : proLocked
        ? tr('Premium ile açılır', 'Opens with Premium')
        : current
        ? tr('Şimdi başla', 'Start now')
        : open
        ? tr('Açık', 'Open')
        // Locked by order: say what the lesson brings, not the rule again.
        : node.subtitle;
    final row = Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: open || proLocked,
        enabled: open || proLocked,
        label: '${node.title}, $state',
        excludeSemantics: true,
        child: Opacity(
          opacity: open || proLocked ? 1 : 0.75,
          child: AppCard(
            color: current ? TC.primarySoft : TC.card,
            border: current ? TC.primary : null,
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            onTap: open || proLocked ? onTap : null,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(node.title, style: TT.title),
                      const SizedBox(height: 2),
                      if (status != null)
                        Text(status, style: TT.small)
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var s = 0; s < 3; s++)
                              Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: s < progress!.stars ? TC.amber : TC.line,
                              ),
                            if (consolidated) ...[
                              const SizedBox(width: 3),
                              Tooltip(
                                message: tr(
                                  'iki ayrı günde doğrulandı',
                                  'confirmed on two separate days',
                                ),
                                child: Icon(
                                  Icons.verified_rounded,
                                  key: Key('gate_consolidated_${node.id}'),
                                  size: 14,
                                  color: TC.green,
                                ),
                              ),
                            ],
                            if (progress!.review) ...[
                              const SizedBox(width: 3),
                              Icon(Ic.rotateCcw, size: 13, color: TC.warn),
                            ],
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: fg, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!current) return row;
    // DESIGN-27: the learner's place on the list, with the helper beside
    // it (the row's own label already says "sıradaki ders" to readers).
    final helper = mascotEnabled(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Row(
            children: [
              if (helper) ...[
                const MascotView(MascotState.lessonStart, size: 40),
                const SizedBox(width: 6),
              ],
              ExcludeSemantics(
                child: Container(
                  key: const Key('path_here'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: TC.primarySoft,
                    border: Border.all(color: TC.primary),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    starting
                        ? tr('HADİ BAŞLAYALIM', 'LET’S GET STARTED')
                        : tr('BURADASIN', 'YOU ARE HERE'),
                    style: TT.caps.copyWith(color: TC.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
        row,
      ],
    );
  }
}
