import '../constants/app_strings.dart';

/// Base type for every failure that can surface in the application.
///
/// The presentation layer only ever sees subclasses of [AppException]; it must
/// never depend on `DioException`, `SocketException` or any other transport
/// detail. Each exception carries copy that is safe to render directly.
sealed class AppException implements Exception {
  const AppException({
    required this.title,
    required this.message,
    this.isRetryable = true,
    this.cause,
  });

  /// Short headline, suitable for an error state heading.
  final String title;

  /// Supporting sentence explaining what the user can do next.
  final String message;

  /// Whether offering a "Try again" affordance makes sense for this failure.
  final bool isRetryable;

  /// The original error, kept for logging only — never shown to the user.
  final Object? cause;

  @override
  String toString() => '$runtimeType($title: $message)';
}

/// No connectivity, DNS failure or a socket that could not be opened.
final class NetworkException extends AppException {
  const NetworkException({super.cause})
    : super(
        title: AppStrings.errorNetworkTitle,
        message: AppStrings.errorNetworkMessage,
      );
}

/// Connect / send / receive timeout.
final class TimeoutException extends AppException {
  const TimeoutException({super.cause})
    : super(
        title: AppStrings.errorTimeoutTitle,
        message: AppStrings.errorTimeoutMessage,
      );
}

/// HTTP 404 — the requested GitHub user does not exist.
final class NotFoundException extends AppException {
  const NotFoundException({super.cause})
    : super(
        title: AppStrings.errorNotFoundTitle,
        message: AppStrings.errorNotFoundMessage,
        isRetryable: false,
      );
}

/// HTTP 403/429 with an exhausted rate-limit quota.
final class RateLimitException extends AppException {
  RateLimitException({this.resetAt, super.cause})
    : super(
        title: AppStrings.errorRateLimitTitle,
        message: _buildMessage(resetAt),
        // Retrying immediately would only burn the quota further.
        isRetryable: false,
      );

  /// When the quota window resets, if GitHub told us.
  final DateTime? resetAt;

  static String _buildMessage(DateTime? resetAt) {
    if (resetAt == null) return AppStrings.errorRateLimitMessage;
    final String hh = resetAt.hour.toString().padLeft(2, '0');
    final String mm = resetAt.minute.toString().padLeft(2, '0');
    return '${AppStrings.errorRateLimitMessage} '
        '${AppStrings.errorRateLimitRetryAt('$hh:$mm')}';
  }
}

/// HTTP 5xx.
final class ServerException extends AppException {
  const ServerException({super.cause})
    : super(
        title: AppStrings.errorServerTitle,
        message: AppStrings.errorServerMessage,
      );
}

/// The payload did not match the shape we expect.
final class ParsingException extends AppException {
  const ParsingException({super.cause})
    : super(
        title: AppStrings.errorParsingTitle,
        message: AppStrings.errorParsingMessage,
      );
}

/// Local persistence (SharedPreferences) failed.
final class StorageException extends AppException {
  const StorageException({super.cause})
    : super(
        title: AppStrings.errorUnknownTitle,
        message: AppStrings.errorStorageMessage,
      );
}

/// Anything we did not anticipate.
final class UnknownException extends AppException {
  const UnknownException({super.cause})
    : super(
        title: AppStrings.errorUnknownTitle,
        message: AppStrings.errorUnknownMessage,
      );
}
