import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:github_explorer/core/storage/local_storage_service.dart';

/// A [HttpClientAdapter] that answers requests from a scripted response,
/// letting tests exercise the real [Dio] configuration and the real error
/// mapping without touching the network.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter({
    this.statusCode = 200,
    this.body = '{}',
    this.headers = const <String, List<String>>{},
    this.error,
  });

  /// Throw this instead of responding — used to simulate a dead socket.
  Object? error;

  int statusCode;
  String body;
  Map<String, List<String>> headers;

  /// Every path this adapter was asked for, in order.
  final List<String> requestedPaths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedPaths.add(options.path);

    final Object? failure = error;
    if (failure != null) throw failure;

    return ResponseBody.fromString(
      body,
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
        ...headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// In-memory [LocalStorageService], so persistence tests need no platform
/// channel and no `SharedPreferences` test binding.
class InMemoryStorageService implements LocalStorageService {
  InMemoryStorageService([Map<String, String>? initial])
    : _values = <String, String>{...?initial};

  final Map<String, String> _values;

  /// When set, every write fails — used to prove the UI degrades gracefully.
  bool failWrites = false;

  Map<String, String> get values => Map<String, String>.unmodifiable(_values);

  @override
  Future<String?> readString(String key) async => _values[key];

  @override
  Future<void> writeString(String key, String value) async {
    if (failWrites) throw StateError('storage unavailable');
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}
