import 'package:flutter/foundation.dart';

/// A previously searched username, kept locally so the user can jump back to
/// a profile without retyping the handle. The avatar URL is stored alongside
/// it so the recent list can render a face before any network call.
@immutable
class RecentSearch {
  const RecentSearch({
    required this.login,
    required this.searchedAt,
    this.name,
    this.avatarUrl,
  });

  final String login;
  final String? name;
  final String? avatarUrl;
  final DateTime searchedAt;

  String get displayName => name ?? login;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecentSearch &&
          other.login == login &&
          other.name == name &&
          other.avatarUrl == avatarUrl &&
          other.searchedAt == searchedAt;

  @override
  int get hashCode => Object.hash(login, name, avatarUrl, searchedAt);

  @override
  String toString() => 'RecentSearch($login)';
}
