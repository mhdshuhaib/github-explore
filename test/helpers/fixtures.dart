/// Payloads modelled on real GitHub API responses, trimmed to the fields the
/// app consumes plus a few it deliberately ignores.
abstract final class Fixtures {
  const Fixtures._();

  static const String userJson = '''
{
  "login": "octocat",
  "id": 583231,
  "avatar_url": "https://avatars.githubusercontent.com/u/583231?v=4",
  "html_url": "https://github.com/octocat",
  "name": "The Octocat",
  "company": "@github",
  "blog": "https://github.blog",
  "location": "San Francisco",
  "bio": "Mascot, mammal, mystery.",
  "public_repos": 8,
  "followers": 15420,
  "following": 9
}
''';

  /// A profile where every optional field is null — the shape that breaks
  /// naive `fromJson` implementations.
  static const String sparseUserJson = '''
{
  "login": "ghost",
  "avatar_url": "https://avatars.githubusercontent.com/u/10137?v=4",
  "html_url": "https://github.com/ghost",
  "name": null,
  "company": null,
  "blog": "",
  "location": null,
  "bio": null,
  "public_repos": 0,
  "followers": 0,
  "following": 0
}
''';

  static const String notFoundJson = '''
{"message": "Not Found", "documentation_url": "https://docs.github.com/rest"}
''';

  static const String rateLimitJson = '''
{"message": "API rate limit exceeded for 1.2.3.4.",
 "documentation_url": "https://docs.github.com/rest/overview/rate-limits"}
''';

  static const String reposJson = '''
[
  {
    "id": 1,
    "name": "linux",
    "html_url": "https://github.com/torvalds/linux",
    "description": "Linux kernel source tree",
    "language": "C",
    "stargazers_count": 178000,
    "forks_count": 52000,
    "updated_at": "2026-08-14T10:00:00Z",
    "fork": false,
    "archived": false
  },
  {
    "id": 2,
    "name": "subsurface",
    "html_url": "https://github.com/torvalds/subsurface",
    "description": null,
    "language": null,
    "stargazers_count": 900,
    "forks_count": 300,
    "updated_at": "2026-08-16T09:00:00Z",
    "fork": true,
    "archived": true
  },
  {
    "id": 3,
    "name": "test-tlb",
    "html_url": "https://github.com/torvalds/test-tlb",
    "description": "Stupid memory latency tester",
    "language": "C",
    "stargazers_count": 900,
    "forks_count": 90,
    "updated_at": null,
    "fork": false,
    "archived": false
  }
]
''';

  static const String emptyReposJson = '[]';
}
