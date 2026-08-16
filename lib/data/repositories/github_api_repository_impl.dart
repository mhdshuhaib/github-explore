import '../../core/errors/error_mapper.dart';
import '../../domain/entities/github_repository.dart';
import '../../domain/entities/github_user.dart';
import '../../domain/repositories/github_api_repository.dart';
import '../datasources/github_remote_data_source.dart';

/// Bridges the remote data source to the domain contract, translating
/// failures so everything that leaves this class is a domain entity or an
/// `AppException`.
class GitHubApiRepositoryImpl implements GitHubApiRepository {
  const GitHubApiRepositoryImpl(this._remote);

  final GitHubRemoteDataSource _remote;

  @override
  Future<GitHubUser> getUser(String username) async {
    try {
      return await _remote.fetchUser(username);
    } catch (error, stackTrace) {
      throw ErrorMapper.map(error, stackTrace);
    }
  }

  @override
  Future<List<GitHubRepository>> getUserRepositories(String username) async {
    try {
      return await _remote.fetchUserRepositories(username);
    } catch (error, stackTrace) {
      throw ErrorMapper.map(error, stackTrace);
    }
  }
}
