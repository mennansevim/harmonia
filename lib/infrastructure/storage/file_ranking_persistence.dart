import 'package:path_provider/path_provider.dart';

import '../../application/ranking/ranking_controller.dart';
import 'json_file_store.dart';

class FileRankingPersistence implements RankingPersistence {
  FileRankingPersistence()
    : _store = JsonFileStore(getApplicationSupportDirectory, 'ranking');
  final JsonFileStore _store;
  @override
  Future<Map<String, Object?>?> read() => _store.read();
  @override
  Future<void> write(Map<String, Object?> doc) => _store.write(doc);
  @override
  Future<void> delete() => _store.delete();
}
