/// Where the backup agent is and how to authenticate to it: the base [url]
/// and the [apiKey] sent as `x-api-key` (`docs/03-backup-settings-i18n.md`
/// §1.1). Read from the settings at call time.
class const BackupEndpoint({
  /// The base URL, e.g. `http://192.168.1.100:3000`.
  required final String url,

  /// The API key.
  required final String apiKey,
}) {
  @override
  bool operator ==(Object other) =>
      other is BackupEndpoint && other.url == url && other.apiKey == apiKey;

  @override
  int get hashCode => Object.hash(url, apiKey);

  // The API key is a secret: never printed.
  @override
  String toString() => 'BackupEndpoint($url)';
}
