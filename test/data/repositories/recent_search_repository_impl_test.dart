import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/errors/app_exception.dart';
import 'package:github_explorer/core/storage/local_storage_service.dart';
import 'package:github_explorer/data/datasources/recent_search_local_data_source.dart';
import 'package:github_explorer/data/repositories/recent_search_repository_impl.dart';
import 'package:github_explorer/domain/entities/recent_search.dart';
import 'package:github_explorer/domain/repositories/recent_search_repository.dart';

import '../../helpers/fakes.dart';

RecentSearch _search(String login, {int day = 1}) => RecentSearch(
  login: login,
  name: login.toUpperCase(),
  avatarUrl: 'https://example.com/$login.png',
  searchedAt: DateTime.utc(2026, 8, day),
);

void main() {
  late InMemoryStorageService storage;
  late RecentSearchRepositoryImpl repository;

  setUp(() {
    storage = InMemoryStorageService();
    repository = RecentSearchRepositoryImpl(
      RecentSearchLocalDataSourceImpl(storage),
    );
  });

  test('starts empty', () async {
    expect(await repository.getRecentSearches(), isEmpty);
  });

  test('adds a search and persists it across reads', () async {
    await repository.addRecentSearch(_search('octocat'));

    final List<RecentSearch> stored = await repository.getRecentSearches();
    expect(stored.single.login, 'octocat');
    expect(stored.single.avatarUrl, 'https://example.com/octocat.png');
  });

  test('puts the newest search first', () async {
    await repository.addRecentSearch(_search('a'));
    await repository.addRecentSearch(_search('b'));

    expect(
      (await repository.getRecentSearches())
          .map((RecentSearch s) => s.login)
          .toList(),
      <String>['b', 'a'],
    );
  });

  test('de-duplicates and moves an existing entry to the top', () async {
    await repository.addRecentSearch(_search('a'));
    await repository.addRecentSearch(_search('b'));
    await repository.addRecentSearch(_search('a', day: 5));

    final List<RecentSearch> stored = await repository.getRecentSearches();
    expect(stored.map((RecentSearch s) => s.login).toList(), <String>['a', 'b']);
    expect(stored.first.searchedAt, DateTime.utc(2026, 8, 5));
  });

  test('treats handles case-insensitively when de-duplicating', () async {
    await repository.addRecentSearch(_search('octocat'));
    await repository.addRecentSearch(_search('OctoCat'));

    final List<RecentSearch> stored = await repository.getRecentSearches();
    expect(stored, hasLength(1));
    expect(stored.single.login, 'OctoCat');
  });

  test('keeps at most $maxRecentSearches entries, dropping the oldest', () async {
    for (final String login in <String>['a', 'b', 'c', 'd', 'e', 'f']) {
      await repository.addRecentSearch(_search(login));
    }

    final List<RecentSearch> stored = await repository.getRecentSearches();
    expect(stored, hasLength(maxRecentSearches));
    expect(
      stored.map((RecentSearch s) => s.login).toList(),
      <String>['f', 'e', 'd', 'c', 'b'],
    );
  });

  test('removes a single entry, case-insensitively', () async {
    await repository.addRecentSearch(_search('a'));
    await repository.addRecentSearch(_search('b'));

    final List<RecentSearch> remaining = await repository.removeRecentSearch(
      'A',
    );

    expect(remaining.map((RecentSearch s) => s.login).toList(), <String>['b']);
  });

  test('removing an absent entry is a no-op', () async {
    await repository.addRecentSearch(_search('a'));

    expect(await repository.removeRecentSearch('zzz'), hasLength(1));
  });

  test('clears everything', () async {
    await repository.addRecentSearch(_search('a'));
    await repository.clearRecentSearches();

    expect(await repository.getRecentSearches(), isEmpty);
  });

  test('recovers from a corrupted store instead of throwing', () async {
    storage.values; // ensure the fake is in play
    await storage.writeString(StorageKeys.recentSearches, 'not json at all');

    expect(await repository.getRecentSearches(), isEmpty);
  });

  test('drops stored entries that have no login', () async {
    await storage.writeString(
      StorageKeys.recentSearches,
      '[{"login": ""}, {"login": "valid"}]',
    );

    final List<RecentSearch> stored = await repository.getRecentSearches();
    expect(stored.single.login, 'valid');
  });

  test('surfaces a StorageException when the device cannot write', () async {
    storage.failWrites = true;

    await expectLater(
      repository.addRecentSearch(_search('a')),
      throwsA(isA<StorageException>()),
    );
  });
}
