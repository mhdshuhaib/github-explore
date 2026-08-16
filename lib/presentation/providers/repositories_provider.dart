import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/state/view_state.dart';
import '../../domain/entities/github_repository.dart';
import '../../domain/usecases/get_user_repositories.dart';
import '../../domain/usecases/sort_repositories.dart';

/// Owns the repositories screen: fetches one user's repositories and keeps
/// them ordered by the active [RepositorySort].
///
/// Scoped per screen rather than app-wide, so popping back releases the list
/// instead of holding it for a user we're done with.
class RepositoriesProvider extends ChangeNotifier {
  RepositoriesProvider(
    this._getUserRepositories, [
    this._sortRepositories = const SortRepositories(),
  ]);

  final GetUserRepositories _getUserRepositories;
  final SortRepositories _sortRepositories;

  ViewState<List<GitHubRepository>> _state =
      const ViewState<List<GitHubRepository>>.idle();

  /// Already ordered by [sort].
  ViewState<List<GitHubRepository>> get state => _state;

  RepositorySort _sort = RepositorySort.stars;
  RepositorySort get sort => _sort;

  String _username = '';
  String get username => _username;

  /// A successful load that returned nothing — drives the empty state.
  bool get isEmpty {
    final List<GitHubRepository>? data = _state.dataOrNull;
    return data != null && data.isEmpty;
  }

  int _requestId = 0;
  bool _disposed = false;

  /// Loads repositories for [username]. Calls while already loading are
  /// ignored unless [force] is set, as retry and pull-to-refresh do.
  Future<void> load(String username, {bool force = false}) async {
    if (!force && _state.isLoading) return;

    final int requestId = ++_requestId;
    _username = username.trim();
    _state = const ViewState<List<GitHubRepository>>.loading();
    notifyListeners();

    try {
      final List<GitHubRepository> repositories = await _getUserRepositories(
        _username,
      );
      if (_isStale(requestId)) return;

      _state = ViewState<List<GitHubRepository>>.success(
        _sortRepositories(repositories, _sort),
      );
      notifyListeners();
    } catch (error, stackTrace) {
      if (_isStale(requestId)) return;

      final AppException exception = ErrorMapper.map(error, stackTrace);
      _state = ViewState<List<GitHubRepository>>.failure(exception);
      notifyListeners();
    }
  }

  Future<void> retry() => load(_username, force: true);

  /// Re-sorts what's already in memory rather than re-fetching: GitHub
  /// returns the full set in one page for all but the most prolific accounts.
  void changeSort(RepositorySort sort) {
    if (_sort == sort) return;
    _sort = sort;

    final List<GitHubRepository>? data = _state.dataOrNull;
    if (data != null) {
      _state = ViewState<List<GitHubRepository>>.success(
        _sortRepositories(data, sort),
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  bool _isStale(int requestId) => _disposed || requestId != _requestId;
}
