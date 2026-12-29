/// The user's theme choice.
///
/// Stored in settings as [wireName] (`SYSTEM`, `LIGHT`, `DARK`), which
/// must not change. Pure Dart: the UI maps it to Flutter's
/// `ThemeMode`.
enum AppThemeMode {
  system('SYSTEM'),
  light('LIGHT'),
  dark('DARK');

  const AppThemeMode(this.wireName);

  /// The stored value.
  final String wireName;

  /// The [AppThemeMode] whose [wireName] is [value]; [system] when [value]
  /// is `null` or unknown.
  static AppThemeMode fromWireName(String? value) => values.firstWhere(
    (e) => e.wireName == value,
    orElse: () => AppThemeMode.system,
  );
}
