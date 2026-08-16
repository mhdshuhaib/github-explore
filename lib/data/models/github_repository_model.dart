import '../../core/utils/json_reader.dart';
import '../../domain/entities/github_repository.dart';

/// Data-layer representation of an item in `GET /users/{username}/repos`.
class GitHubRepositoryModel extends GitHubRepository {
  const GitHubRepositoryModel({
    required super.id,
    required super.name,
    required super.htmlUrl,
    required super.stargazersCount,
    required super.forksCount,
    super.description,
    super.language,
    super.updatedAt,
    super.isFork,
    super.isArchived,
  });

  factory GitHubRepositoryModel.fromJson(Map<String, dynamic> json) {
    return GitHubRepositoryModel(
      id: json.readInt('id'),
      name: json.readString('name'),
      htmlUrl: json.readString('html_url'),
      description: json.readStringOrNull('description'),
      language: json.readStringOrNull('language'),
      // Matches GitHub's own "Updated" label; falls back to `pushed_at` only
      // if `updated_at` is missing.
      updatedAt: json.readDateOrNull('updated_at') ??
          json.readDateOrNull('pushed_at'),
      stargazersCount: json.readInt('stargazers_count'),
      forksCount: json.readInt('forks_count'),
      isFork: json.readBool('fork'),
      isArchived: json.readBool('archived'),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'html_url': htmlUrl,
    'description': description,
    'language': language,
    'updated_at': updatedAt?.toIso8601String(),
    'stargazers_count': stargazersCount,
    'forks_count': forksCount,
    'fork': isFork,
    'archived': isArchived,
  };
}
