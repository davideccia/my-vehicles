import 'package:material_ui/material_ui.dart';

/// OK and warning colours for reminder and step status
/// (`docs/07-design-system.md` §2.5); `error` comes from the [ColorScheme].
///
/// Status is never shown by colour alone: every use pairs it with an icon
/// and a text. Read it with `StatusColors.of(context)`.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  /// Creates a status palette; prefer [light] and [dark].
  const StatusColors({
    required this.ok,
    required this.onOk,
    required this.okContainer,
    required this.onOkContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  /// Light theme values.
  static const light = StatusColors(
    ok: Color(0xFF1B6B45),
    onOk: Color(0xFFFFFFFF),
    okContainer: Color(0xFFCFEBD8),
    onOkContainer: Color(0xFF0C3A22),
    warning: Color(0xFF845400),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFDDB6),
    onWarningContainer: Color(0xFF2A1800),
  );

  /// Dark theme values.
  static const dark = StatusColors(
    ok: Color(0xFF8AD7A8),
    onOk: Color(0xFF00391F),
    okContainer: Color(0xFF005231),
    onOkContainer: Color(0xFFA5F3C2),
    warning: Color(0xFFFFB959),
    onWarning: Color(0xFF462A00),
    warningContainer: Color(0xFF643F00),
    onWarningContainer: Color(0xFFFFDDB6),
  );

  /// Icon/text colour for "in regola".
  final Color ok;

  /// Content on an [ok] fill.
  final Color onOk;

  /// OK chip background.
  final Color okContainer;

  /// Content on [okContainer].
  final Color onOkContainer;

  /// Text, icon and progress fill for "in scadenza".
  final Color warning;

  /// Content on a [warning] fill.
  final Color onWarning;

  /// Warning chip background.
  final Color warningContainer;

  /// Content on [warningContainer].
  final Color onWarningContainer;

  /// The status colours of the nearest [Theme]; falls back to the palette
  /// matching its brightness when the theme has no extension.
  static StatusColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<StatusColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  StatusColors copyWith({
    Color? ok,
    Color? onOk,
    Color? okContainer,
    Color? onOkContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) => StatusColors(
    ok: ok ?? this.ok,
    onOk: onOk ?? this.onOk,
    okContainer: okContainer ?? this.okContainer,
    onOkContainer: onOkContainer ?? this.onOkContainer,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    warningContainer: warningContainer ?? this.warningContainer,
    onWarningContainer: onWarningContainer ?? this.onWarningContainer,
  );

  @override
  bool operator ==(Object other) =>
      other is StatusColors &&
      other.ok == ok &&
      other.onOk == onOk &&
      other.okContainer == okContainer &&
      other.onOkContainer == onOkContainer &&
      other.warning == warning &&
      other.onWarning == onWarning &&
      other.warningContainer == warningContainer &&
      other.onWarningContainer == onWarningContainer;

  @override
  int get hashCode => Object.hash(
    ok,
    onOk,
    okContainer,
    onOkContainer,
    warning,
    onWarning,
    warningContainer,
    onWarningContainer,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      ok: Color.lerp(ok, other.ok, t)!,
      onOk: Color.lerp(onOk, other.onOk, t)!,
      okContainer: Color.lerp(okContainer, other.okContainer, t)!,
      onOkContainer: Color.lerp(onOkContainer, other.onOkContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
    );
  }
}
