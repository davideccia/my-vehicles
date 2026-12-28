/// The presentation model of a multi-step operation (backup, restore) shown
/// by `StepProgressDialog` (`docs/03-backup-settings-i18n.md` §1.7).
library;

import 'package:flutter/foundation.dart';

/// The status of one step: `Running | Success | Error(message)` (§1.7).
@immutable
sealed class StepStatus {
  const StepStatus();
}

/// The step is in progress.
final class StepRunning extends StepStatus {
  const StepRunning();

  @override
  bool operator ==(Object other) => other is StepRunning;

  @override
  int get hashCode => (StepRunning).hashCode;

  @override
  String toString() => 'StepRunning()';
}

/// The step succeeded.
final class StepSuccess extends StepStatus {
  const StepSuccess();

  @override
  bool operator ==(Object other) => other is StepSuccess;

  @override
  int get hashCode => (StepSuccess).hashCode;

  @override
  String toString() => 'StepSuccess()';
}

/// The step failed with [message], shown under the step label.
final class StepError extends StepStatus {
  const StepError(this.message);

  /// The failure message, already human-readable.
  final String message;

  @override
  bool operator ==(Object other) =>
      other is StepError && other.message == message;

  @override
  int get hashCode => message.hashCode;

  @override
  String toString() => 'StepError($message)';
}

/// One row of the progress dialog: a localized [label], its [status] and an
/// optional [detail] line (e.g. "87 record aggiornati").
@immutable
class ProgressStep {
  const ProgressStep({required this.label, required this.status, this.detail});

  /// The localized step label.
  final String label;

  /// Where the step is.
  final StepStatus status;

  /// An extra localized line under the label, or `null` for none.
  final String? detail;

  @override
  bool operator ==(Object other) =>
      other is ProgressStep &&
      other.label == label &&
      other.status == status &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(label, status, detail);

  @override
  String toString() => 'ProgressStep($label, $status, $detail)';
}

/// The whole progress: the [steps] so far and whether the operation is over
/// ([isFinished] enables the dialog's OK button).
///
/// The Settings view maps the ViewModel's `OperationProgress` (step keys
/// `OperationStepKey.ping` / `upload` / `import`) to this with
/// `operationStepProgress`, localizing the labels and details.
@immutable
class StepProgress {
  const StepProgress({required this.steps, required this.isFinished});

  /// The steps reached so far, in order.
  final List<ProgressStep> steps;

  /// Whether no step is running any more (success or failure).
  final bool isFinished;

  @override
  bool operator ==(Object other) =>
      other is StepProgress &&
      other.isFinished == isFinished &&
      listEquals(other.steps, steps);

  @override
  int get hashCode => Object.hash(Object.hashAll(steps), isFinished);

  @override
  String toString() => 'StepProgress($steps, finished: $isFinished)';
}
