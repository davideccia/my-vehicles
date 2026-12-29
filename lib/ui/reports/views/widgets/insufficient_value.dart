import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../report_icons.dart';

/// The one-line explanation of each [InsufficientReason]
/// (`docs/07-design-system.md` §11.6, §11.11).
extension InsufficientReasonText on InsufficientReason {
  /// The reason line, e.g. "Una sola lettura del contachilometri: ne
  /// servono due".
  String label(AppLocalizations l10n) => switch (this) {
    InsufficientReason.noReadingInPeriod => l10n.reportsReasonNoReadingInPeriod,
    InsufficientReason.singleReading => l10n.reportsReasonSingleReading,
    InsufficientReason.inconsistentOdometer =>
      l10n.reportsReasonInconsistentOdometer,
    InsufficientReason.zeroKm => l10n.reportsReasonZeroKm,
    InsufficientReason.noConsumptionPair => l10n.reportsReasonNoConsumptionPair,
    InsufficientReason.oneRefuel => l10n.reportsReasonOneRefuel,
  };
}

/// How a per-vehicle value reads in a fleet row (§11.6): its figure or
/// "–", and the reason line of an Insufficient value.
extension ReportSectionRowText<T> on ReportSection<T> {
  /// [format] of the data when ready, else [InsufficientFigure.dash].
  String valueOrDash(String Function(T data) format) => switch (this) {
    SectionReady(:final data) => format(data),
    _ => InsufficientFigure.dash,
  };

  /// The reason line when insufficient, else null.
  String? reasonOrNull(AppLocalizations l10n) => switch (this) {
    SectionInsufficient(:final reason) => reason.label(l10n),
    _ => null,
  };

  /// A fleet row's subtitle: [ready] of the data, the reason when
  /// insufficient, nothing when empty.
  Widget? rowSubtitle(AppLocalizations l10n, Widget Function(T data) ready) =>
      switch (this) {
        SectionReady(:final data) => ready(data),
        SectionInsufficient(:final reason) => Text(reason.label(l10n)),
        SectionEmpty() => null,
      };
}

/// The figure of an undefined metric: an en dash `–` in `onSurfaceVariant`,
/// weight 500, read as "Non disponibile". Pass the figure style it stands
/// in for ([AppTextStyles.figureKey] by default; a row's `figureSmall`).
class InsufficientFigure extends StatelessWidget {
  /// Creates the dash.
  const InsufficientFigure({this.style, super.key});

  /// The style of the figure it replaces.
  final TextStyle? style;

  /// The dash shown in place of a value.
  static const String dash = '–';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: context.l10n.reportsNotAvailable,
      excludeSemantics: true,
      child: Text(
        dash,
        style: (style ?? AppTextStyles.figureKey).copyWith(
          fontWeight: AppTypography.regular,
          fontVariations: AppTypography.regularVariations,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// A row figure: [text] in [style], read as "Non disponibile" when it is
/// the [InsufficientFigure.dash] (§11.8).
class ReportFigureText extends StatelessWidget {
  /// Creates the figure showing [text].
  const ReportFigureText(this.text, {this.style, this.textAlign, super.key});

  /// The formatted figure, or [InsufficientFigure.dash].
  final String text;

  /// The figure style.
  final TextStyle? style;

  /// The figure alignment.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final figure = Text(text, style: style, textAlign: textAlign);
    if (text != InsufficientFigure.dash) return figure;
    return Semantics(
      label: context.l10n.reportsNotAvailable,
      excludeSemantics: true,
      child: figure,
    );
  }
}

/// A 16dp icon (default `info`) and a `bodySmall onSurfaceVariant` line:
/// the Insufficient reason, the "fewer than 2 buckets" chart note, the
/// "select a vehicle" note, the excluded-vehicles footnote.
class ReportNote extends StatelessWidget {
  /// Creates a note showing [text].
  const ReportNote(this.text, {this.icon = ReportIcons.info, super.key});

  /// The note.
  final String text;

  /// The leading glyph.
  final IconData icon;

  /// Centres the 16dp icon on the text's first 18dp line.
  static const double _iconTopInset = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: _iconTopInset),
          child: Icon(
            icon,
            size: AppIconSize.small,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, style: theme.mutedCaption)),
      ],
    );
  }
}

/// An Insufficient key figure: [InsufficientFigure] over the [ReportNote]
/// with [reason]'s text (§11.6). In fleet rows use the parts instead: the
/// reason as the row subtitle and `–` as its value.
class InsufficientValue extends StatelessWidget {
  /// Creates the "–" + reason block.
  const InsufficientValue(this.reason, {super.key});

  /// Why the metric is undefined.
  final InsufficientReason reason;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      const InsufficientFigure(),
      const SizedBox(height: AppSpacing.xs),
      ReportNote(reason.label(context.l10n)),
    ],
  );
}
