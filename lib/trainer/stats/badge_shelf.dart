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
      bestStreak: bestStreakOf([
        for (final e in store.days.entries)
          if (e.value.questions > 0) ?DateTime.tryParse(e.key),
      ]),
      activeDays: store.activeDayCount,
      finishedLessons: store.nodes.values.where((n) => n.stars > 0).length,
      rangeMeasured: store.koroRange != null,
      // Levels passed: a learner who never played has passed none.
      echoLevel: store.melodyEchoLevel,
      clapLevel: store.clapLevel,
      partSolo: partSolo,
    );

String badgeTitle(PracticeBadge b) => switch (b) {
  PracticeBadge.streak3 => tr('3 gün üst üste', '3 days in a row'),
  PracticeBadge.streak7 => tr('7 gün üst üste', '7 days in a row'),
  PracticeBadge.streak30 => tr('30 gün üst üste', '30 days in a row'),
  PracticeBadge.days10 => tr('10 çalışma günü', '10 practice days'),
  PracticeBadge.days50 => tr('50 çalışma günü', '50 practice days'),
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
};

IconData badgeIcon(PracticeBadge b) => switch (b) {
  PracticeBadge.streak3 ||
  PracticeBadge.streak7 ||
  PracticeBadge.streak30 => Ic.flame,
  PracticeBadge.days10 || PracticeBadge.days50 => Ic.calendarDays,
  PracticeBadge.lesson1 || PracticeBadge.lessons10 => Ic.bookOpen,
  PracticeBadge.rangeMeasured => Ic.moveVertical,
  PracticeBadge.echo3 => Ic.music2,
  PracticeBadge.clap3 => Ic.handMetal,
  PracticeBadge.partSolo => Ic.users,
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

/// Progress › Badges: earned ones first, the rest with how far along.
class BadgeShelf extends StatelessWidget {
  const BadgeShelf({super.key, required this.store});
  final TrainerStore store;

  @override
  Widget build(BuildContext context) {
    final choir = ChoirScope.maybeOf(context)?.store;
    final solo =
        choir != null &&
        choir.ladder.values.any((v) => v >= PartStep.values.length - 1);
    final badges = practiceBadges(badgeEvidenceOf(store, partSolo: solo));
    final earned = badges.where((b) => b.earned).length;
    return Column(
      key: const Key('badge_shelf'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(tr('Rozetler', 'Badges'), style: TT.section)),
            Text(
              tr('$earned/${badges.length}', '$earned of ${badges.length}'),
              style: TT.small,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          tr(
            'Yaptığın çalışmayı sayar; beceri ya da ses kalitesi ölçmez.',
            'They count what you practised, not skill or voice quality.',
          ),
          style: TT.small.copyWith(color: TC.muted),
        ),
        const SizedBox(height: 12),
        for (final b in badges)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _BadgeChip(
              state: b,
              onTap: b.earned
                  ? () => showTrainerSheet<void>(
                      context,
                      (_) => _BadgeShareSheet(badge: b.badge),
                    )
                  : null,
            ),
          ),
      ],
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
      child: InkWell(
        key: Key('badge_${b.name}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          decoration: BoxDecoration(
            color: on ? TC.primarySoft : TC.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: on ? TC.primary : TC.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(badgeTitle(b), style: TT.title),
                    const SizedBox(height: 2),
                    Text(
                      on
                          ? tr('Kazanıldı', 'Earned')
                          : '${state.progress} / ${b.goal}',
                      style: TT.small,
                    ),
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: on ? TC.primarySoft : TC.canvas,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  on ? Ic.check : badgeIcon(b),
                  size: 18,
                  color: on ? TC.primary : TC.muted,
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
              Icon(badgeIcon(widget.badge), color: Colors.white, size: 40),
              const SizedBox(height: 10),
              Text(
                badgeTitle(widget.badge),
                textAlign: TextAlign.center,
                style: TT.h2.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 6),
              const Text(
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
