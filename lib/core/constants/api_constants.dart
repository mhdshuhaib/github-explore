/// Centralized GitHub REST API configuration.
///
/// Endpoints are declared as relative paths so that [ApiConstants.baseUrl] is
/// the single place a host change has to be made.
abstract final class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://api.github.com';

  /// `GET /users/{username}` — public profile of a single user.
  static String user(String username) => '/users/$username';

  /// `GET /users/{username}/repos` — public repositories of a single user.
  static String userRepos(String username) => '/users/$username/repos';

  /// GitHub recommends pinning the API version via the `Accept` header.
  static const Map<String, String> defaultHeaders = <String, String>{
    'Accept': 'application/vnd.github+json',
    'X-GitHub-Api-Version': '2022-11-28',
  };

  /// The API caps `per_page` at 100 for unauthenticated requests.
  static const int reposPerPage = 100;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 15);

  /// Header GitHub returns with the remaining quota for the current window.
  static const String rateLimitRemainingHeader = 'x-ratelimit-remaining';

  /// Header carrying the epoch-seconds timestamp when the quota resets.
  static const String rateLimitResetHeader = 'x-ratelimit-reset';
}
