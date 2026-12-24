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
                  ...rows,
                ],
              ),
            ),
            // Figma 11: free practice is a lavender button pinned below.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: SoftButton(
                key: const Key('skill_free'),
                label: tr('Kendin ayarla', 'Set it up yourself'),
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
              // DESIGN-40: the stage alone; the button says it is next.
              : stageLine!,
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
        // DESIGN-39: locked by order shows the title alone; the lock says it.
        : null;
    final stars = complete
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var s = 0; s < 3; s++)
                Icon(
                  Ic.starFilled,
                  size: 14,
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
                    Ic.badgeCheck,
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
          )
        : null;
    final titleStyle = TT.title.copyWith(
      color: open || proLocked ? TC.ink : TC.muted,
      fontWeight: node.isGate || current ? FontWeight.w800 : null,
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(node.title, style: titleStyle),
        if (status != null) ...[
          const SizedBox(height: 2),
          Text(
            status,
            style: TT.small.copyWith(
              color: current ? TC.primary : null,
              fontWeight: current ? FontWeight.w700 : null,
            ),
          ),
        ] else if (stars != null) ...[
          const SizedBox(height: 3),
          stars,
        ],
      ],
    );
    // DESIGN-40: one rail down the page joins the lessons of a stage; only
    // the next lesson is a card, so the learner's place stands out.
    final body = current
        ? AppCard(
            color: TC.primarySoft,
            border: TC.primary,
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            onTap: onTap,
            child: Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: 8),
                Icon(Ic.chevronRight, color: TC.primary, size: 22),
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 14),
            child: Row(
              children: [
                Expanded(child: text),
                if (proLocked) Icon(icon, color: fg, size: 18),
              ],
            ),
          );
    final row = Semantics(
      button: open || proLocked,
      enabled: open || proLocked,
      label: '${node.title}, $state',
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: open || proLocked ? onTap : null,
      child: InkWell(
        onTap: open || proLocked ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 40,
                child: _Rail(
                  above: prevX != null,
                  below: nextX != null,
                  walkedAbove: walked || current,
                  walkedBelow: walked,
                  color: color,
                  marker: _Marker(
                    complete: complete,
                    current: current,
                    gate: node.isGate,
                    finalExam: node.kind == NodeKind.finalExam,
                    proLocked: proLocked,
                    open: open,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: current ? 6 : 0),
                  child: body,
                ),
              ),
            ],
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
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The rail runs on past the helper into the current lesson.
              SizedBox(
                width: 40,
                child: Center(
                  child: Container(
                    width: 3,
                    color: prevX != null ? color : Colors.transparent,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (helper) ...[
                const MascotView(MascotState.lessonStart, size: 40),
                const SizedBox(width: 6),
              ],
              // Large text wraps inside the row instead of running off it.
              Flexible(
                child: Center(
                  widthFactor: 1,
                  child: ExcludeSemantics(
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

/// The path's rail beside one lesson: a line in from the lesson above and
/// out to the one below (walked parts in the skill colour) and the
/// lesson's [marker] on it.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.above,
    required this.below,
    required this.walkedAbove,
    required this.walkedBelow,
    required this.color,
    required this.marker,
  });
  final bool above, below, walkedAbove, walkedBelow;
  final Color color;
  final Widget marker;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Column(
        children: [
          Expanded(
            child: Container(
              width: 3,
              color: above
                  ? (walkedAbove ? color : TC.line)
                  : Colors.transparent,
            ),
          ),
          Expanded(
            child: Container(
              width: 3,
              color: below
                  ? (walkedBelow ? color : TC.line)
                  : Colors.transparent,
            ),
          ),
        ],
      ),
      marker,
    ],
  );
}

/// A lesson's stop on the rail: a tick when done, a filled play disc with
/// a halo for the next lesson, a flag or trophy for a gate, a crown for a
/// Premium lesson and a small lock for one still closed by order.
class _Marker extends StatelessWidget {
  const _Marker({
    required this.complete,
    required this.current,
    required this.gate,
    required this.finalExam,
    required this.proLocked,
    required this.open,
  });
  final bool complete, current, gate, finalExam, proLocked, open;

  @override
  Widget build(BuildContext context) {
    final (IconData? icon, Color fill, Color ink, Color? edge) = complete
        ? (Ic.check, TC.green, TC.canvas, null)
        : current
        ? (Ic.play, TC.primary, TC.canvas, null)
        : proLocked
        ? (Ic.crown, TC.card, TC.amber, TC.line)
        : gate
        ? (finalExam ? Ic.trophy : Ic.flag, TC.primarySoft, TC.primary, null)
        : open
        ? (null, TC.card, TC.green, TC.green)
        : (Ic.lock, TC.card, TC.faint, TC.line);
    final size = current ? 32.0 : 26.0;
    return Container(
      width: size + (current ? 10 : 0),
      height: size + (current ? 10 : 0),
      alignment: Alignment.center,
      decoration: current
          ? BoxDecoration(
              shape: BoxShape.circle,
              color: TC.primary.withValues(alpha: 0.16),
            )
          : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: edge == null ? null : Border.all(color: edge, width: 2),
        ),
        child: icon == null
            ? Center(
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: ink),
                ),
              )
            : Icon(icon, size: current ? 16 : 13, color: ink),
      ),
    );
  }
}
