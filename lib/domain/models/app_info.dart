/// Facts about the running app shown in the Settings footer.
class const AppInfo({
  /// The version name, e.g. `1.0.0`, or `null` when the platform cannot
  /// tell.
  required final String? version,

  /// The schema version sent to the backup agent (`kBackupSchemaVersion`).
  required final int backupSchemaVersion,
}) {
  @override
  bool operator ==(Object other) =>
      other is AppInfo &&
      other.version == version &&
      other.backupSchemaVersion == backupSchemaVersion;

  @override
  int get hashCode => Object.hash(version, backupSchemaVersion);

  @override
  String toString() =>
      'AppInfo(version: $version, backupSchemaVersion: $backupSchemaVersion)';
}
