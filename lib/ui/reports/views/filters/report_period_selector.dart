import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../domain/epoch_day.dart';
import '../../../../domain/models/report_period.dart';
import '../../../core/app_icons.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../report_icons.dart';
import 'period_button.dart';
import 'report_period_labels.dart';

/// The Reports period filter (`docs/07-design-system.md` §11.1): a
/// [PeriodButton] that opens the period picker, a modal bottom sheet on
/// compact windows and a menu under the button from 600dp.
///
/// The picker lists the presets, each with its resolved range (All time:
/// Dal primo record a oggi) and a check on the selected one, then
/// Intervallo personalizzato…, which opens the date range picker
/// (`firstDate` = [firstRecordDay] or 1 January 2000, `lastDate` = [today]
/// plus one year). The chosen period goes to [onChanged].
class ReportPeriodSelector extends StatefulWidget {
  /// Creates the selector showing [period] and its [bounds].
  const ReportPeriodSelector({
    required this.period,
    required this.bounds,
    required this.today,
    required this.onChanged,
    this.firstRecordDay,
    super.key,
  });

  /// The minimum width of the menu picker.
  static const double menuMinWidth = 300;

  /// The selected period.
  final ReportPeriod period;

  /// The range the button shows (the effective range for All time), null
  /// when there is none.
  final PeriodBounds? bounds;

  /// The epoch day of the device's local calendar date; the presets
  /// resolve against it.
  final int today;

  /// The epoch day of the earliest refuel or service, the first date the
  /// custom range picker offers; null when there are no records.
  final int? firstRecordDay;

  /// Called with the picked period.
  final ValueChanged<ReportPeriod> onChanged;

  @override
  State<ReportPeriodSelector> createState() => _ReportPeriodSelectorState();
}

/// The minimum height of a picker row (§11.1).
const double _optionMinHeight = 56;

/// What the user chose in the picker.
sealed class _Choice {
  const _Choice();
}

final class _PresetChoice extends _Choice {
  const _PresetChoice(this.period);

  final ReportPeriod period;
}

final class _CustomChoice extends _Choice {
  const _CustomChoice();
}

/// One picker row's content.
typedef _Option = ({
  _Choice choice,
  String title,
  String subtitle,
  bool selected,
  IconData? icon,
});

class _ReportPeriodSelectorState extends State<ReportPeriodSelector> {
  final _menu = MenuController();

  /// The picker rows: the presets, then the custom range (after a divider).
  List<_Option> _options(BuildContext context) {
    final l10n = context.l10n;
    final formatters = context.formatters;
    final period = widget.period;
    return [
      for (final preset in ReportPeriod.presets)
        (
          choice: _PresetChoice(preset),
          title: preset.label(l10n),
          subtitle: preset is AllTimePeriod
              ? l10n.reportsPeriodAllTimeHint
              : periodRangeLabel(
                  l10n,
                  formatters,
                  preset.resolve(widget.today),
                ),
          selected: preset == period,
          icon: null,
        ),
      (
        choice: const _CustomChoice(),
        title: l10n.reportsPeriodCustom,
        subtitle: period is CustomPeriod
            ? periodRangeLabel(l10n, formatters, period.resolve(widget.today))
            : l10n.reportsPeriodCustomHint,
        selected: period is CustomPeriod,
        icon: ReportIcons.customRange,
      ),
    ];
  }

  void _apply(_Choice choice) {
    switch (choice) {
      case _PresetChoice(:final period):
        widget.onChanged(period);
      case _CustomChoice():
        unawaited(_pickCustomRange());
    }
  }

  Future<void> _openSheet() async {
    final choice = await showModalBottomSheet<_Choice>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => _PeriodSheet(options: _options(context)),
    );
    if (choice != null && mounted) _apply(choice);
  }

  /// The local midnight of epoch day [day], as the date pickers expect.
  static DateTime _localDate(int day) {
    final date = fromEpochDay(day);
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _pickCustomRange() async {
    final today = _localDate(widget.today);
    final first = widget.firstRecordDay == null
        ? DateTime(2000)
        : _localDate(widget.firstRecordDay!);
    final firstDate = first.isAfter(today) ? today : first;
    final lastDate = DateTime(today.year + 1, today.month, today.day);
    DateTimeRange? initial;
    if (widget.period case CustomPeriod(:final from, :final to)) {
      final start = DateTime(from.year, from.month, from.day);
      final end = DateTime(to.year, to.month, to.day);
      if (!start.isBefore(firstDate) && !end.isAfter(lastDate)) {
        initial = DateTimeRange(start: start, end: end);
      }
    }
    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: today,
      initialDateRange: initial,
      helpText: context.l10n.reportsPickerTitle,
    );
    if (picked == null || !mounted) return;
    widget.onChanged(
      CustomPeriod(from: dateOnly(picked.start), to: dateOnly(picked.end)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < AppBreakpoints.medium) {
      return PeriodButton(
        period: widget.period,
        bounds: widget.bounds,
        onPressed: _openSheet,
      );
    }
    final options = _options(context);
    return MenuAnchor(
      controller: _menu,
      alignmentOffset: const Offset(0, AppSpacing.xs),
      style: const MenuStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(ReportPeriodSelector.menuMinWidth, 0),
        ),
      ),
      menuChildren: [
        for (final (i, option) in options.indexed) ...[
          if (i == options.length - 1) const Divider(height: AppSpacing.lg),
          _PeriodMenuItem(option: option, onPressed: _apply),
        ],
      ],
      builder: (context, controller, _) => PeriodButton(
        period: widget.period,
        bounds: widget.bounds,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

/// The leading slot of a picker row: a check on the selected row, the
/// row's own [icon] (custom range) otherwise, else empty.
class _CheckSlot extends StatelessWidget {
  const _CheckSlot({required this.selected, required this.icon});

  final bool selected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: AppIconSize.standard,
      child: selected
          ? Icon(AppIcons.check, color: scheme.onSurface)
          : icon == null
          ? null
          : Icon(icon, color: scheme.onSurfaceVariant),
    );
  }
}

/// A picker row's two lines: the name in `bodyLarge` over the range in
/// `bodySmall onSurfaceVariant`.
class _OptionText extends StatelessWidget {
  const _OptionText(this.option);

  final _Option option;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(option.title, style: theme.textTheme.bodyLarge),
        Text(option.subtitle, style: AppTextStyles.tabular(theme.mutedCaption)),
      ],
    );
  }
}

/// The compact picker: title Periodo, the rows, a divider before the
/// custom range. Pops with the chosen [_Choice].
class _PeriodSheet extends StatelessWidget {
  const _PeriodSheet({required this.options});

  final List<_Option> options;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: Semantics(
              header: true,
              child: Text(
                context.l10n.reportsPeriod,
                style: theme.textTheme.titleLarge,
              ),
            ),
          ),
          for (final (i, option) in options.indexed) ...[
            if (i == options.length - 1) const Divider(height: AppSpacing.lg),
            Semantics(
              selected: option.selected,
              inMutuallyExclusiveGroup: true,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(option.choice),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: _optionMinHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      spacing: AppSpacing.lg,
                      children: [
                        _CheckSlot(
                          selected: option.selected,
                          icon: option.icon,
                        ),
                        Expanded(child: _OptionText(option)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A row of the menu picker (medium and wider windows).
class _PeriodMenuItem extends StatelessWidget {
  const _PeriodMenuItem({required this.option, required this.onPressed});

  final _Option option;
  final ValueChanged<_Choice> onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: option.selected,
    inMutuallyExclusiveGroup: true,
    child: MenuItemButton(
      style: MenuItemButton.styleFrom(
        minimumSize: const Size(0, _optionMinHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
      ),
      leadingIcon: _CheckSlot(selected: option.selected, icon: option.icon),
      onPressed: () => onPressed(option.choice),
      child: _OptionText(option),
    ),
  );
}
