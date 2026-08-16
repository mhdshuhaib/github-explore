import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';

/// Owns the single [Dio] instance used by the whole application.
///
/// Data sources depend on this rather than constructing `Dio()` themselves,
/// so timeouts, headers and interceptors are configured exactly once.
class DioClient {
  DioClient({Dio? dio}) : _dio = dio ?? Dio() {
    _configure();
  }

  final Dio _dio;

  Dio get dio => _dio;

  void _configure() {
    _dio.options = _dio.options.copyWith(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: <String, String>{...ApiConstants.defaultHeaders},
      responseType: ResponseType.json,
      // We inspect status codes ourselves in ErrorMapper, but letting Dio
      // throw for non-2xx keeps the happy path in data sources clean.
      validateStatus: (int? status) =>
          status != null && status >= 200 && status < 300,
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: false,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          // Response bodies from GitHub are large; the status line is enough
          // to follow what happened during development.
          responseBody: false,
          error: true,
          logPrint: (Object message) => debugPrint(message.toString()),
        ),
      );
    }
  }

  /// Releases the underlying HTTP connections.
  void dispose() => _dio.close(force: true);
}
