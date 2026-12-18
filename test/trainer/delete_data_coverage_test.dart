// R1/R11 (ASTRA-01): "Delete my data" must reach every document the app
// keeps on the device. Each JSON document in lib is listed here with the
// step of the delete that removes it; a new document fails this test until
// its deletion is decided and written down (and tested where it lives).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Document name → how "Delete my data" (settings_tab.dart `_wipe`)
/// removes it.
const _deletedBy = {
  'ear_trainer': 'TrainerStore.resetAll',
  'ranking': 'RankingController.forget',
  'choir': 'ChoirStore.clearAll',
  'result_history': 'ResultHistoryRepository.clear',
  'research_log': 'ResearchLog.clear',
  'index': 'KeptTakeStore.deleteAll (kept takes folder)',
  'practice_preferences': 'PracticeReminderCoordinator.wipe',
  'review_pilot_checkpoint': 'TrainerStore.resetAll → ReviewPilotSink.revoke',
  // Only the old ResoniaApp shell, which no entry point opens.
  'learner_profile': 'not reachable from main.dart',
};

void main() {
  test('every JSON document in lib has a deletion step', () {
    final names = <String>{};
    final call = RegExp(r"JsonFileStore\(\s*[^,]+,\s*'([a-z0-9_-]+)'");
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('json_file_store.dart')) continue;
      for (final m in call.allMatches(f.readAsStringSync())) {
        names.add(m.group(1)!);
      }
    }
    expect(names, _deletedBy.keys.toSet());
  });

  test('the delete in settings calls every step listed', () {
    final wipe = File(
      'lib/trainer/settings/settings_tab.dart',
    ).readAsStringSync();
    for (final step in [
      'reminders?.wipe()',
      'history?.clear()',
      'research?.clear()',
      'choir?.clearAll()',
      'keptTakes?.deleteAll()',
      'ranking?.forget()',
      'store.resetAll()',
    ]) {
      expect(wipe, contains(step), reason: step);
    }
  });
}
