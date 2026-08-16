import 'package:flutter/foundation.dart';

import '../errors/app_exception.dart';

/// An exhaustive, strongly typed representation of an asynchronous screen
/// state — used instead of loose `isLoading` / `hasError` booleans.
///
/// Because it is `sealed`, a `switch` over a [ViewState] is checked by the
/// compiler: adding a new state breaks every incomplete `switch` at build
/// time rather than silently rendering nothing.
@immutable
sealed class ViewState<T> {
  const ViewState();

  /// Nothing has been requested yet.
  const factory ViewState.idle() = IdleState<T>;

  /// A request is in flight.
  const factory ViewState.loading() = LoadingState<T>;

  /// A request completed and produced [data].
  const factory ViewState.success(T data) = SuccessState<T>;

  /// A request failed with a domain-level [exception].
  const factory ViewState.failure(AppException exception) = FailureState<T>;

  bool get isLoading => this is LoadingState<T>;
  bool get isSuccess => this is SuccessState<T>;
  bool get isFailure => this is FailureState<T>;
  bool get isIdle => this is IdleState<T>;

  /// The payload when successful, otherwise `null`.
  T? get dataOrNull => switch (this) {
    SuccessState<T>(:final T data) => data,
    _ => null,
  };

  /// The failure when unsuccessful, otherwise `null`.
  AppException? get exceptionOrNull => switch (this) {
    FailureState<T>(:final AppException exception) => exception,
    _ => null,
  };
}

final class IdleState<T> extends ViewState<T> {
  const IdleState();

  @override
  bool operator ==(Object other) => other is IdleState<T>;

  @override
  int get hashCode => (IdleState<T>).hashCode;
}

final class LoadingState<T> extends ViewState<T> {
  const LoadingState();

  @override
  bool operator ==(Object other) => other is LoadingState<T>;

  @override
  int get hashCode => (LoadingState<T>).hashCode;
}

final class SuccessState<T> extends ViewState<T> {
  const SuccessState(this.data);

  final T data;

  @override
  bool operator ==(Object other) =>
      other is SuccessState<T> && other.data == data;

  @override
  int get hashCode => Object.hash(SuccessState<T>, data);
}

final class FailureState<T> extends ViewState<T> {
  const FailureState(this.exception);

  final AppException exception;

  @override
  bool operator ==(Object other) =>
      other is FailureState<T> && other.exception == exception;

  @override
  int get hashCode => Object.hash(FailureState<T>, exception);
}
