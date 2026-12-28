/// The backup section's state machines (`docs/03-backup-settings-i18n.md`
/// §1.7), as immutable values held by `SettingsViewModel`.
///
/// Failures keep the [Exception] (usually a `BackupError`); the view turns
/// it into a localized message.
library;

import 'package:flutter/foundation.dart';

import '../../../domain/models/dashboard_stats.dart';

/// The connection test: `Idle | Loading | Success(timestamp) | Error`.
@immutable
sealed class PingState {
  const PingState();
}

/// Not run since the last edit of the URL or key.
final class PingIdle extends PingState {
  const PingIdle();
}

/// Waiting for the server.
final class PingLoading extends PingState {
  const PingLoading();
}

/// The server answered; [timestamp] is its clock, shown verbatim.
final class PingSuccess extends PingState {
  const PingSuccess(this.timestamp);

  /// The server's timestamp.
  final String timestamp;

  @override
  bool operator ==(Object other) =>
      other is PingSuccess && other.timestamp == timestamp;

  @override
  int get hashCode => timestamp.hashCode;
}

/// The test failed with [error].
final class PingFailure extends PingState {
  const PingFailure(this.error);

  /// Why.
  final Exception error;

  @override
  bool operator ==(Object other) =>
      other is PingFailure && other.error == error;

  @override
  int get hashCode => error.hashCode;
}

/// The remote row counts: `Idle | Loading | Success(stats) | Error`.
@immutable
sealed class DashboardStatsState {
  const DashboardStatsState();
}

/// Not loaded since the last edit or ping.
final class StatsIdle extends DashboardStatsState {
  const StatsIdle();
}

/// Loading.
final class StatsLoading extends DashboardStatsState {
  const StatsLoading();
}

/// Loaded [stats].
final class StatsSuccess extends DashboardStatsState {
  const StatsSuccess(this.stats);

  /// The remote counts.
  final DashboardStats stats;

  @override
  bool operator ==(Object other) =>
      other is StatsSuccess && other.stats == stats;

  @override
  int get hashCode => stats.hashCode;
}

/// Loading failed with [error].
final class StatsFailure extends DashboardStatsState {
  const StatsFailure(this.error);

  /// Why.
  final Exception error;

  @override
  bool operator ==(Object other) =>
      other is StatsFailure && other.error == error;

  @override
  int get hashCode => error.hashCode;
}

/// The steps of a backup (`ping`, `upload`) or a restore (`ping`,
/// `import`).
enum OperationStepKey { ping, upload, import }

/// Where one step is: running, done (with a row `count` for the last
/// step) or failed.
@immutable
sealed class OperationStepStatus {
  const OperationStepStatus();
}

/// The step is running.
final class OperationStepRunning extends OperationStepStatus {
  const OperationStepRunning();

  @override
  bool operator ==(Object other) => other is OperationStepRunning;

  @override
  int get hashCode => (OperationStepRunning).hashCode;
}

/// The step succeeded; [count] is the rows uploaded or imported, `null`
/// for the ping.
final class OperationStepDone extends OperationStepStatus {
  const OperationStepDone([this.count]);

  /// The rows uploaded or imported.
  final int? count;

  @override
  bool operator ==(Object other) =>
      other is OperationStepDone && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

/// The step failed with [error].
final class OperationStepFailed extends OperationStepStatus {
  const OperationStepFailed(this.error);

  /// Why.
  final Exception error;

  @override
  bool operator ==(Object other) =>
      other is OperationStepFailed && other.error == error;

  @override
  int get hashCode => error.hashCode;
}

/// One step of an [OperationProgress].
@immutable
class OperationStep {
  const OperationStep(this.key, this.status);

  /// Which step.
  final OperationStepKey key;

  /// Where it is.
  final OperationStepStatus status;

  @override
  bool operator ==(Object other) =>
      other is OperationStep && other.key == key && other.status == status;

  @override
  int get hashCode => Object.hash(key, status);

  @override
  String toString() => 'OperationStep(${key.name}, $status)';
}

/// A backup or a restore: `Idle | Progress(steps, isFinished)`.
@immutable
sealed class OperationState {
  const OperationState();
}

/// No operation to show.
final class OperationIdle extends OperationState {
  const OperationIdle();
}

/// An operation running or just finished: the dialog shows [steps] and
/// enables OK once [isFinished].
final class OperationProgress extends OperationState {
  const OperationProgress(this.steps, {required this.isFinished});

  /// The steps reached so far, in order.
  final List<OperationStep> steps;

  /// Whether no step is running any more.
  final bool isFinished;

  @override
  bool operator ==(Object other) =>
      other is OperationProgress &&
      other.isFinished == isFinished &&
      listEquals(other.steps, steps);

  @override
  int get hashCode => Object.hash(Object.hashAll(steps), isFinished);

  @override
  String toString() => 'OperationProgress($steps, finished: $isFinished)';
}
