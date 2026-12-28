import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/utils/command.dart';
import 'package:my_vehicles/utils/result.dart';

void main() {
  group('Command0', () {
    test('is idle with no result initially', () {
      final command = Command0<int>(() async => const Result.ok(1));
      expect(command.running, isFalse);
      expect(command.completed, isFalse);
      expect(command.error, isFalse);
      expect(command.result, isNull);
    });

    test('is running during execution and completed on Ok', () async {
      final completer = Completer<Result<int>>();
      final command = Command0<int>(() => completer.future);
      var notifications = 0;
      command.addListener(() => notifications++);

      final future = command.execute();
      expect(command.running, isTrue);
      expect(command.result, isNull);
      expect(notifications, 1);

      completer.complete(const Result.ok(7));
      await future;

      expect(command.running, isFalse);
      expect(command.completed, isTrue);
      expect(command.error, isFalse);
      expect(command.result, isA<Ok<int>>());
      expect((command.result! as Ok<int>).value, 7);
      expect(notifications, 2);
    });

    test('sets error on Error', () async {
      final command = Command0<int>(
        () async => Result.error(Exception('fail')),
      );
      await command.execute();
      expect(command.running, isFalse);
      expect(command.error, isTrue);
      expect(command.completed, isFalse);
      expect(command.result, isA<Error<int>>());
    });

    test('does not rerun execute while already running', () async {
      final completer = Completer<Result<int>>();
      var calls = 0;
      final command = Command0<int>(() {
        calls++;
        return completer.future;
      });

      final first = command.execute();
      final second = command.execute();
      completer.complete(const Result.ok(1));
      await Future.wait([first, second]);

      expect(calls, 1);
      expect(command.completed, isTrue);
    });

    test('run returns the result', () async {
      final command = Command0<int>(() async => const Result.ok(3));
      final result = await command.run();
      expect((result as Ok<int>).value, 3);
      expect(command.result, same(result));
    });

    test('run while running returns the running result', () async {
      final completer = Completer<Result<int>>();
      var calls = 0;
      final command = Command0<int>(() {
        calls++;
        return completer.future;
      });

      final first = command.run();
      final second = command.run();
      completer.complete(const Result.ok(9));

      expect(await second, isA<Ok<int>>());
      expect(await first, same(await second));
      expect(calls, 1);
      expect(command.running, isFalse);
    });

    test('run while running rethrows the running error to both', () async {
      final completer = Completer<Result<int>>();
      final command = Command0<int>(() => completer.future);

      final first = command.run();
      final second = command.run();
      completer.completeError(StateError('boom'));

      await expectLater(first, throwsStateError);
      await expectLater(second, throwsStateError);
      expect(command.running, isFalse);
    });

    test('runs again after the previous run completes', () async {
      var calls = 0;
      final command = Command0<int>(() async => Result.ok(++calls));
      await command.run();
      final again = await command.run();
      expect((again as Ok<int>).value, 2);
    });

    test('clearResult resets the result and notifies', () async {
      final command = Command0<int>(() async => const Result.ok(1));
      await command.execute();
      var notifications = 0;
      command.addListener(() => notifications++);

      command.clearResult();

      expect(command.result, isNull);
      expect(command.completed, isFalse);
      expect(command.error, isFalse);
      expect(notifications, 1);
    });
  });

  group('Command1', () {
    test('passes the argument and completes on Ok', () async {
      final completer = Completer<Result<String>>();
      int? received;
      final command = Command1<String, int>((arg) {
        received = arg;
        return completer.future;
      });
      var notifications = 0;
      command.addListener(() => notifications++);

      final future = command.execute(5);
      expect(command.running, isTrue);
      expect(received, 5);

      completer.complete(const Result.ok('five'));
      await future;

      expect(command.running, isFalse);
      expect(command.completed, isTrue);
      expect((command.result! as Ok<String>).value, 'five');
      expect(notifications, 2);
    });

    test('sets error on Error', () async {
      final command = Command1<String, int>(
        (_) async => Result.error(Exception('fail')),
      );
      await command.execute(1);
      expect(command.error, isTrue);
      expect(command.completed, isFalse);
    });

    test('does not rerun execute while already running', () async {
      final completer = Completer<Result<String>>();
      final args = <int>[];
      final command = Command1<String, int>((arg) {
        args.add(arg);
        return completer.future;
      });

      final first = command.execute(1);
      final second = command.execute(2);
      completer.complete(const Result.ok('one'));
      await Future.wait([first, second]);

      expect(args, [1]);
    });

    test('run while running returns the first run result', () async {
      final completer = Completer<Result<String>>();
      final args = <int>[];
      final command = Command1<String, int>((arg) {
        args.add(arg);
        return completer.future;
      });

      final first = command.run(1);
      final second = command.run(2);
      completer.complete(const Result.ok('one'));

      expect(((await second) as Ok<String>).value, 'one');
      expect(await first, same(await second));
      expect(args, [1]);
    });

    test('clearResult resets the result', () async {
      final command = Command1<String, int>(
        (_) async => Result.error(Exception('fail')),
      );
      await command.execute(1);
      command.clearResult();
      expect(command.result, isNull);
      expect(command.error, isFalse);
    });
  });
}
