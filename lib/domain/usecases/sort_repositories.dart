import '../entities/github_repository.dart';

/// Orders repositories for display. Lives in the domain layer since it's a
/// business rule with defined tie-breaking, worth testing on its own.
class SortRepositories {
  const SortRepositories();

  List<GitHubRepository> call(
    List<GitHubRepository> repositories,
    RepositorySort sort,
  ) {
    final List<GitHubRepository> sorted = List<GitHubRepository>.of(
      repositories,
    );

    switch (sort) {
      case RepositorySort.stars:
        sorted.sort((GitHubRepository a, GitHubRepository b) {
          final int byStars = b.stargazersCount.compareTo(a.stargazersCount);
          // Equal star counts are common (often zero), so fall back to the
          // most recently touched repository, then to a stable name order.
          if (byStars != 0) return byStars;
          return _byUpdatedThenName(a, b);
        });

      case RepositorySort.recentlyUpdated:
        sorted.sort((GitHubRepository a, GitHubRepository b) {
          return _byUpdatedThenName(a, b);
        });
    }

    return sorted;
  }

  /// Newest first; repositories with a missing timestamp sink to the bottom
  /// instead of being ordered arbitrarily.
  static int _byUpdatedThenName(GitHubRepository a, GitHubRepository b) {
    final DateTime? aDate = a.updatedAt;
    final DateTime? bDate = b.updatedAt;

    if (aDate != null && bDate != null) {
      final int byDate = bDate.compareTo(aDate);
      if (byDate != 0) return byDate;
    } else if (aDate != null) {
      return -1;
    } else if (bDate != null) {
      return 1;
    }

    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }
}
