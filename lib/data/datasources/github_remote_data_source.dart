import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/network/dio_client.dart';
import '../models/github_repository_model.dart';
import '../models/github_user_model.dart';

/// Talks to the GitHub REST API. The only place `Dio` is invoked.
abstract interface class GitHubRemoteDataSource {
  Future<GitHubUserModel> fetchUser(String username, {CancelToken? cancelToken});

  Future<List<GitHubRepositoryModel>> fetchUserRepositories(
    String username, {
    CancelToken? cancelToken,
  });
}

class GitHubRemoteDataSourceImpl implements GitHubRemoteDataSource {
  const GitHubRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<GitHubUserModel> fetchUser(
    String username, {
    CancelToken? cancelToken,
  }) async {
    final Response<dynamic> response = await _client.dio.get<dynamic>(
      ApiConstants.user(Uri.encodeComponent(username)),
      cancelToken: cancelToken,
    );

    final dynamic data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ParsingException();
    }
    return GitHubUserModel.fromJson(data);
  }

  @override
  Future<List<GitHubRepositoryModel>> fetchUserRepositories(
    String username, {
    CancelToken? cancelToken,
  }) async {
    final Response<dynamic> response = await _client.dio.get<dynamic>(
      ApiConstants.userRepos(Uri.encodeComponent(username)),
      queryParameters: <String, dynamic>{
        'per_page': ApiConstants.reposPerPage,
        // Ask for the newest first so that users with more than one page of
        // repositories still get their most relevant work in the first page.
        'sort': 'updated',
        'direction': 'desc',
      },
      cancelToken: cancelToken,
    );

    final dynamic data = response.data;
    if (data is! List) {
      throw const ParsingException();
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(GitHubRepositoryModel.fromJson)
        .toList(growable: false);
  }
}
