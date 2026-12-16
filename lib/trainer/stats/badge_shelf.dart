import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../choir/app/choir_scope.dart';
import '../../choir/domain/part_ladder.dart';
import '../../domain/lang.dart';
import '../domain/badges.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';

/// The learner's evidence for the badges, read from this device.
BadgeEvidence badgeEvidenceOf(TrainerStore store, {bool partSolo = false}) =>
    BadgeEvidence(
      bestStreak: store.bestStreak,
      activeDays: store.activeDayCount,
      finishedLessons: store.nodes.values.where((n) => n.stars > 0).length,
      rangeMeasured: store.koroRange != null,
      // Levels passed: a learner who never played has passed none.
      echoLevel: store.melodyEchoLevel,
      clapLevel: store.clapLevel,
      partSolo: partSolo,
      rangePodium: store.rangeBestPlace != null,
      rangeNoteMedal: store.rangeNoteMedal,
    );

String badgeTitle(PracticeBadge b) => switch (b) {
  PracticeBadge.streak3 => tr('3 gün üst üste', '3 days in a row'),
  PracticeBadge.streak7 => tr('7 gün üst üste', '7 days in a row'),
  PracticeBadge.streak14 => tr('14 gün üst üste', '14 days in a row'),
  PracticeBadge.streak30 => tr('30 gün üst üste', '30 days in a row'),
  PracticeBadge.streak100 => tr('100 gün üst üste', '100 days in a row'),
  PracticeBadge.days10 => tr('10 çalışma günü', '10 practice days'),
  PracticeBadge.days50 => tr('50 çalışma günü', '50 practice days'),
  PracticeBadge.days100 => tr('100 çalışma günü', '100 practice days'),
  PracticeBadge.lesson1 => tr('İlk ders', 'First lesson'),
  PracticeBadge.lessons10 => tr('10 ders', '10 lessons'),
  PracticeBadge.rangeMeasured => tr('Aralığını ölçtün', 'Range measured'),
  PracticeBadge.echo3 => tr(
    'Ezgi yankısında 2 seviye geçtin',
    'Passed 2 melody echo levels',
  ),
  PracticeBadge.clap3 => tr(
    'Alkış ritminde 2 seviye geçtin',
    'Passed 2 clap rhythm levels',
  ),
  PracticeBadge.partSolo => tr(
    'Partini tek başına çalıştın',
    'Practised your part alone',
  ),
  PracticeBadge.rangePodium => tr(
    'Koro aralık tablosunda ilk 3',
    'Top 3 on the choir range board',
  ),
  PracticeBadge.rangeNoteMedal => tr(
    'Korunun en tiz ya da en pes sesi',
    'Choir\'s highest or lowest note',
  ),
};

IconData badgeIcon(PracticeBadge b) => switch (b) {
  PracticeBadge.streak3 ||
  PracticeBadge.streak7 ||
  PracticeBadge.streak14 ||
  PracticeBadge.streak30 ||
  PracticeBadge.streak100 => Ic.flame,
  PracticeBadge.days10 ||
  PracticeBadge.days50 ||
  PracticeBadge.days100 => Ic.calendarDays,
  PracticeBadge.lesson1 || PracticeBadge.lessons10 => Ic.bookOpen,
  PracticeBadge.rangeMeasured => Ic.moveVertical,
  PracticeBadge.echo3 => Ic.music2,
  PracticeBadge.clap3 => Ic.handMetal,
  PracticeBadge.partSolo => Ic.users,
  PracticeBadge.rangePodium => Ic.trophy,
  PracticeBadge.rangeNoteMedal => Ic.medal,
};

/// The text that goes with a shared badge: what was done, no personal data.
String badgeShareText(PracticeBadge b) => tr(
  'Vocalart\'ta yeni rozet: ${badgeTitle(b)}.',
  'New badge on Vocalart: ${badgeTitle(b)}.',
);

/// Sends a share card out of the app: the text and, when the picture could
/// be drawn, a PNG of the card. Tests replace it.
typedef CardSharer = Future<void> Function(String text, Uint8List? png);

@visibleForTesting
CardSharer? debugCardSharer;

Future<void> _shareCard(String text, Uint8List? png) async {
  if (debugCardSharer != null) return debugCardSharer!(text, png);
  if (png == null) {
    await SharePlus.instance.share(ShareParams(text: text));
    return;
  }
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/vocalart-badge.png');
  await file.writeAsBytes(png, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      text: text,
      files: [XFile(file.path, mimeType: 'image/png')],
    ),
  );
}

/// The badges, read once for both the summary and the collection.
List<BadgeState> _badgesOf(BuildContext context, TrainerStore store) {
  final choir = ChoirScope.maybeOf(context)?.store;
  final solo =
      choir != null &&
      choir.ladder.values.any((v) => v >= PartStep.values.length - 1);
  return practiceBadges(badgeEvidenceOf(store, partSolo: solo));
}

void _openShare(BuildContext context, BadgeState b) =>
    showTrainerSheet<void>(context, (_) => _BadgeShareSheet(badge: b.badge));

/// Progress › Badges in short (UX notes 2026-11-18): one earned badge and
/// the nearest next goal; the whole set is on [BadgeCollectionScreen].
class BadgeShelf extends StatelessWidget {
  const BadgeShelf({super.key, required this.store});
  final TrainerStore store;

  @override
  Widget build(BuildContext context) {
    final badges = _badgesOf(context, store);
    final earned = badges.where((b) => b.earned).toList();
    // No earning dates are kept, so "earned" is the last one in the list's
    // order, never called the latest.
    final shown = earned.isEmpty ? null : earned.last;
    BadgeState? next;
    for (final b in badges.where((b) => !b.earned)) {
      if (next == null ||
          b.progress / b.badge.goal > next.progress / next.badge.goal) {
        next = b;
      }
    }
    return Column(
      key: const Key('badge_shelf'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SectionHead(
                eyebrow: tr('Koleksiyon', 'Collection'),
                title: tr('Rozetler', 'Badges'),
              ),
            ),
            TextButton(
              key: const Key('badges_all'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BadgeCollectionScreen(store: store),
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: TC.sunInk,
                minimumSize: const Size(48, 44),
              ),
              child: Text(
                tr(
                  'Tümü · ${earned.length}/${badges.length}',
                  'All · ${earned.length}/${badges.length}',
                ),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        RowGroup(
          children: [
            if (shown != null)
              _BadgeRow(
                state: shown,
                caption: tr('Kazanıldı', 'Earned'),
                onTap: () => _openShare(context, shown),
              ),
            if (next != null)
              _BadgeRow(
                state: next,
                caption: tr('Sıradaki hedef', 'Next goal'),
              ),
          ],
        ),
      ],
    );
  }
}

/// A badge as a list row: its round mark, title, and progress.
class _BadgeRow extends StatelessWidget {
  const _BadgeRow({required this.state, required this.caption, this.onTap});
  final BadgeState state;
  final String caption;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final b = state.badge;
    final on = state.earned;
    return Semantics(
      button: onTap != null,
      label: on
          ? '$caption: ${badgeTitle(b)}'
          : '$caption: ${badgeTitle(b)}, ${state.progress}/${b.goal}',
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: KeyedSubtree(
        key: Key('badge_${b.name}'),
        child: GroupRow(
          title: badgeTitle(b),
          onTap: onTap,
          leading: SizedBox.square(
            dimension: 44,
            child: _BadgeMark(badge: b, earned: on),
          ),
          trailing: on
              ? Icon(Ic.share2, size: 18, color: TC.muted)
              : Text(
                  '${state.progress} / ${b.goal}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: TC.ink,
                  ),
                ),
          subtitle: caption,
        ),
      ),
    );
  }
}

/// The badge itself: gold glyph on a blue disc when earned, faint when not.
class _BadgeMark extends StatelessWidget {
  const _BadgeMark({required this.badge, required this.earned});
  final PracticeBadge badge;
  final bool earned;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: earned ? null : TC.canvas,
      gradient: earned
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [TC.heroTo, TC.heroFrom],
            )
          : null,
      border: Border.all(color: earned ? TC.sun : TC.line, width: 1.5),
    ),
    child: LayoutBuilder(
      builder: (context, box) => Icon(
        badgeIcon(badge),
        size: box.maxWidth * 0.46,
        color: earned ? TC.sunInk : TC.faint,
      ),
    ),
  );
}

/// Every badge, compact: earned in colour, locked faint, progress under
/// each.
class BadgeCollectionScreen extends StatelessWidget {
  const BadgeCollectionScreen({super.key, required this.store});
  final TrainerStore store;
  @override
  Widget build(BuildContext context) {
    final badges = _badgesOf(context, store);
    final earned = badges.where((b) => b.earned).length;
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CrumbBar(crumb: trCaps(tr('Gelişim', 'Progress'))),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  PageTitle(
                    tr('Rozetler', 'Badges'),
                    subtitle: tr(
                      '$earned/${badges.length} kazanıldı · çalışmayı sayar, '
                          'beceri ölçmez',
                      '$earned of ${badges.length} earned · they count '
                          'practice, not skill',
                    ),
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, box) {
                      final w = (box.maxWidth - 3 * 8) / 4;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 16,
                        children: [
                          for (final b in badges)
                            SizedBox(
                              width: w,
                              child: _BadgeChip(
                                state: b,
                                onTap: b.earned
                                    ? () => _openShare(context, b)
                                    : null,
                              ),
                            ),
                        ],
                      );
                    },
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

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.state, this.onTap});
  final BadgeState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final on = state.earned;
    final b = state.badge;
    return Semantics(
      button: onTap != null,
      label: on
          ? badgeTitle(b)
          : '${badgeTitle(b)}, ${state.progress}/${b.goal}',
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: InkWell(
        key: Key('badge_${b.name}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            children: [
              SizedBox.square(
                dimension: 56,
                child: _BadgeMark(badge: b, earned: on),
              ),
              const SizedBox(height: 6),
              Text(
                badgeTitle(b),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TT.small.copyWith(
                  fontSize: 11,
                  color: on ? TC.ink : TC.muted,
                  height: 1.25,
                ),
              ),
              Text(
                on
                    ? tr('Kazanıldı', 'Earned')
                    : '${state.progress} / ${b.goal}',
                style: TT.small.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: on ? TC.sunInk : TC.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A preview of the share card and one share action.
class _BadgeShareSheet extends StatefulWidget {
  const _BadgeShareSheet({required this.badge});
  final PracticeBadge badge;
  @override
  State<_BadgeShareSheet> createState() => _BadgeShareSheetState();
}

class _BadgeShareSheetState extends State<_BadgeShareSheet> {
  final _card = GlobalKey();
  var _busy = false;

  Future<Uint8List?> _png() async {
    try {
      final boundary =
          _card.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes?.buffer.asUint8List();
    } catch (_) {
      // The text alone still goes out.
      return null;
    }
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      await _shareCard(badgeShareText(widget.badge), await _png());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RepaintBoundary(
        key: _card,
        child: HeroCard(
          key: const Key('badge_card'),
          child: Column(
            children: [
              Icon(badgeIcon(widget.badge), color: TC.onHero, size: 40),
              const SizedBox(height: 10),
              Text(
                badgeTitle(widget.badge),
                textAlign: TextAlign.center,
                style: TT.h2.copyWith(color: TC.onHero),
              ),
              const SizedBox(height: 6),
              Text(
                'Vocalart',
                style: TextStyle(
                  color: TC.heroMuted,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      BigButton(
        key: const Key('badge_share'),
        label: tr('Paylaş', 'Share'),
        icon: Ic.share2,
        busy: _busy,
        onPressed: _busy ? null : _share,
      ),
    ],
  );
}
