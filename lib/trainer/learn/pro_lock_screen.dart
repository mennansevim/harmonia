import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../domain/curriculum.dart';
import '../domain/pro_plan.dart';
import '../domain/trainers.dart';
import '../settings/membership_screen.dart';
import '../ui/kit.dart';
import '../ui/mascot_catalog.dart';

/// Shown instead of a lesson that lies past the free stage (ADR-042). It
/// only explains and links to the membership page: there is no purchase
/// here, and it is unreachable while `ProPlan.gateEnabled` is off.
///
/// STRAT-04: the page reads as the path going on, not as a wall: the stage
/// the lesson opens, what it brings and how many lessons it holds come
/// first; what stays free is said once, calmly, below the action.
class ProLockScreen extends StatelessWidget {
  const ProLockScreen({super.key, required this.node});
  final LessonNode node;

  /// The lessons of [node]'s stage, its closing checkpoint included.
  List<LessonNode> get _stageNodes {
    final stage = ProPlan.lessonStage(node);
    return [
      for (final n in trainerPaths[node.trainer]!.nodes)
        if (ProPlan.lessonStage(n) == stage) n,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final stageNodes = _stageNodes;
    final stageNo = ProPlan.lessonStage(node) + 1;
    final adds = [
      for (final n in stageNodes)
        for (final id in n.newItems) itemLabel(node.trainer, id, long: true),
    ];
    final lessons = stageNodes.where((n) => n.kind == NodeKind.lesson).length;
    final showMascot = mascotEnabled(context);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: Column(
          children: [
            CrumbBar(
              crumb: trCaps(
                tr(
                  'Beceriler / ${node.trainer.shortTitle}',
                  'Skills / ${node.trainer.shortTitle}',
                ),
              ),
            ),
            Expanded(
              child: ListView(
                key: const Key('pro_lock'),
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                children: [
                  PageTitle(
                    tr('Yolun devam ediyor', 'Your path goes on'),
                    subtitle: node.title,
                  ),
                  const SizedBox(height: 16),
                  HeroCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'BASAMAK $stageNo · PREMIUM',
                                  'STAGE $stageNo · PREMIUM',
                                ),
                                style: TT.heroCaps,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                node.trainer.title,
                                style: TT.display.copyWith(
                                  color: TC.onHero,
                                  fontSize: 26,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                tr(
                                  '$lessons ders ve bir ara durak',
                                  '$lessons lessons and a checkpoint',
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
                        if (showMascot) ...[
                          const SizedBox(width: 12),
                          const MascotView(
                            MascotState.progress,
                            size: 84,
                            badge: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (adds.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      tr('BU BASAMAKTA YENİ', 'NEW IN THIS STAGE'),
                      style: TT.caps,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      key: const Key('pro_lock_adds'),
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in adds) Tag(a, color: TC.primary),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  BigButton(
                    key: const Key('pro_lock_membership'),
                    label: tr('Premium’u incele', 'Look at Premium'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MembershipScreen(),
                      ),
                    ),
                  ),
                  Center(
                    child: TextLink(
                      tr('Şimdilik geri dön', 'Not now'),
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tr(
                      'İlk basamak, tamamladığın dersler, tekrar kartları, '
                          'serbest çalışma ve günlük rota ücretsiz kalır.',
                      'The first stage, lessons you have finished, review '
                          'cards, free practice and the daily route stay free.',
                    ),
                    textAlign: TextAlign.center,
                    style: TT.small,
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
