import '../../core/utils/json_reader.dart';
import '../../domain/entities/github_user.dart';

/// Data-layer representation of `GET /users/{username}`, extending the
/// entity so repositories can hand it straight to the domain layer.
class GitHubUserModel extends GitHubUser {
  const GitHubUserModel({
    required super.login,
    required super.avatarUrl,
    required super.htmlUrl,
    required super.followers,
    required super.following,
    required super.publicRepos,
    super.name,
    super.bio,
    super.company,
    super.location,
    super.blog,
  });

  /// Optional fields go through [JsonReader], which turns empty strings into
  /// nulls so a sparse profile doesn't throw.
  factory GitHubUserModel.fromJson(Map<String, dynamic> json) {
    return GitHubUserModel(
      login: json.readString('login'),
      name: json.readStringOrNull('name'),
      avatarUrl: json.readString('avatar_url'),
      htmlUrl: json.readString(
        'html_url',
        fallback: 'https://github.com/${json.readString('login')}',
      ),
      bio: json.readStringOrNull('bio'),
      company: json.readStringOrNull('company'),
      location: json.readStringOrNull('location'),
      blog: json.readStringOrNull('blog'),
      followers: json.readInt('followers'),
      following: json.readInt('following'),
      publicRepos: json.readInt('public_repos'),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'login': login,
    'name': name,
    'avatar_url': avatarUrl,
    'html_url': htmlUrl,
    'bio': bio,
    'company': company,
    'location': location,
    'blog': blog,
    'followers': followers,
    'following': following,
    'public_repos': publicRepos,
  };
}
