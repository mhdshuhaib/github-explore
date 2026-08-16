import 'dart:convert';

import '../../core/errors/app_exception.dart';
import '../../core/storage/local_storage_service.dart';
import '../models/recent_search_model.dart';

/// Reads and writes the recent-search history as a JSON array.
abstract interface class RecentSearchLocalDataSource {
  Future<List<RecentSearchModel>> read();
  Future<void> write(List<RecentSearchModel> searches);
  Future<void> clear();
}

class RecentSearchLocalDataSourceImpl implements RecentSearchLocalDataSource {
  const RecentSearchLocalDataSourceImpl(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<RecentSearchModel>> read() async {
    final String? raw = await _storage.readString(StorageKeys.recentSearches);
    if (raw == null || raw.isEmpty) return const <RecentSearchModel>[];

    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! List) return const <RecentSearchModel>[];

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RecentSearchModel.fromJson)
          // Guard against a corrupted entry with no login taking over the UI.
          .where((RecentSearchModel item) => item.login.isNotEmpty)
          .toList(growable: false);
    } on FormatException {
      // The stored blob is unreadable (a partial write, or a schema from an
      // older build). Drop it rather than blocking the search screen.
      await clear();
      return const <RecentSearchModel>[];
    }
  }

  @override
  Future<void> write(List<RecentSearchModel> searches) async {
    try {
      final String encoded = jsonEncode(
        searches
            .map((RecentSearchModel item) => item.toJson())
            .toList(growable: false),
      );
      await _storage.writeString(StorageKeys.recentSearches, encoded);
    } catch (error) {
      throw StorageException(cause: error);
    }
  }

  @override
  Future<void> clear() => _storage.remove(StorageKeys.recentSearches);
}
