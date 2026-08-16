import '../../core/errors/error_mapper.dart';
import '../../domain/entities/recent_search.dart';
import '../../domain/repositories/recent_search_repository.dart';
import '../datasources/recent_search_local_data_source.dart';
import '../models/recent_search_model.dart';

/// Applies the history rules — newest first, unique by login, capped at
/// [maxRecentSearches] — on top of the raw local store.
class RecentSearchRepositoryImpl implements RecentSearchRepository {
  const RecentSearchRepositoryImpl(this._local);

  final RecentSearchLocalDataSource _local;

  @override
  Future<List<RecentSearch>> getRecentSearches() async {
    try {
      return await _local.read();
    } catch (error, stackTrace) {
      throw ErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<List<RecentSearch>> addRecentSearch(RecentSearch search) async {
    try {
      final List<RecentSearchModel> current = await _local.read();

      // GitHub handles are case-insensitive, so `Octocat` must replace
      // `octocat` rather than creating a second entry.
      final String key = search.login.toLowerCase();
      final List<RecentSearchModel> updated = <RecentSearchModel>[
        RecentSearchModel.fromEntity(search),
        ...current.where(
          (RecentSearchModel item) => item.login.toLowerCase() != key,
        ),
      ].take(maxRecentSearches).toList(growable: false);

      await _local.write(updated);
      return updated;
    } catch (error, stackTrace) {
      throw ErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<List<RecentSearch>> removeRecentSearch(String login) async {
    try {
      final String key = login.toLowerCase();
      final List<RecentSearchModel> updated = (await _local.read())
          .where((RecentSearchModel item) => item.login.toLowerCase() != key)
          .toList(growable: false);

      await _local.write(updated);
      return updated;
    } catch (error, stackTrace) {
      throw ErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<void> clearRecentSearches() async {
    try {
      await _local.clear();
    } catch (error, stackTrace) {
      throw ErrorMapper.map(error, stackTrace);
    }
  }
}
