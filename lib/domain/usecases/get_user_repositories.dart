import '../entities/github_repository.dart';
import '../repositories/github_api_repository.dart';

/// Fetches the public repositories for a user.
class GetUserRepositories {
  const GetUserRepositories(this._repository);

  final GitHubApiRepository _repository;

  Future<List<GitHubRepository>> call(String username) =>
      _repository.getUserRepositories(username.trim());
}
