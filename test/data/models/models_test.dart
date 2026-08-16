import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/data/models/github_repository_model.dart';
import 'package:github_explorer/data/models/github_user_model.dart';
import 'package:github_explorer/data/models/recent_search_model.dart';

import '../../helpers/fixtures.dart';

Map<String, dynamic> _decode(String source) =>
    jsonDecode(source) as Map<String, dynamic>;

void main() {
  group('GitHubUserModel.fromJson', () {
    test('maps a complete payload', () {
      final GitHubUserModel user = GitHubUserModel.fromJson(
        _decode(Fixtures.userJson),
      );

      expect(user.login, 'octocat');
      expect(user.name, 'The Octocat');
      expect(user.bio, 'Mascot, mammal, mystery.');
      expect(user.company, '@github');
      expect(user.location, 'San Francisco');
      expect(user.followers, 15420);
      expect(user.following, 9);
      expect(user.publicRepos, 8);
      expect(user.htmlUrl, 'https://github.com/octocat');
    });

    test('keeps nullable fields null instead of throwing', () {
      final GitHubUserModel user = GitHubUserModel.fromJson(
        _decode(Fixtures.sparseUserJson),
      );

      expect(user.login, 'ghost');
      expect(user.name, isNull);
      expect(user.bio, isNull);
      expect(user.company, isNull);
      expect(user.location, isNull);
      // An empty string is treated as absent, so the UI does not render a
      // blank link row.
      expect(user.blog, isNull);
    });

    test('falls back to the handle for display when name is missing', () {
      final GitHubUserModel user = GitHubUserModel.fromJson(
        _decode(Fixtures.sparseUserJson),
      );

      expect(user.displayName, 'ghost');
      expect(user.hasDistinctName, isFalse);
    });

    test('survives missing keys and wrongly typed counts', () {
      final GitHubUserModel user = GitHubUserModel.fromJson(
        <String, dynamic>{'login': 'partial', 'followers': '42'},
      );

      expect(user.login, 'partial');
      expect(user.followers, 42);
      expect(user.following, 0);
      expect(user.publicRepos, 0);
      expect(user.avatarUrl, isEmpty);
      // html_url is absent, so the model derives a usable profile URL.
      expect(user.htmlUrl, 'https://github.com/partial');
    });

    test('round-trips through toJson', () {
      final GitHubUserModel original = GitHubUserModel.fromJson(
        _decode(Fixtures.userJson),
      );
      final GitHubUserModel restored = GitHubUserModel.fromJson(
        original.toJson(),
      );

      expect(restored, original);
    });
  });

  group('GitHubRepositoryModel.fromJson', () {
    late List<GitHubRepositoryModel> repos;

    setUp(() {
      repos = (jsonDecode(Fixtures.reposJson) as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(GitHubRepositoryModel.fromJson)
          .toList();
    });

    test('maps a complete repository', () {
      expect(repos.first.name, 'linux');
      expect(repos.first.description, 'Linux kernel source tree');
      expect(repos.first.language, 'C');
      expect(repos.first.stargazersCount, 178000);
      expect(repos.first.updatedAt, DateTime.utc(2026, 8, 14, 10));
      expect(repos.first.isFork, isFalse);
    });

    test('leaves null description and language null', () {
      expect(repos[1].description, isNull);
      expect(repos[1].language, isNull);
      expect(repos[1].isFork, isTrue);
      expect(repos[1].isArchived, isTrue);
    });

    test('tolerates a missing updated_at', () {
      expect(repos[2].updatedAt, isNull);
    });

    test('returns null for an unparseable timestamp rather than throwing', () {
      final GitHubRepositoryModel repo = GitHubRepositoryModel.fromJson(
        <String, dynamic>{'id': 9, 'name': 'x', 'updated_at': 'not-a-date'},
      );

      expect(repo.updatedAt, isNull);
      expect(repo.stargazersCount, 0);
    });

    test('round-trips through toJson', () {
      final GitHubRepositoryModel restored = GitHubRepositoryModel.fromJson(
        repos.first.toJson(),
      );

      expect(restored, repos.first);
    });
  });

  group('RecentSearchModel', () {
    test('builds from a user profile', () {
      final GitHubUserModel user = GitHubUserModel.fromJson(
        _decode(Fixtures.userJson),
      );
      final RecentSearchModel search = RecentSearchModel.fromUser(user);

      expect(search.login, 'octocat');
      expect(search.name, 'The Octocat');
      expect(search.avatarUrl, user.avatarUrl);
    });

    test('round-trips through JSON', () {
      final RecentSearchModel original = RecentSearchModel(
        login: 'octocat',
        name: 'The Octocat',
        avatarUrl: 'https://example.com/a.png',
        searchedAt: DateTime.utc(2026, 8, 16, 12, 30),
      );

      expect(RecentSearchModel.fromJson(original.toJson()), original);
    });

    test('degrades a corrupted timestamp to the epoch', () {
      final RecentSearchModel search = RecentSearchModel.fromJson(
        <String, dynamic>{'login': 'octocat', 'searched_at': 'garbage'},
      );

      expect(search.login, 'octocat');
      expect(search.searchedAt, DateTime.fromMillisecondsSinceEpoch(0));
    });
  });
}
