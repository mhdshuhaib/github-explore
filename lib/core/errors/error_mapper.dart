import 'dart:io';

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import 'app_exception.dart';

/// Translates transport-level errors into domain [AppException]s.
///
/// This is the only place in the app allowed to know about `DioException`.
abstract final class ErrorMapper {
  const ErrorMapper._();

  static AppException map(Object error, [StackTrace? _]) {
    if (error is AppException) return error;
    if (error is DioException) return _fromDio(error);
    if (error is SocketException) return NetworkException(cause: error);
    if (error is FormatException) return ParsingException(cause: error);
    if (error is TypeError) return ParsingException(cause: error);
    return UnknownException(cause: error);
  }

  static AppException _fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return TimeoutException(cause: error);

      case DioExceptionType.connectionError:
        return NetworkException(cause: error);

      case DioExceptionType.badCertificate:
        return NetworkException(cause: error);

      case DioExceptionType.cancel:
        // A cancelled request is driven by our own code (a superseded search),
        // so there is nothing meaningful to tell the user.
        return UnknownException(cause: error);

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return NetworkException(cause: error);
        }
        if (error.error is FormatException) {
          return ParsingException(cause: error);
        }
        return UnknownException(cause: error);

      case DioExceptionType.badResponse:
        return _fromResponse(error);
    }
  }

  static AppException _fromResponse(DioException error) {
    final Response<dynamic>? response = error.response;
    final int status = response?.statusCode ?? 0;

    if (status == HttpStatus.notFound) {
      return NotFoundException(cause: error);
    }

    // GitHub signals an exhausted quota with 403 (classic) or 429 (secondary
    // limits) plus `x-ratelimit-remaining: 0`. A 403 without that header is a
    // genuine authorization failure, which for public endpoints we surface as
    // a generic server-side problem.
    if (status == HttpStatus.forbidden ||
        status == HttpStatus.tooManyRequests) {
      if (_isRateLimited(response)) {
        return RateLimitException(resetAt: _resetAt(response), cause: error);
      }
      return ServerException(cause: error);
    }

    if (status >= HttpStatus.internalServerError) {
      return ServerException(cause: error);
    }

    return UnknownException(cause: error);
  }

  static bool _isRateLimited(Response<dynamic>? response) {
    final String? remaining = response?.headers.value(
      ApiConstants.rateLimitRemainingHeader,
    );
    if (remaining != null) return int.tryParse(remaining) == 0;

    // Fall back to the message body when the header is absent (some proxies
    // strip it) — GitHub always mentions "rate limit" in the payload.
    final Object? data = response?.data;
    if (data is Map && data['message'] is String) {
      return (data['message'] as String).toLowerCase().contains('rate limit');
    }
    return false;
  }

  static DateTime? _resetAt(Response<dynamic>? response) {
    final String? reset = response?.headers.value(
      ApiConstants.rateLimitResetHeader,
    );
    final int? epochSeconds = reset == null ? null : int.tryParse(reset);
    if (epochSeconds == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000);
  }
}
