import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/state/view_state.dart';
import '../../domain/entities/github_user.dart';
import '../../domain/usecases/get_user_profile.dart';
import '../../domain/usecases/validate_username.dart';

/// Owns the search screen's profile lookup. Repositories and search
/// history live in their own providers so this one stays narrow.
class UserSearchProvider extends ChangeNotifier {
  /// [validateUsername] is injectable so tests can swap out the real regex.
  UserSearchProvider(
    this._getUserProfile, [
    this._validateUsername = const ValidateUsername(),
  ]);

  final GetUserProfile _getUserProfile;
  final ValidateUsername _validateUsername;

  ViewState<GitHubUser> _state = const ViewState<GitHubUser>.idle();
  ViewState<GitHubUser> get state => _state;

  String _query = '';

  /// Username behind the current state, used for the error view label and
  /// duplicate-search checks.
  String get query => _query;

  String? _validationError;

  String? get validationError => _validationError;

  /// Only the newest request is allowed to publish its result, so a slow
  /// first response can't clobber a faster second one.
  int _requestId = 0;

  bool get isLoading => _state.isLoading;

  /// Returns the profile on success, null otherwise — the caller can react
  /// (e.g. persist a recent search) without watching the provider.
  ///
  /// Pass [force] to bypass the duplicate-search skip, as the retry button does.
  Future<GitHubUser?> search(String rawUsername, {bool force = false}) async {
    final String username = rawUsername.trim();

    final String? error = _validateUsername(username);
    if (error != null) {
      _validationError = error;
      _state = const ViewState<GitHubUser>.idle();
      notifyListeners();
      return null;
    }

    // Already loading or already showing this profile — skip the request.
    if (!force && (_state.isLoading || _isAlreadyShowing(username))) {
      return _state.dataOrNull;
    }

    final int requestId = ++_requestId;
    _query = username;
    _validationError = null;
    _state = const ViewState<GitHubUser>.loading();
    notifyListeners();

    try {
      final GitHubUser user = await _getUserProfile(username);
      if (_isStale(requestId)) return null;

      _state = ViewState<GitHubUser>.success(user);
      notifyListeners();
      return user;
    } catch (error, stackTrace) {
      if (_isStale(requestId)) return null;

      final AppException exception = ErrorMapper.map(error, stackTrace);
      _state = ViewState<GitHubUser>.failure(exception);
      notifyListeners();
      return null;
    }
  }

  /// Re-runs the last query, e.g. from an error state's retry button.
  Future<GitHubUser?> retry() async {
    if (_query.isEmpty) return null;
    return search(_query, force: true);
  }

  /// Clears the inline error as the user starts fixing the input.
  void clearValidationError() {
    if (_validationError == null) return;
    _validationError = null;
    notifyListeners();
  }

  /// Returns the screen to its empty state.
  void reset() {
    _requestId++;
    _query = '';
    _validationError = null;
    _state = const ViewState<GitHubUser>.idle();
    notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  bool _isAlreadyShowing(String username) {
    final GitHubUser? current = _state.dataOrNull;
    return current != null &&
        current.login.toLowerCase() == username.toLowerCase();
  }

  /// True if a newer search superseded this one, or we disposed mid-request.
  bool _isStale(int requestId) => _disposed || requestId != _requestId;
}
