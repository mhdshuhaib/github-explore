import 'package:flutter/foundation.dart';

/// A public repository belonging to a [GitHubUser].
@immutable
class GitHubRepository {
  const GitHubRepository({
    required this.id,
    required this.name,
    required this.htmlUrl,
    required this.stargazersCount,
    required this.forksCount,
    this.description,
    this.language,
    this.updatedAt,
    this.isFork = false,
    this.isArchived = false,
  });

  final int id;
  final String name;
  final String htmlUrl;

  /// Null for repositories whose owner never wrote a description.
  final String? description;

  /// Null when GitHub could not detect a primary language (empty repos,
  /// documentation-only repos, and so on).
  final String? language;

  /// Null if the timestamp was missing or unparseable.
  final DateTime? updatedAt;

  final int stargazersCount;
  final int forksCount;
  final bool isFork;
  final bool isArchived;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GitHubRepository &&
          other.id == id &&
          other.name == name &&
          other.htmlUrl == htmlUrl &&
          other.description == description &&
          other.language == language &&
          other.updatedAt == updatedAt &&
          other.stargazersCount == stargazersCount &&
          other.forksCount == forksCount &&
          other.isFork == isFork &&
          other.isArchived == isArchived;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    htmlUrl,
    description,
    language,
    updatedAt,
    stargazersCount,
    forksCount,
    isFork,
    isArchived,
  );

  @override
  String toString() => 'GitHubRepository($name)';
}

/// The orderings offered by the repositories screen.
enum RepositorySort {
  stars(label: 'Stars'),
  recentlyUpdated(label: 'Recently updated');

  const RepositorySort({required this.label});

  final String label;
}
