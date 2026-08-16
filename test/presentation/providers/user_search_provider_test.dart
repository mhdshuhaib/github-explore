import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/errors/app_exception.dart';
import 'package:github_explorer/core/state/view_state.dart';
import 'package:github_explorer/domain/entities/github_repository.dart';
import 'package:github_explorer/domain/entities/github_user.dart';
import 'package:github_explorer/domain/repositories/github_api_repository.dart';
import 'package:github_explorer/domain/usecases/get_user_profile.dart';
import 'package:github_explorer/presentation/providers/user_search_provider.dart';

/// A repository stub whose responses each test scripts directly.
class _StubApiRepository implements GitHubApiRepository {
  _StubApiRepository();

  GitHubUser? user;
  Object? error;

  /// When set, [getUser] waits on this before completing, so a test can
  /// observe the in-flight state.
  Completer<void>? gate;

  int getUserCalls = 0;

  @override
  Future<GitHubUser> getUser(String username) async {
    getUserCalls++;
    if (gate != null) await gate!.future;

    final Object? failure = error;
    if (failure != null) throw failure;
    return user ?? _user(username);
  }

  @override
  Future<List<GitHubRepository>> getUserRepositories(String username) async =>
      const <GitHubRepository>[];
}

GitHubUser _user(String login) => GitHubUser(
  login: login,
  avatarUrl: 'https://example.com/$login.png',
  htmlUrl: 'https://github.com/$login',
  followers: 10,
  following: 2,
  publicRepos: 5,
  name: login.toUpperCase(),
);

void main() {
  late _StubApiRepository api;
  late UserSearchProvider provider;

  setUp(() {
    api = _StubApiRepository();
    provider = UserSearchProvider(GetUserProfile(api));
  });

  tearDown(() => provider.dispose());

  test('starts idle', () {
    expect(provider.state, isA<IdleState<GitHubUser>>());
    expect(provider.validationError, isNull);
  });

  test('moves through loading to success', () async {
    api.gate = Completer<void>();

    final Future<GitHubUser?> pending = provider.search('octocat');
    expect(provider.state, isA<LoadingState<GitHubUser>>());
    expect(provider.isLoading, isTrue);

    api.gate!.complete();
    final GitHubUser? user = await pending;

    expect(user?.login, 'octocat');
    expect(provider.state.dataOrNull?.login, 'octocat');
    expect(provider.state, isA<SuccessState<GitHubUser>>());
  });

  test('exposes a not-found failure', () async {
    api.error = const NotFoundException();

    final GitHubUser? user = await provider.search('nope');

    expect(user, isNull);
    expect(provider.state, isA<FailureState<GitHubUser>>());
    expect(provider.state.exceptionOrNull, isA<NotFoundException>());
  });

  test('exposes a network failure', () async {
    api.error = const NetworkException();

    await provider.search('octocat');

    expect(provider.state.exceptionOrNull, isA<NetworkException>());
  });

  test('rejects invalid input without spending a request', () async {
    final GitHubUser? user = await provider.search('bad name!');

    expect(user, isNull);
    expect(api.getUserCalls, 0);
    expect(provider.validationError, isNotNull);
    expect(provider.state, isA<IdleState<GitHubUser>>());
  });

  test('clears the validation error as the user edits', () async {
    await provider.search('');
    expect(provider.validationError, isNotNull);

    provider.clearValidationError();
    expect(provider.validationError, isNull);
  });

  test('ignores a second submission while one is in flight', () async {
    api.gate = Completer<void>();

    final Future<GitHubUser?> first = provider.search('octocat');
    await provider.search('octocat');

    api.gate!.complete();
    await first;

    expect(api.getUserCalls, 1);
  });

  test('skips re-fetching the profile already on screen', () async {
    await provider.search('octocat');
    await provider.search('OCTOCAT');

    expect(api.getUserCalls, 1);
  });

  test('retry re-runs the last query even when unchanged', () async {
    await provider.search('octocat');
    await provider.retry();

    expect(api.getUserCalls, 2);
  });

  test('retry does nothing when nothing has been searched', () async {
    expect(await provider.retry(), isNull);
    expect(api.getUserCalls, 0);
  });

  test('a superseded response cannot overwrite a newer one', () async {
    // First search hangs; the second one is allowed to finish first.
    final Completer<void> slowGate = Completer<void>();
    api
      ..gate = slowGate
      ..user = _user('slow');
    final Future<GitHubUser?> slow = provider.search('slow');

    api
      ..gate = null
      ..user = _user('fast');
    await provider.search('fast', force: true);

    expect(provider.state.dataOrNull?.login, 'fast');

    // The stale request now completes and must be discarded.
    slowGate.complete();
    expect(await slow, isNull);
    expect(provider.state.dataOrNull?.login, 'fast');
  });

  test('reset returns the screen to idle', () async {
    await provider.search('octocat');
    provider.reset();

    expect(provider.state, isA<IdleState<GitHubUser>>());
    expect(provider.query, isEmpty);
  });

  test('notifies listeners on each state change', () async {
    int notifications = 0;
    provider.addListener(() => notifications++);

    await provider.search('octocat');

    // One for loading, one for success.
    expect(notifications, 2);
  });
}
