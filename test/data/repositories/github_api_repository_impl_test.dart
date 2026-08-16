import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/errors/app_exception.dart' as app;
import 'package:github_explorer/core/network/dio_client.dart';
import 'package:github_explorer/data/datasources/github_remote_data_source.dart';
import 'package:github_explorer/data/repositories/github_api_repository_impl.dart';
import 'package:github_explorer/domain/entities/github_repository.dart';
import 'package:github_explorer/domain/entities/github_user.dart';

import '../../helpers/fakes.dart';
import '../../helpers/fixtures.dart';

/// Exercises the full data path — real Dio, real interceptors, real error
/// mapping — with only the socket replaced.
void main() {
  late FakeHttpAdapter adapter;
  late GitHubApiRepositoryImpl repository;

  setUp(() {
    adapter = FakeHttpAdapter();
    final DioClient client = DioClient();
    client.dio.httpClientAdapter = adapter;
    repository = GitHubApiRepositoryImpl(GitHubRemoteDataSourceImpl(client));
  });

  group('getUser', () {
    test('returns a user on 200', () async {
      adapter.body = Fixtures.userJson;

      final GitHubUser user = await repository.getUser('octocat');

      expect(user.login, 'octocat');
      expect(user.followers, 15420);
      expect(adapter.requestedPaths.single, '/users/octocat');
    });

    test('throws NotFoundException on 404', () async {
      adapter
        ..statusCode = 404
        ..body = Fixtures.notFoundJson;

      await expectLater(
        repository.getUser('nope'),
        throwsA(isA<app.NotFoundException>()),
      );
    });

    test('a not-found failure is not offered as retryable', () async {
      adapter
        ..statusCode = 404
        ..body = Fixtures.notFoundJson;

      final app.AppException error = await repository
          .getUser('nope')
          .then<app.AppException>(
            (_) => throw StateError('expected a failure'),
            onError: (Object e) => e as app.AppException,
          );

      expect(error.isRetryable, isFalse);
    });

    test('throws NetworkException when the socket fails', () async {
      adapter.error = const SocketException('no route to host');

      await expectLater(
        repository.getUser('octocat'),
        throwsA(isA<app.NetworkException>()),
      );
    });

    test('throws TimeoutException on a connect timeout', () async {
      adapter.error = DioException.connectionTimeout(
        timeout: const Duration(seconds: 1),
        requestOptions: RequestOptions(path: '/users/octocat'),
      );

      await expectLater(
        repository.getUser('octocat'),
        throwsA(isA<app.TimeoutException>()),
      );
    });

    test('maps an exhausted quota to RateLimitException with a reset', () async {
      final int resetEpoch =
          DateTime.utc(2026, 8, 16, 13).millisecondsSinceEpoch ~/ 1000;
      adapter
        ..statusCode = 403
        ..body = Fixtures.rateLimitJson
        ..headers = <String, List<String>>{
          'x-ratelimit-remaining': <String>['0'],
          'x-ratelimit-reset': <String>['$resetEpoch'],
        };

      final Object error = await repository
          .getUser('octocat')
          .then<Object>(
            (_) => throw StateError('expected a failure'),
            onError: (Object e) => e,
          );

      expect(error, isA<app.RateLimitException>());
      expect(
        (error as app.RateLimitException).resetAt,
        DateTime.fromMillisecondsSinceEpoch(resetEpoch * 1000),
      );
      // Retrying immediately would only burn more quota.
      expect(error.isRetryable, isFalse);
    });

    test('maps a 403 that is not a quota problem to ServerException', () async {
      adapter
        ..statusCode = 403
        ..body = '{"message": "Forbidden"}';

      await expectLater(
        repository.getUser('octocat'),
        throwsA(isA<app.ServerException>()),
      );
    });

    test('throws ServerException on 500', () async {
      adapter
        ..statusCode = 500
        ..body = '{"message": "oops"}';

      await expectLater(
        repository.getUser('octocat'),
        throwsA(isA<app.ServerException>()),
      );
    });

    test('throws ParsingException when the payload is not an object', () async {
      adapter.body = '[]';

      await expectLater(
        repository.getUser('octocat'),
        throwsA(isA<app.ParsingException>()),
      );
    });
  });

  group('getUserRepositories', () {
    test('returns parsed repositories', () async {
      adapter.body = Fixtures.reposJson;

      final List<GitHubRepository> repos = await repository.getUserRepositories(
        'torvalds',
      );

      expect(repos, hasLength(3));
      expect(repos.first.name, 'linux');
      expect(adapter.requestedPaths.single, '/users/torvalds/repos');
    });

    test('returns an empty list rather than an error for no repos', () async {
      adapter.body = Fixtures.emptyReposJson;

      expect(await repository.getUserRepositories('ghost'), isEmpty);
    });

    test('skips malformed entries instead of failing the whole list', () async {
      adapter.body = '[{"id":1,"name":"ok"}, 42, null]';

      final List<GitHubRepository> repos = await repository.getUserRepositories(
        'someone',
      );

      expect(repos, hasLength(1));
      expect(repos.single.name, 'ok');
    });

    test('throws NetworkException when offline', () async {
      adapter.error = const SocketException('offline');

      await expectLater(
        repository.getUserRepositories('torvalds'),
        throwsA(isA<app.NetworkException>()),
      );
    });
  });
}
