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
/// A second execution while the action is running is ignored.
/// Use [Command0] for actions without arguments and [Command1] for actions
/// with one argument. Listen for changes to consume the result, then call
/// [clearResult].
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

  Future<void> _execute(CommandAction0<T> action) async {
    // Ignore repeated launches, e.g. multiple taps on a button.
    if (_running) return;

    _running = true;
    _result = null;
    notifyListeners();

    try {
      _result = await action();
    } finally {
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

  /// Runs the action; ignored if it is already running.
  Future<void> execute() async {
    await _execute(_action);
  }
}

/// A [Command] whose action takes one argument of type [A].
class Command1<T, A> extends Command<T> {
  /// Creates a command running [_action].
  Command1(this._action);

  final CommandAction1<T, A> _action;

  /// Runs the action with [argument]; ignored if it is already running.
  Future<void> execute(A argument) async {
    await _execute(() => _action(argument));
  }
}
