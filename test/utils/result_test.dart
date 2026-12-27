import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/utils/result.dart';

String describe(Result<int> result) => switch (result) {
  Ok(:final value) => 'ok $value',
  Error(:final error) => 'error $error',
};

void main() {
  group('Result', () {
    test('Result.ok creates an Ok holding the value', () {
      const result = Result<int>.ok(42);
      expect(result, isA<Ok<int>>());
      expect((result as Ok<int>).value, 42);
      expect(describe(result), 'ok 42');
    });

    test('Result.error creates an Error holding the exception', () {
      final exception = Exception('boom');
      final result = Result<int>.error(exception);
      expect(result, isA<Error<int>>());
      expect((result as Error<int>).error, same(exception));
      expect(describe(result), 'error Exception: boom');
    });

    test('toString describes the variant', () {
      expect(const Result<int>.ok(1).toString(), 'Result<int>.ok(1)');
      expect(
        Result<int>.error(Exception('x')).toString(),
        'Result<int>.error(Exception: x)',
      );
    });
  });
}
