import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/data/datasources/recent_search_local_data_source.dart';
import 'package:github_explorer/data/repositories/recent_search_repository_impl.dart';
import 'package:github_explorer/domain/entities/github_user.dart';
import 'package:github_explorer/domain/entities/recent_search.dart';
import 'package:github_explorer/domain/repositories/recent_search_repository.dart';
import 'package:github_explorer/domain/usecases/manage_recent_searches.dart';
import 'package:github_explorer/presentation/providers/recent_search_provider.dart';

import '../../helpers/fakes.dart';

GitHubUser _user(String login) => GitHubUser(
  login: login,
  avatarUrl: 'https://example.com/$login.png',
  htmlUrl: 'https://github.com/$login',
  followers: 0,
  following: 0,
  publicRepos: 0,
  name: login.toUpperCase(),
);

void main() {
  late InMemoryStorageService storage;
  late RecentSearchProvider provider;

  setUp(() {
    storage = InMemoryStorageService();
    final RecentSearchRepository repository = RecentSearchRepositoryImpl(
      RecentSearchLocalDataSourceImpl(storage),
    );
    provider = RecentSearchProvider(RecentSearchUseCases.from(repository));
  });

  tearDown(() => provider.dispose());

  test('starts empty and uninitialized', () {
    expect(provider.searches, isEmpty);
    expect(provider.isInitialized, isFalse);
  });

  test('marks itself initialized after loading an empty history', () async {
    await provider.load();

    expect(provider.isInitialized, isTrue);
    expect(provider.isEmpty, isTrue);
  });

  test('records a successful search', () async {
    await provider.recordSearch(_user('octocat'));

    expect(provider.searches.single.login, 'octocat');
    expect(provider.searches.single.name, 'OCTOCAT');
  });

  test('keeps the newest search first and de-duplicates', () async {
    await provider.recordSearch(_user('a'));
    await provider.recordSearch(_user('b'));
    await provider.recordSearch(_user('a'));

    expect(
      provider.searches.map((RecentSearch s) => s.login).toList(),
      <String>['a', 'b'],
    );
  });

  test('caps the history at $maxRecentSearches', () async {
    for (final String login in <String>['a', 'b', 'c', 'd', 'e', 'f']) {
      await provider.recordSearch(_user(login));
    }

    expect(provider.searches, hasLength(maxRecentSearches));
    expect(provider.searches.first.login, 'f');
    expect(
      provider.searches.map((RecentSearch s) => s.login),
      isNot(contains('a')),
    );
  });

  test('removes a single entry', () async {
    await provider.recordSearch(_user('a'));
    await provider.recordSearch(_user('b'));

    await provider.remove('a');

    expect(provider.searches.single.login, 'b');
  });

  test('clears the whole history', () async {
    await provider.recordSearch(_user('a'));
    await provider.clearAll();

    expect(provider.searches, isEmpty);
  });

  test('restores a previously persisted history', () async {
    await provider.recordSearch(_user('octocat'));

    final RecentSearchProvider reopened = RecentSearchProvider(
      RecentSearchUseCases.from(
        RecentSearchRepositoryImpl(RecentSearchLocalDataSourceImpl(storage)),
      ),
    );
    addTearDown(reopened.dispose);
    await reopened.load();

    expect(reopened.searches.single.login, 'octocat');
  });

  test('a storage failure never breaks the screen', () async {
    storage.failWrites = true;

    // Must not throw: the search itself already succeeded, and history is
    // only a convenience.
    await provider.recordSearch(_user('octocat'));

    expect(provider.searches, isEmpty);
  });

  test('exposes an unmodifiable list', () {
    expect(
      () => provider.searches.add(
        RecentSearch(login: 'x', searchedAt: DateTime.utc(2026)),
      ),
      throwsUnsupportedError,
    );
  });
}
