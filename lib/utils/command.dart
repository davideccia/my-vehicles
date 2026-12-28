// Adapted from the Flutter compass_app sample (flutter/samples).
// Copyright 2024 The Flutter team. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'result.dart';

/// An action without arguments that returns a [Result].
typedef CommandAction0<T> = Future<Result<T>> Function();

/// An action with one argument that returns a [Result].
typedef CommandAction1<T, A> = Future<Result<T>> Function(A);

/// Wraps a ViewModel action, exposing its running and result state.
///
/// A second execution while the action is running does not start it again:
/// it waits for the running one. Use [Command0] for actions without
/// arguments and [Command1] for actions with one argument. Listen for
/// changes to consume the result, then call [clearResult]; or `await` the
/// `run` method, which returns the result of the run it joins (e.g. a form's
/// submit callback, safe against a double tap).
abstract class Command<T> extends ChangeNotifier {
  Command();

  bool _running = false;

  /// Whether the action is currently running.
  bool get running => _running;

  Result<T>? _result;

  /// Whether the last execution completed with an [Error].
  bool get error => _result is Error;

  /// Whether the last execution completed with [Ok].
  bool get completed => _result is Ok;

  /// The result of the last execution, or null if none or cleared.
  Result<T>? get result => _result;

  /// Clears the last result and notifies listeners.
  void clearResult() {
    _result = null;
    notifyListeners();
  }

  Future<Result<T>>? _inFlight;

  Future<Result<T>> _execute(CommandAction0<T> action) async {
    // A repeated launch (e.g. a double tap) joins the running one.
    if (_inFlight case final inFlight?) return inFlight;

    final completer = Completer<Result<T>>();
    // Joiners get the error too; without any, it isn't reported twice.
    completer.future.ignore();
    _inFlight = completer.future;
    _running = true;
    _result = null;
    notifyListeners();

    try {
      final result = await action();
      _result = result;
      completer.complete(result);
      return result;
    } catch (error, stackTrace) {
      completer.completeError(error, stackTrace);
      rethrow;
    } finally {
      _inFlight = null;
      _running = false;
      notifyListeners();
    }
  }
}

/// A [Command] whose action takes no arguments.
class Command0<T> extends Command<T> {
  /// Creates a command running [_action].
  Command0(this._action);

  final CommandAction0<T> _action;

  /// Runs the action; while it is already running, waits for that run
  /// instead.
  Future<void> execute() async {
    await run();
  }

  /// Runs the action and returns its result; while it is already running,
  /// returns the result of that run instead of starting another.
  Future<Result<T>> run() => _execute(_action);
}

/// A [Command] whose action takes one argument of type [A].
class Command1<T, A> extends Command<T> {
  /// Creates a command running [_action].
  Command1(this._action);

  final CommandAction1<T, A> _action;

  /// Runs the action with [argument]; while it is already running, waits
  /// for that run instead ([argument] is dropped).
  Future<void> execute(A argument) async {
    await run(argument);
  }

  /// Runs the action with [argument] and returns its result; while it is
  /// already running, returns the result of that run instead of starting
  /// another ([argument] is dropped).
  Future<Result<T>> run(A argument) => _execute(() => _action(argument));
}
