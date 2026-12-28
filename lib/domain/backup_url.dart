/// Whether [url] can be the base URL of the backup agent
/// (`docs/03-backup-settings-i18n.md` §1.8): non-blank, an `http` or
/// `https` scheme and a host, e.g. `http://192.168.1.10:3000` or
/// `https://host.example/path`.
///
/// A host without a scheme (`192.168.1.10:3000`) is invalid. Surrounding
/// whitespace is ignored.
bool isValidBackupUrl(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return false;
  final uri = Uri.tryParse(trimmed);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}
