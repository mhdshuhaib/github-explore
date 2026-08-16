import '../entities/recent_search.dart';
import '../repositories/recent_search_repository.dart';

/// The recent-search use cases, bundled — the four operations are always
/// needed together, so this keeps the provider's constructor honest.
class RecentSearchUseCases {
  const RecentSearchUseCases({
    required this.getAll,
    required this.add,
    required this.remove,
    required this.clear,
  });

  /// Builds the full set from a repository.
  factory RecentSearchUseCases.from(RecentSearchRepository repository) {
    return RecentSearchUseCases(
      getAll: GetRecentSearches(repository),
      add: AddRecentSearch(repository),
      remove: RemoveRecentSearch(repository),
      clear: ClearRecentSearches(repository),
    );
  }

  final GetRecentSearches getAll;
  final AddRecentSearch add;
  final RemoveRecentSearch remove;
  final ClearRecentSearches clear;
}

/// Reads the locally stored search history.
class GetRecentSearches {
  const GetRecentSearches(this._repository);

  final RecentSearchRepository _repository;

  Future<List<RecentSearch>> call() => _repository.getRecentSearches();
}

/// Records a successful search, moving it to the top of the history.
class AddRecentSearch {
  const AddRecentSearch(this._repository);

  final RecentSearchRepository _repository;

  Future<List<RecentSearch>> call(RecentSearch search) =>
      _repository.addRecentSearch(search);
}

/// Deletes a single entry from the history.
class RemoveRecentSearch {
  const RemoveRecentSearch(this._repository);

  final RecentSearchRepository _repository;

  Future<List<RecentSearch>> call(String login) =>
      _repository.removeRecentSearch(login);
}

/// Empties the history.
class ClearRecentSearches {
  const ClearRecentSearches(this._repository);

  final RecentSearchRepository _repository;

  Future<void> call() => _repository.clearRecentSearches();
}
