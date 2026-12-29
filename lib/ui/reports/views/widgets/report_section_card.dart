import 'package:material_ui/material_ui.dart';

import '../../../core/themes/dimens.dart';
import '../../../core/widgets/section_title.dart';
import '../charts/chart_frame.dart';

/// The static outlined card every report section sits in
/// (`docs/07-design-system.md` §11.1): a header row with a 20dp [icon] in
/// `onSurfaceVariant`, the [title] in `titleMedium` announced as a heading,
/// optional trailing 40dp icon buttons ([actions]: `TableToggleButton`,
/// `ConsumptionHelpButton`), then [child]. No ripple: the card itself is
/// not a button.
class ReportSectionCard extends StatelessWidget {
  /// Creates a section card.
  const ReportSectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.actions = const [],
    super.key,
  });

  /// The header's minimum height: one 40dp icon button.
  static const double headerMinHeight = 40;

  /// The section glyph, from `ReportIcons`.
  final IconData icon;

  /// The section title, e.g. Spesa.
  final String title;

  /// Trailing icon buttons in the header.
  final List<Widget> actions;

  /// The section body.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      // Chart tooltips stay inside the card (§11.5).
      child: ChartTooltipBounds(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: headerMinHeight),
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: AppIconSize.dense,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Semantics(
                          container: true,
                          header: true,
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// A group heading over the sections (Spese, Carburante e km,
/// Manutenzione): a `SectionTitle` (`titleSmall` in `primary`, heading
/// semantics) with the group's top margin (§11.1).
class ReportGroupHeading extends StatelessWidget {
  /// Creates a heading showing [text].
  const ReportGroupHeading(this.text, {super.key});

  /// The group name.
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: SectionTitle(text),
  );
}

/// A sub-heading inside a section, e.g. "Per veicolo": an optional
/// [leading] (a vehicle's dot) and the text in `titleSmall`, [spaceAbove]
/// above and 4dp below, announced as a heading.
class ReportSubheading extends StatelessWidget {
  /// Creates a sub-heading showing [text].
  const ReportSubheading(
    this.text, {
    this.leading,
    this.spaceAbove = AppSpacing.lg,
    super.key,
  });

  /// The sub-heading.
  final String text;

  /// A key before [text].
  final Widget? leading;

  /// The space above: 16dp after a block, 12dp between repeated groups.
  final double spaceAbove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: spaceAbove, bottom: AppSpacing.xs),
    child: Semantics(
      container: true,
      header: true,
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          ?leading,
          Flexible(
            child: Text(text, style: Theme.of(context).textTheme.titleSmall),
          ),
        ],
      ),
    ),
  );
}
