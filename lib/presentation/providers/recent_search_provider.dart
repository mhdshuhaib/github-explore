import 'package:flutter/foundation.dart';

import '../../domain/entities/github_user.dart';
import '../../domain/entities/recent_search.dart';
import '../../domain/usecases/manage_recent_searches.dart';
import '../../data/models/recent_search_model.dart';

/// Owns the locally persisted search history shown on the search screen.
///
/// History is a convenience, not the main task, so every storage failure
/// here is swallowed into an empty list instead of surfaced as an error —
/// a device that can't write preferences shouldn't block searching.
class RecentSearchProvider extends ChangeNotifier {
  RecentSearchProvider(this._useCases);

  final RecentSearchUseCases _useCases;

  List<RecentSearch> _searches = const <RecentSearch>[];

  List<RecentSearch> get searches => List<RecentSearch>.unmodifiable(_searches);

  bool get isEmpty => _searches.isEmpty;

  bool _isInitialized = false;

  /// True once the first disk read completes, so the UI doesn't flash an
  /// empty history before it's actually loaded.
  bool get isInitialized => _isInitialized;

  bool _disposed = false;

  /// Safe to call more than once.
  Future<void> load() async {
    try {
      final List<RecentSearch> stored = await _useCases.getAll();
      _emit(stored);
    } catch (_) {
      _emit(const <RecentSearch>[]);
    }
  }

  /// Records a profile the user successfully opened.
  Future<void> recordSearch(GitHubUser user) async {
    try {
      final List<RecentSearch> updated = await _useCases.add(
        RecentSearchModel.fromUser(user),
      );
      _emit(updated);
    } catch (_) {
      // Search already succeeded; leave whatever's on screen alone.
    }
  }

  Future<void> remove(String login) async {
    try {
      final List<RecentSearch> updated = await _useCases.remove(login);
      _emit(updated);
    } catch (_) {
      // Non-critical.
    }
  }

  Future<void> clearAll() async {
    try {
      await _useCases.clear();
      _emit(const <RecentSearch>[]);
    } catch (_) {
      // Non-critical.
    }
  }

  void _emit(List<RecentSearch> searches) {
    if (_disposed) return;
    _searches = searches;
    _isInitialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
