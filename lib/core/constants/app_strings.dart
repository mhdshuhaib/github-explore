/// Every user-facing string in the application.
///
/// Keeping copy in one place keeps tone consistent and makes the app
/// straightforward to localize later (each getter becomes an ARB key).
abstract final class AppStrings {
  const AppStrings._();

  // App identity
  static const String appName = 'Github Explorer';
  static const String appTagline = 'Explore GitHub';
  static const String appSubtitle =
      'Search developers and dive into the code they ship.';

  // Search screen
  static const String searchHint = 'Enter GitHub username';
  static const String searchLabel = 'GitHub username';
  static const String searchAction = 'Search';
  static const String clearAction = 'Clear';
  static const String searchEmptyError = 'Enter a username to get started.';
  static const String searchInvalidError =
      'Usernames may only contain letters, numbers and single hyphens.';

  static const String idleTitle = 'Who are we looking for?';
  static const String idleMessage =
      'Search any GitHub handle to see their profile and repositories.';

  // Profile
  static const String followers = 'Followers';
  static const String following = 'Following';
  static const String repositories = 'Repositories';
  static const String noBio = 'This developer has not written a bio yet.';
  static const String viewRepositories = 'View repositories';

  // Recent searches
  static const String recentSearches = 'Recent searches';
  static const String clearAllRecent = 'Clear all';
  static const String removeRecent = 'Remove from recent searches';

  // Repositories screen
  static const String repositoriesTitle = 'Repositories';
  static const String sortBy = 'Sort by';
  static const String sortByStars = 'Stars';
  static const String sortByUpdated = 'Recently updated';

  /// Used when the row is too tight for the full label — a narrow phone, or a
  /// large system text scale.
  static const String sortByUpdatedShort = 'Updated';
  static const String noDescription = 'No description available';
  static const String unknownLanguage = 'Unknown';
  static const String emptyReposTitle = 'No public repositories';
  static const String emptyReposMessage =
      'This developer has not published any public repositories yet.';
  static String updatedPrefix(String value) => 'Updated $value';

  // Errors
  static const String errorNotFoundTitle = "We couldn't find that user";
  static const String errorNotFoundMessage =
      'Check the username and try again.';

  static const String errorNetworkTitle = 'Unable to connect to GitHub';
  static const String errorNetworkMessage =
      'Check your internet connection and try again.';

  static const String errorTimeoutTitle = 'The request timed out';
  static const String errorTimeoutMessage =
      'GitHub took too long to respond. Please try again.';

  static const String errorRateLimitTitle = 'GitHub request limit reached';
  static const String errorRateLimitMessage =
      'You have made too many requests to GitHub. Please wait a moment before '
      'searching again.';
  static String errorRateLimitRetryAt(String time) =>
      'You can try again after $time.';

  static const String errorServerTitle = 'GitHub is having trouble';
  static const String errorServerMessage =
      'The service is temporarily unavailable. Please try again shortly.';

  static const String errorParsingTitle = 'Unexpected response';
  static const String errorParsingMessage =
      'We received something we did not understand from GitHub.';

  static const String errorUnknownTitle = 'Something went wrong';
  static const String errorUnknownMessage =
      'An unexpected error occurred. Please try again.';

  static const String errorStorageMessage =
      'Recent searches could not be saved on this device.';

  static const String retry = 'Try again';

  // Accessibility
  static String avatarOf(String name) => 'Avatar of $name';
  static String starCount(int count) =>
      '$count ${count == 1 ? 'star' : 'stars'}';
  static const String toggleTheme = 'Toggle light and dark theme';
  static const String loading = 'Loading';
}
