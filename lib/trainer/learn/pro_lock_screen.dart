import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../domain/curriculum.dart';
import '../domain/trainers.dart';
import '../settings/membership_screen.dart';
import '../ui/kit.dart';

/// Shown instead of a lesson that lies past the free stage (ADR-042). It
/// only explains and links to the membership page: there is no purchase
/// here, and it is unreachable while `ProPlan.gateEnabled` is off.
class ProLockScreen extends StatelessWidget {
  const ProLockScreen({super.key, required this.node});
  final LessonNode node;

  @override
  Widget build(BuildContext context) => Scaffold(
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
                  tr('Bu ders Premium’da', 'This lesson is in Premium'),
                  subtitle: node.title,
                ),
                const SizedBox(height: 16),
                AppCard(
                  radius: 24,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Tag('PREMIUM', color: TC.primary),
                      const SizedBox(height: 14),
                      Text(
                        tr(
                          'İlk basamak ücretsiz. Sonraki basamaklar Premium '
                              'üyelikle açılır.',
                          'The first stage is free. The later stages open '
                              'with a Premium membership.',
                        ),
                        style: TT.title,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(
                          'Tamamladığın dersler, serbest çalışma ve günlük '
                              'rota açık kalır.',
                          'Lessons you have finished, free practice and the '
                              'daily route stay open.',
                        ),
                        style: TT.body,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                BigButton(
                  key: const Key('pro_lock_membership'),
                  label: tr('Üyeliği gör', 'See membership'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MembershipScreen(),
                    ),
                  ),
                ),
                Center(
                  child: TextLink(
                    tr('Geri dön', 'Go back'),
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
