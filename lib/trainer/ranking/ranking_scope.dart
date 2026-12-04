import 'package:flutter/widgets.dart';

import '../../application/ranking/ranking_controller.dart';

/// The rankings for the screens below: personal bests on the device and,
/// once joined, the shared boards.
class RankingScope extends InheritedNotifier<RankingController> {
  const RankingScope({
    super.key,
    required RankingController controller,
    required super.child,
  }) : super(notifier: controller);

  RankingController get controller => notifier!;

  /// Null where the app runs without rankings (most widget tests).
  static RankingController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RankingScope>()?.controller;

  static RankingController? maybeRead(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RankingScope>()?.controller;
}
