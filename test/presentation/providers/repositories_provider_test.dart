import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/errors/app_exception.dart';
import 'package:github_explorer/core/state/view_state.dart';
import 'package:github_explorer/domain/entities/github_repository.dart';
import 'package:github_explorer/domain/entities/github_user.dart';
import 'package:github_explorer/domain/repositories/github_api_repository.dart';
import 'package:github_explorer/domain/usecases/get_user_repositories.dart';
import 'package:github_explorer/presentation/providers/repositories_provider.dart';

class _StubApiRepository implements GitHubApiRepository {
  List<GitHubRepository> repositories = const <GitHubRepository>[];
  Object? error;
  Completer<void>? gate;
  int calls = 0;

  @override
  Future<List<GitHubRepository>> getUserRepositories(String username) async {
    calls++;
    if (gate != null) await gate!.future;

    final Object? failure = error;
    if (failure != null) throw failure;
    return repositories;
  }

  @override
  Future<GitHubUser> getUser(String username) =>
      throw UnimplementedError('not used by these tests');
}

GitHubRepository _repo(String name, {int stars = 0, DateTime? updatedAt}) =>
    GitHubRepository(
      id: name.hashCode,
      name: name,
      htmlUrl: 'https://github.com/x/$name',
      stargazersCount: stars,
      forksCount: 0,
      updatedAt: updatedAt,
    );

void main() {
  late _StubApiRepository api;
  late RepositoriesProvider provider;

  setUp(() {
    api = _StubApiRepository();
    provider = RepositoriesProvider(GetUserRepositories(api));
  });

  tearDown(() => provider.dispose());

  test('starts idle, sorted by stars', () {
    expect(provider.state, isA<IdleState<List<GitHubRepository>>>());
    expect(provider.sort, RepositorySort.stars);
  });

  test('moves through loading to success, already sorted', () async {
    api
      ..gate = Completer<void>()
      ..repositories = <GitHubRepository>[
        _repo('small', stars: 1),
        _repo('big', stars: 99),
      ];

    final Future<void> pending = provider.load('torvalds');
    expect(provider.state, isA<LoadingState<List<GitHubRepository>>>());

    api.gate!.complete();
    await pending;

    expect(provider.state, isA<SuccessState<List<GitHubRepository>>>());
    expect(provider.state.dataOrNull?.first.name, 'big');
  });

  test('reports an empty result as empty rather than as an error', () async {
    await provider.load('ghost');

    expect(provider.state, isA<SuccessState<List<GitHubRepository>>>());
    expect(provider.isEmpty, isTrue);
  });

  test('surfaces a failure', () async {
    api.error = const NetworkException();

    await provider.load('torvalds');

    expect(provider.state.exceptionOrNull, isA<NetworkException>());
    expect(provider.isEmpty, isFalse);
  });

  test('re-sorts in place when the ordering changes', () async {
    api.repositories = <GitHubRepository>[
      _repo('starry', stars: 500, updatedAt: DateTime.utc(2026, 1, 1)),
      _repo('fresh', stars: 2, updatedAt: DateTime.utc(2026, 8, 1)),
    ];
    await provider.load('someone');
    expect(provider.state.dataOrNull?.first.name, 'starry');

    provider.changeSort(RepositorySort.recentlyUpdated);

    expect(provider.state.dataOrNull?.first.name, 'fresh');
    // Sorting is local: no second request was made.
    expect(api.calls, 1);
  });

  test('selecting the active sort does nothing', () async {
    await provider.load('someone');

    int notifications = 0;
    provider.addListener(() => notifications++);
    provider.changeSort(RepositorySort.stars);

    expect(notifications, 0);
  });

  test('a sort chosen before data arrives is applied on load', () async {
    api.repositories = <GitHubRepository>[
      _repo('starry', stars: 500, updatedAt: DateTime.utc(2026, 1, 1)),
      _repo('fresh', stars: 2, updatedAt: DateTime.utc(2026, 8, 1)),
    ];

    provider.changeSort(RepositorySort.recentlyUpdated);
    await provider.load('someone');

    expect(provider.state.dataOrNull?.first.name, 'fresh');
  });

  test('ignores a duplicate load while one is in flight', () async {
    api.gate = Completer<void>();

    final Future<void> first = provider.load('torvalds');
    await provider.load('torvalds');

    api.gate!.complete();
    await first;

    expect(api.calls, 1);
  });

  test('retry refetches even while loading', () async {
    api.error = const NetworkException();
    await provider.load('torvalds');

    api.error = null;
    api.repositories = <GitHubRepository>[_repo('ok')];
    await provider.retry();

    expect(api.calls, 2);
    expect(provider.state.dataOrNull, hasLength(1));
  });
}
