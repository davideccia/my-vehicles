// Adapted from the Flutter compass_app sample (flutter/samples).
// Copyright 2024 The Flutter team. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// The outcome of an operation: either [Ok] with a value or [Error].
///
/// Evaluate it with an exhaustive switch:
/// ```dart
/// switch (result) {
///   case Ok(:final value):
///     print(value);
///   case Error(:final error):
///     print(error);
/// }
/// ```
sealed class Result<T> {
  const Result();

  /// Creates a successful [Result] holding [value].
  const factory Result.ok(T value) = Ok._;

  /// Creates a failed [Result] holding [error].
  const factory Result.error(Exception error) = Error._;
}

/// A successful [Result].
final class Ok<T> extends Result<T> {
  const Ok._(this.value);

  /// The value returned by the operation.
  final T value;

  @override
  String toString() => 'Result<$T>.ok($value)';
}

/// A failed [Result].
final class Error<T> extends Result<T> {
  const Error._(this.error);

  /// The exception raised by the operation.
  final Exception error;

  @override
  String toString() => 'Result<$T>.error($error)';
}
