import '../entities/github_repository.dart';
import '../entities/github_user.dart';

/// Contract the domain layer depends on for GitHub data.
///
/// Named `...ApiRepository` to avoid colliding with the [GitHubRepository]
/// entity, which models an actual code repository. Implementations throw an
/// `AppException` subclass on failure; they never leak transport-level errors.
abstract interface class GitHubApiRepository {
  /// Fetches the public profile for [username].
  ///
  /// Throws `NotFoundException` when no such user exists.
  Future<GitHubUser> getUser(String username);

  /// Fetches the public repositories owned by [username].
  ///
  /// Returns an empty list — not an error — when the user has none.
  Future<List<GitHubRepository>> getUserRepositories(String username);
}
