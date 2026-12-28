/// Why a call to the backup agent failed
/// (`docs/03-backup-settings-i18n.md` §1.4).
///
/// Returned as the error of a `Result` by the backup repository; the UI
/// maps each case to a localized message.
sealed class BackupError implements Exception {
  const BackupError();
}

/// The server answered 409: its schema version is not the app's.
final class BackupVersionMismatch extends BackupError {
  const BackupVersionMismatch();

  @override
  bool operator ==(Object other) => other is BackupVersionMismatch;

  @override
  int get hashCode => (BackupVersionMismatch).hashCode;

  @override
  String toString() => 'BackupError: version mismatch';
}

/// The server answered with the non-2xx status [code] (400, 401, 500, ...).
final class BackupServerError extends BackupError {
  const BackupServerError(this.code);

  /// The HTTP status code.
  final int code;

  @override
  bool operator ==(Object other) =>
      other is BackupServerError && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'BackupError: server error $code';
}

/// The server answered 2xx with an empty body.
final class BackupEmptyResponse extends BackupError {
  const BackupEmptyResponse();

  @override
  bool operator ==(Object other) => other is BackupEmptyResponse;

  @override
  int get hashCode => (BackupEmptyResponse).hashCode;

  @override
  String toString() => 'BackupError: empty response';
}

/// The server could not be reached (timeout, DNS, connection refused).
///
/// [message] is the transport's own description, shown as is when present.
final class BackupUnreachable extends BackupError {
  const BackupUnreachable([this.message]);

  /// The transport's description of the failure, if any.
  final String? message;

  @override
  bool operator ==(Object other) =>
      other is BackupUnreachable && other.message == message;

  @override
  int get hashCode => message.hashCode;

  @override
  String toString() => 'BackupError: unreachable ($message)';
}

/// Backup and restore are not available in this build. No repository
/// returns it since the backup client exists (roadmap phase 5); it is kept
/// for builds or platforms without one.
final class BackupUnavailable extends BackupError {
  const BackupUnavailable();

  @override
  bool operator ==(Object other) => other is BackupUnavailable;

  @override
  int get hashCode => (BackupUnavailable).hashCode;

  @override
  String toString() => 'BackupError: not available';
}
