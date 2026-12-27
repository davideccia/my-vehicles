import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/utils/result.dart';

/// The value of [result], failing the test when it is an error.
T okValue<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => fail('Expected Result.ok, got $error'),
};

/// The error of [result], failing the test when it is ok.
Exception errorOf<T>(Result<T> result) => switch (result) {
  Ok(:final value) => fail('Expected Result.error, got ok($value)'),
  Error(:final error) => error,
};
