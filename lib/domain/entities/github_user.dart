import 'package:flutter/foundation.dart';

/// A GitHub user as the rest of the app understands them — no JSON concerns,
/// nothing above the repository ever touches a raw `Map`.
@immutable
class GitHubUser {
  const GitHubUser({
    required this.login,
    required this.avatarUrl,
    required this.htmlUrl,
    required this.followers,
    required this.following,
    required this.publicRepos,
    this.name,
    this.bio,
    this.company,
    this.location,
    this.blog,
  });

  /// The handle, e.g. `octocat`. Always present.
  final String login;

  /// Display name — GitHub leaves this null when a user never set one.
  final String? name;

  final String avatarUrl;
  final String htmlUrl;
  final String? bio;
  final String? company;
  final String? location;
  final String? blog;

  final int followers;
  final int following;
  final int publicRepos;

  /// Name when available, handle otherwise — what the UI should headline.
  String get displayName => name ?? login;

  /// Whether a secondary handle line is worth rendering under the name.
  bool get hasDistinctName => name != null && name != login;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GitHubUser &&
          other.login == login &&
          other.name == name &&
          other.avatarUrl == avatarUrl &&
          other.htmlUrl == htmlUrl &&
          other.bio == bio &&
          other.company == company &&
          other.location == location &&
          other.blog == blog &&
          other.followers == followers &&
          other.following == following &&
          other.publicRepos == publicRepos;

  @override
  int get hashCode => Object.hash(
    login,
    name,
    avatarUrl,
    htmlUrl,
    bio,
    company,
    location,
    blog,
    followers,
    following,
    publicRepos,
  );

  @override
  String toString() => 'GitHubUser($login)';
}
