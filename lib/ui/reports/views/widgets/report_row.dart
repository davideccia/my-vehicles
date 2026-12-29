import 'package:material_ui/material_ui.dart';

import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import 'insufficient_value.dart';

/// A row inside a section (legend rows, per-vehicle rows, fuel groups,
/// biggest expenses, last service per type): optional [leading] (ColorDot,
/// `SeriesSwatch`, type tile) · [title] in `bodyMedium` over a
/// `bodySmall onSurfaceVariant` [subtitle] · end-aligned [value] in
/// `titleSmall` 600 tabular over an optional [valueDetail]. At least 48dp
/// high; wraps at large text scales. Stack them in a [ReportRowList] for
/// the dividers.
class ReportRow extends StatelessWidget {
  /// Creates a row.
  const ReportRow({
    required this.title,
    this.leading,
    this.subtitle,
    this.value,
    this.valueDetail,
    this.valueStyle,
    super.key,
  });

  /// The leading key or icon.
  final Widget? leading;

  /// The row name, e.g. a vehicle name.
  final String title;

  /// The line under [title]; an Insufficient reason replaces it in fleet
  /// rows. A widget, so it can hold an `EstimatedChip`.
  final Widget? subtitle;

  /// The trailing figure, `–` when undefined.
  final String? value;

  /// A line under [value], e.g. a share `50%`.
  final String? valueDetail;

  /// The style of [value]; [AppTextStyles.figureSmall] by default
  /// (`figureMedium` for the Spesa legend rows).
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.bodySmall!.copyWith(color: muted);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: theme.textTheme.bodyMedium),
                  if (subtitle case final subtitle?)
                    DefaultTextStyle.merge(
                      style: AppTextStyles.tabular(small),
                      child: subtitle,
                    ),
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ReportFigureText(
                    value!,
                    textAlign: TextAlign.end,
                    style: valueStyle ?? AppTextStyles.figureSmall,
                  ),
                  if (valueDetail case final detail?)
                    ReportFigureText(
                      detail,
                      textAlign: TextAlign.end,
                      style: AppTextStyles.tabular(small),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// [children] (usually [ReportRow]s or `MeterRow`s) with a 1dp
/// `outlineVariant` divider between them.
class ReportRowList extends StatelessWidget {
  /// Creates the list.
  const ReportRowList({required this.children, super.key});

  /// The rows.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final divider = Theme.of(context).colorScheme.outlineVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed)
          if (i == 0)
            child
          else
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: divider)),
              ),
              child: child,
            ),
      ],
    );
  }
}

/// The body of a section Empty state (§11.7): one `bodyMedium
/// onSurfaceVariant` line, e.g. "Nessun rifornimento nel periodo".
class ReportEmptyLine extends StatelessWidget {
  /// Creates the line showing [text].
  const ReportEmptyLine(this.text, {super.key});

  /// The empty message.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
