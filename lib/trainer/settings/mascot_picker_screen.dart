import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../stats/stats_tab.dart' show tabHeader;
import '../ui/kit.dart';
import '../ui/mascot_characters.dart';
import '../ui/motion.dart';

/// Settings → Maskot: pick the helper character.
///
/// Free and owned characters are picked with a tap; the choice is saved
/// and every screen follows at once. A paid character the learner does not
/// own shows a lock and is never picked here. While [MascotShop.salesEnabled]
/// is off (or [sales] in tests) tapping it only says it is not on sale yet;
/// nothing starts a purchase.
class MascotPickerScreen extends StatelessWidget {
  const MascotPickerScreen({super.key, this.characters, this.sales});

  /// Replaces [mascotCharacters] in tests.
  final List<MascotCharacter>? characters;

  /// Replaces [MascotShop.salesEnabled] in tests.
  final bool? sales;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final list = characters ?? mascotCharacters;
    final owned = store.ownedMascots;
    final picked = resolveMascot(store.mascotId, owned, list);
    return Scaffold(
      backgroundColor: TC.canvas,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            CrumbBar(
              crumb: trCaps(tr('Ayarlar', 'Settings')),
              onBack: () => Navigator.of(context).pop(),
            ),
            tabHeader(
              tr('Yardımcı karakter', 'Helper character'),
              tr('Maskot', 'Mascot'),
              tr(
                'Derslerde sana eşlik edecek karakteri seç.',
                'Pick who keeps you company in lessons.',
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final c in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _CharacterRow(
                        character: c,
                        selected: c.id == picked.id,
                        usable: mascotUsable(c, owned),
                        onTap: () {
                          if (mascotUsable(c, owned)) {
                            store
                              ..mascotId = c.id
                              ..save();
                            return;
                          }
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  (sales ?? MascotShop.salesEnabled)
                                      ? tr(
                                          'Satın alma henüz bağlı değil.',
                                          'Purchasing is not connected yet.',
                                        )
                                      : tr(
                                          'Bu karakter yakında satışta.',
                                          'This character is on sale soon.',
                                        ),
                                ),
                              ),
                            );
                        },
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
}

class _CharacterRow extends StatelessWidget {
  const _CharacterRow({
    required this.character,
    required this.selected,
    required this.usable,
    required this.onTap,
  });

  final MascotCharacter character;
  final bool selected;
  final bool usable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = tr(character.nameTr, character.nameEn);
    final status = selected
        ? tr('Seçili', 'Selected')
        : usable
        ? (character.paid ? tr('Senin', 'Yours') : tr('Ücretsiz', 'Free'))
        : tr('Kilitli', 'Locked');
    return Semantics(
      button: true,
      selected: selected,
      label: '$name, $status',
      excludeSemantics: true,
      // A screen reader activates the node itself: excludeSemantics drops
      // the inner tap (dogfood 2026-12-07).
      onTap: onTap,
      child: AppCard(
        key: Key('mascot_pick_${character.id}'),
        lift: false,
        border: selected ? TC.primary : null,
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Opacity(
              opacity: usable ? 1 : 0.55,
              child: Mascot(
                size: 56,
                pose: MascotPose.sarki,
                character: character,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TT.title),
                  Text(status, style: TextStyle(fontSize: 12, color: TC.muted)),
                ],
              ),
            ),
            Icon(
              selected
                  ? Ic.circleCheck
                  : usable
                  ? Ic.chevronRight
                  : Ic.lock,
              color: selected ? TC.primary : TC.muted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
