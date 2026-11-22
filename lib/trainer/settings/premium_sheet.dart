import 'package:flutter/material.dart';

import '../../domain/analytics/product_event.dart';
import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/pro_plan.dart';
import '../ui/kit.dart';
import 'membership_screen.dart';

/// What Premium opens, one line each (ADR-042 lessons, ADR-047 coaching).
/// Only features the app actually locks are listed.
const premiumBenefits = [
  ProFeature.lessonPath,
  ProFeature.coach,
  ProFeature.melodyEcho,
  ProFeature.rhythmLadder,
  ProFeature.mockExam,
];

extension ProFeatureText on ProFeature {
  String get benefit => switch (this) {
    ProFeature.lessonPath => tr('Tüm ders basamakları', 'Every lesson stage'),
    ProFeature.coach => tr(
      'Kişisel koçluk: AI açıklamalı güçlü/zayıf yönler',
      'Personal coaching: strengths and weaknesses explained by AI',
    ),
    ProFeature.melodyEcho => tr(
      'Melodi yankısında ileri seviyeler',
      'Advanced melody echo levels',
    ),
    ProFeature.rhythmLadder => tr(
      'Ritim yankısında vuruş noktası olmayan seviyeler',
      'Rhythm echo levels without beat dots',
    ),
    ProFeature.mockExam => tr(
      'Konservatuvar deneme sınavı',
      'Conservatory mock exam',
    ),
    ProFeature.chordEcho => tr('Akor yankısı', 'Chord echo'),
    ProFeature.detailedStats => tr('Ayrıntılı istatistik', 'Detailed stats'),
  };

  IconData get icon => switch (this) {
    ProFeature.lessonPath => Ic.route,
    ProFeature.coach => Ic.sparkles,
    ProFeature.melodyEcho => Ic.music,
    ProFeature.rhythmLadder => Ic.hand,
    ProFeature.mockExam => Ic.graduationCap,
    ProFeature.chordEcho => Ic.layers,
    ProFeature.detailedStats => Ic.chartLine,
  };
}

/// The benefits with [lead] on top: like Rotori, one subscription opens all
/// of them, so the sheet never reads as paying for a single thing.
List<ProFeature> premiumBenefitsFor(ProFeature? lead) => [
  ?lead,
  for (final f in premiumBenefits)
    if (f != lead) f,
];

/// Opens the plans page and records the funnel event.
Future<void> openMembership(
  BuildContext context, {
  ProFeature? lead,
  required String source,
}) {
  TrainerScope.maybeRead(context)?.research?.record(
    ProductEventName.paywallViewed,
    {'feature': lead?.name, 'source': source},
  );
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const MembershipScreen()));
}

/// The paywall shown where a locked feature is tapped (Rotori's premium
/// sheet). It explains, lists every benefit and leads to the plans page,
/// which owns buying, restore and the "not on sale yet" state.
Future<void> showPremiumSheet(
  BuildContext context, {
  required ProFeature lead,
  required String source,
}) {
  TrainerScope.maybeRead(context)?.research?.record(
    ProductEventName.paywallViewed,
    {'feature': lead.name, 'source': source},
  );
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: TC.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheet) => SafeArea(
      child: Padding(
        key: const Key('premium_sheet'),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Ic.gem, color: TC.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr('Bu bölüm Premium’da', 'This part is in Premium'),
                    style: TT.h3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                'Tek üyelik hepsini açar; ücretsiz çalışma ve günlük rota '
                    'açık kalır.',
                'One membership opens all of these; free practice and the '
                    'daily route stay open.',
              ),
              style: TT.small,
            ),
            const SizedBox(height: 12),
            for (final (i, f) in premiumBenefitsFor(lead).indexed)
              Padding(
                key: Key('premium_benefit_${f.name}'),
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    TintIcon(f.icon, tint: i % TC.tints.length, size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        f.benefit,
                        style: i == 0
                            ? TT.title
                            : TT.body.copyWith(color: TC.muted),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            BigButton(
              key: const Key('premium_sheet_plans'),
              label: tr('Planları gör', 'See plans'),
              icon: Ic.gem,
              color: TC.sun,
              onPressed: () {
                Navigator.of(sheet).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MembershipScreen(),
                  ),
                );
              },
            ),
            TextButton(
              key: const Key('premium_sheet_close'),
              onPressed: () => Navigator.of(sheet).pop(),
              child: Text(tr('Şimdi değil', 'Not now')),
            ),
          ],
        ),
      ),
    ),
  );
}
