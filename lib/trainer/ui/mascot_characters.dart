import 'package:flutter/widgets.dart';

import '../app/scope.dart';
import 'clap_bird.dart';
import 'mascot_clip.dart';
import 'motion.dart';

/// A helper character the learner can pick in Settings ("Maskot").
///
/// Every character draws the same set of pictures, so [mascotCatalog]
/// (state → pose/clip) never changes when the character does; only the
/// folder the pictures come from does:
///
///  * stills: `<root>/<pose>.png`, one per [MascotPose] (all required);
///  * clips: `<root>/anim/<file>.webp`, only those in [clips] (optional; a
///    missing clip falls back to the still picture of the state);
///  * clap rig: [clapRig] (optional; without it the clap screen shows the
///    hands instead of the clapping character).
///
/// To add a character: put its art under `assets/mascot/characters/<id>/`,
/// list the folders in `pubspec.yaml`, add an entry to [mascotCharacters].
/// The asset test fails until every still exists. Never register a
/// character without art (no placeholders in the picker).
///
/// The product logo and launch splash stay the brand bird
/// ([MascotCharacter.standard]) whatever the learner picks.
@immutable
class MascotCharacter {
  const MascotCharacter({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.root,
    this.paid = true,
    this.clips = const {},
    this.clapRig,
  });

  /// Stable id, stored in the save and used as the store product suffix.
  /// Never rename a shipped id.
  final String id;
  final String nameTr;
  final String nameEn;

  /// Asset folder without a trailing slash.
  final String root;

  /// Whether the character must be owned (server-verified) to be used.
  /// Only the default character is free.
  final bool paid;

  /// Clips this character has under `<root>/anim/`, same file names as the
  /// default character's ([MascotClip.asset]).
  final Set<MascotClip> clips;

  final ClapRig? clapRig;

  /// The default bird (LoveBird). Free, always owned, keeps the original
  /// asset paths so existing builds and the splash are untouched.
  static const standard = MascotCharacter(
    id: 'lovebird',
    nameTr: 'Vocalart',
    nameEn: 'Vocalart',
    root: 'assets/mascot',
    paid: false,
    clips: {
      MascotClip.offPitch,
      MascotClip.goodPitch,
      MascotClip.yourTurn,
      MascotClip.listen,
      MascotClip.hello,
      MascotClip.celebrate,
    },
    clapRig: ClapRig.standard,
  );

  String still(MascotPose pose) => '$root/${pose.name}.png';

  /// The clip's file for this character, or null when it has none.
  String? clip(MascotClip clip) {
    if (!clips.contains(clip)) return null;
    final file = clip.asset.substring(clip.asset.lastIndexOf('/') + 1);
    return '$root/anim/$file';
  }

  /// Store product id of a paid character (not registered in any store
  /// yet; see [MascotShop]).
  String get productId => 'vocalart.mascot.$id';
}

/// Every character in the picker, default first. Only characters whose art
/// is in the bundle belong here.
const List<MascotCharacter> mascotCharacters = [MascotCharacter.standard];

MascotCharacter? mascotById(
  String id, [
  List<MascotCharacter> among = mascotCharacters,
]) {
  for (final c in among) {
    if (c.id == id) return c;
  }
  return null;
}

/// Selling characters. Off: nothing is sold, a locked character only says
/// "soon". Turning it on needs store products and server verification of
/// one-time (non-consumable) purchases, which do not exist yet
/// (`verify-subscription` only verifies the Premium subscription), and a
/// separate user decision, like `ProPlan.salesEnabled`.
///
/// User decision 2026-11-20: each character is sold on its own; Premium
/// does not unlock characters. Ownership is only the server-verified set
/// given to `TrainerStore.attachMascotOwnership`, never `hasPro`.
abstract final class MascotShop {
  static const salesEnabled = false;
}

/// Whether the learner may use [character] given the server-verified set
/// of owned character ids. Free characters are always usable.
bool mascotUsable(MascotCharacter character, Set<String> owned) =>
    !character.paid || owned.contains(character.id);

/// The character to draw for a stored choice: an unknown id or a paid
/// character that is not (or no longer) owned falls back to the default,
/// so a refund or a removed character never leaves a screen empty.
MascotCharacter resolveMascot(
  String id,
  Set<String> owned, [
  List<MascotCharacter> among = mascotCharacters,
]) {
  final c = mascotById(id, among);
  if (c == null || !mascotUsable(c, owned)) return MascotCharacter.standard;
  return c;
}

/// The character the learner picked, for drawing. Registers a rebuild
/// dependency so a choice in Settings shows at once. Default where there is
/// no trainer in the tree.
MascotCharacter currentMascot(BuildContext context) {
  final store = context
      .dependOnInheritedWidgetOfExactType<TrainerScope>()
      ?.store;
  if (store == null) return MascotCharacter.standard;
  return resolveMascot(store.mascotId, store.ownedMascots);
}
