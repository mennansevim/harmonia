import 'package:flutter/widgets.dart';

import '../../trainer/app/scope.dart';
import '../../trainer/domain/range_leaderboard.dart';
import '../domain/range_result.dart';
import 'choir_scope.dart';

/// RANGE-LEADER: my podium place and note medals on [choirId]'s whole-choir
/// range board, as I can see it (my shared result included), or null when
/// I have no shared result there.
({RangePlace? place, List<RangeMedal> medals})? myChoirRangeAwards(
  BuildContext context,
  String choirId, {
  required String modelVersion,
}) {
  final store = ChoirScope.read(context).store;
  final me = store.meIn(choirId);
  if (me == null || store.myRange(choirId) == null) return null;
  final board = rangeLeaderboardOf(
    store.rangeBoardOf(choirId, modelVersion: modelVersion),
  );
  final row = board.rowOf(me.userId);
  if (row == null) return null;
  return (place: row.place, medals: board.medalsOf(me.userId));
}

/// Keeps the best choir award in the trainer record (badge evidence). Runs
/// on events (a share went through, the board opened), never in build.
/// Without the trainer in the tree nothing is kept.
void recordChoirRangeAwards(
  BuildContext context,
  String choirId, {
  required String modelVersion,
}) {
  final awards = myChoirRangeAwards(
    context,
    choirId,
    modelVersion: modelVersion,
  );
  final trainer = TrainerScope.maybeRead(context)?.store;
  if (awards == null || trainer == null) return;
  final changed = trainer.recordRangeAward(
    place: awards.place == null ? null : awards.place!.index + 1,
    noteMedal: awards.medals.isNotEmpty,
  );
  if (changed) trainer.save();
}
