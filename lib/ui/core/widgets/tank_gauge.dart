import 'package:material_ui/material_ui.dart';

import '../../../domain/tank_gauge.dart';
import '../app_icons.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import '../themes/typography.dart';

/// A refuel's tank level as four segments, each covering 25 points
/// (`docs/07-design-system.md` §6.3; the Kotlin `TankStatusBar`).
///
/// Height 8, gap 4, `surfaceContainerHighest` track with a `primary` fill
/// from [segmentFill]. A leading tank icon and the trailing percentage mean
/// the level is never read from length alone; screen readers hear
/// `cdTankStatus` ("Livello serbatoio: 75%") with the level as value.
/// Fill changes animate over [AppMotion.gauge].
class TankGauge extends StatelessWidget {
  /// Creates a gauge for a tank [level] in percent, clamped to 0..100.
  const TankGauge({required this.level, super.key});

  /// The segment height.
  static const double barHeight = 8;

  /// The leading icon size.
  static const double iconSize = AppIconSize.small;

  /// The tank level in percent.
  final int level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = level.clamp(0, 100);
    final duration = AppMotion.durationOf(context, AppMotion.gauge);
    return Semantics(
      container: true,
      label: context.l10n.cdTankStatus(percent),
      value: '$percent%',
      child: ExcludeSemantics(
        child: Row(
          children: [
            Icon(AppIcons.tank, size: iconSize, color: scheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Row(
                children: [
                  for (var i = 0; i < tankGaugeSegmentCount; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Container(
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: AppRadius.xsAll,
                        ),
                        clipBehavior: Clip.antiAlias,
                        alignment: AlignmentDirectional.centerStart,
                        child: AnimatedFractionallySizedBox(
                          key: ValueKey('tankSegment$i'),
                          duration: duration,
                          curve: AppMotion.standard,
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: segmentFill(percent, i),
                          heightFactor: 1,
                          child: ColoredBox(color: scheme.primary),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '$percent%',
              style: AppTextStyles.tabular(theme.textTheme.labelMedium!),
            ),
          ],
        ),
      ),
    );
  }
}
