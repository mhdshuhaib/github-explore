import '../../core/utils/json_reader.dart';
import '../../domain/entities/github_user.dart';
import '../../domain/entities/recent_search.dart';

/// Persisted form of a [RecentSearch].
class RecentSearchModel extends RecentSearch {
  const RecentSearchModel({
    required super.login,
    required super.searchedAt,
    super.name,
    super.avatarUrl,
  });

  /// Builds an entry from a profile the user just opened successfully.
  factory RecentSearchModel.fromUser(GitHubUser user, {DateTime? searchedAt}) {
    return RecentSearchModel(
      login: user.login,
      name: user.name,
      avatarUrl: user.avatarUrl,
      searchedAt: searchedAt ?? DateTime.now(),
    );
  }

  factory RecentSearchModel.fromEntity(RecentSearch search) {
    return RecentSearchModel(
      login: search.login,
      name: search.name,
      avatarUrl: search.avatarUrl,
      searchedAt: search.searchedAt,
    );
  }

  /// Tolerates entries written by older builds: a missing or malformed
  /// timestamp degrades to the epoch rather than failing the whole list.
  factory RecentSearchModel.fromJson(Map<String, dynamic> json) {
    return RecentSearchModel(
      login: json.readString('login'),
      name: json.readStringOrNull('name'),
      avatarUrl: json.readStringOrNull('avatar_url'),
      searchedAt:
          json.readDateOrNull('searched_at') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'login': login,
    'name': name,
    'avatar_url': avatarUrl,
    'searched_at': searchedAt.toIso8601String(),
  };
}
