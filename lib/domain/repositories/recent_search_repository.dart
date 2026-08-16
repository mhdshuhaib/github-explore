import '../entities/recent_search.dart';

/// Contract for the locally persisted recent-search history.
abstract interface class RecentSearchRepository {
  /// Most recent first.
  Future<List<RecentSearch>> getRecentSearches();

  /// Adds [search] to the top of the history, de-duplicating by login
  /// (case-insensitively) and trimming the list to [maxRecentSearches].
  ///
  /// Returns the updated history.
  Future<List<RecentSearch>> addRecentSearch(RecentSearch search);

  /// Removes the entry for [login], if present. Returns the updated history.
  Future<List<RecentSearch>> removeRecentSearch(String login);

  /// Clears the entire history.
  Future<void> clearRecentSearches();
}

/// The history cap. Defined next to the contract because both the repository
/// implementation and its tests need to agree on it.
const int maxRecentSearches = 5;
