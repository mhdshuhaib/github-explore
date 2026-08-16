import '../entities/github_user.dart';
import '../repositories/github_api_repository.dart';

/// Fetches a single GitHub profile.
class GetUserProfile {
  const GetUserProfile(this._repository);

  final GitHubApiRepository _repository;

  Future<GitHubUser> call(String username) =>
      _repository.getUser(username.trim());
}
