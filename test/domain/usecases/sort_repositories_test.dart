import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/domain/entities/github_repository.dart';
import 'package:github_explorer/domain/usecases/sort_repositories.dart';

GitHubRepository _repo(
  String name, {
  int stars = 0,
  DateTime? updatedAt,
}) => GitHubRepository(
  id: name.hashCode,
  name: name,
  htmlUrl: 'https://github.com/x/$name',
  stargazersCount: stars,
  forksCount: 0,
  updatedAt: updatedAt,
);

void main() {
  const SortRepositories sort = SortRepositories();

  test('sorts by stars, highest first', () {
    final List<GitHubRepository> result = sort(
      <GitHubRepository>[
        _repo('low', stars: 3),
        _repo('high', stars: 900),
        _repo('mid', stars: 40),
      ],
      RepositorySort.stars,
    );

    expect(
      result.map((GitHubRepository r) => r.name).toList(),
      <String>['high', 'mid', 'low'],
    );
  });

  test('breaks star ties with the most recent update', () {
    final List<GitHubRepository> result = sort(
      <GitHubRepository>[
        _repo('older', stars: 10, updatedAt: DateTime.utc(2026, 1, 1)),
        _repo('newer', stars: 10, updatedAt: DateTime.utc(2026, 8, 1)),
      ],
      RepositorySort.stars,
    );

    expect(result.first.name, 'newer');
  });

  test('sorts by update time, most recent first', () {
    final List<GitHubRepository> result = sort(
      <GitHubRepository>[
        _repo('a', updatedAt: DateTime.utc(2026, 3, 1)),
        _repo('b', updatedAt: DateTime.utc(2026, 8, 10)),
        _repo('c', updatedAt: DateTime.utc(2026, 6, 1)),
      ],
      RepositorySort.recentlyUpdated,
    );

    expect(
      result.map((GitHubRepository r) => r.name).toList(),
      <String>['b', 'c', 'a'],
    );
  });

  test('pushes repositories with no timestamp to the bottom', () {
    final List<GitHubRepository> result = sort(
      <GitHubRepository>[
        _repo('undated'),
        _repo('dated', updatedAt: DateTime.utc(2026, 1, 1)),
      ],
      RepositorySort.recentlyUpdated,
    );

    expect(
      result.map((GitHubRepository r) => r.name).toList(),
      <String>['dated', 'undated'],
    );
  });

  test('orders fully tied repositories by name, so results are stable', () {
    final List<GitHubRepository> input = <GitHubRepository>[
      _repo('zulu'),
      _repo('alpha'),
      _repo('mike'),
    ];

    expect(
      sort(input, RepositorySort.stars)
          .map((GitHubRepository r) => r.name)
          .toList(),
      <String>['alpha', 'mike', 'zulu'],
    );
  });

  test('does not mutate the input list', () {
    final List<GitHubRepository> input = <GitHubRepository>[
      _repo('a', stars: 1),
      _repo('b', stars: 9),
    ];

    sort(input, RepositorySort.stars);

    expect(input.first.name, 'a');
  });

  test('handles an empty list', () {
    expect(sort(const <GitHubRepository>[], RepositorySort.stars), isEmpty);
  });
}
