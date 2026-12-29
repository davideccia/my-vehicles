import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/report.dart';
import '../../../domain/models/report_period.dart';
import '../../../routing/routes.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/themes/typography.dart';
import '../../core/vehicle_colors.dart';
import '../../core/widgets/content_layout.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/list_slivers.dart';
import '../../core/widgets/loading_state.dart';
import '../view_models/reports_view_model.dart';
import 'charts/chart_frame.dart';
import 'filters/report_filters.dart';
import 'filters/report_period_labels.dart';
import 'report_icons.dart';
import 'sections/biggest_expenses_section.dart';
import 'sections/consumption_section.dart';
import 'sections/cost_per_km_section.dart';
import 'sections/fuel_price_section.dart';
import 'sections/km_section.dart';
import 'sections/last_service_section.dart';
import 'sections/refuel_habits_section.dart';
import 'sections/reminders_summary_section.dart';
import 'sections/service_type_spend_section.dart';
import 'sections/spend_section.dart';
import 'sections/spend_trend_section.dart';
import 'widgets/report_section_card.dart';

/// The Report tab (`docs/07-design-system.md` §11).
///
/// A medium app bar, then by state: a delayed spinner while loading, the
/// error with Riprova, the no-vehicles empty state with Vai ai veicoli, or
/// the filter block and the sections in their groups (§11.2). When the
/// period holds no refuel and no service in scope, one notice replaces
/// the period-scoped sections (§11.7, C4).
///
/// Below 840dp of content width the sections are one column (centred at
/// 640 from medium, like the list screens); from 840 each group is laid
/// out in pairs of columns, at most 1200 wide (§11.3).
class ReportsScreen extends StatelessWidget {
  /// Creates the Report screen driven by [viewModel].
  const ReportsScreen({required this.viewModel, super.key});

  /// The content width from which the sections sit in two columns.
  static const double twoColumnBreakpoint = AppBreakpoints.expanded;

  /// The widest the two-column content gets.
  static const double twoColumnMaxWidth = 1200;

  /// The screen's state and commands.
  final ReportsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final layout = ContentLayout.of(context);
          final twoColumns = width >= twoColumnBreakpoint;
          final inset = twoColumns
              ? math.max(layout.margin, (width - twoColumnMaxWidth) / 2)
              : layout.insetFor(width);
          return ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) => CustomScrollView(
              slivers: [
                SliverAppBar.medium(
                  title: Semantics(header: true, child: Text(l10n.navReports)),
                ),
                ...switch (viewModel.state) {
                  ReportsLoading() => const [
                    StateSliver(child: LoadingState()),
                  ],
                  ReportsError() => [
                    StateSliver(
                      child: ErrorState(
                        message: l10n.reportsLoadError,
                        actionLabel: l10n.reportsRetry,
                        onAction: viewModel.retry.execute,
                      ),
                    ),
                  ],
                  ReportsNoVehicles() => [
                    StateSliver(
                      child: EmptyState(
                        icon: AppIcons.reports,
                        message: l10n.reportsNoVehicles,
                        actionLabel: l10n.reportsGoToVehicles,
                        actionIcon: AppIcons.vehicles,
                        onAction: () => context.go(Routes.vehicles),
                      ),
                    ),
                  ],
                  ReportsReady(:final report) => _ready(
                    context,
                    report,
                    inset: inset,
                    twoColumns: twoColumns,
                  ),
                },
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _ready(
    BuildContext context,
    Report report, {
    required double inset,
    required bool twoColumns,
  }) {
    final filter = viewModel.filter;
    // ReportFilters pads itself: 16 when stacked, 24 on one row.
    final filterPadding = math.max(
      0.0,
      inset - (twoColumns ? AppSpacing.xl : AppSpacing.lg),
    );
    final blocks = _blocks(
      context,
      report,
      // Full width of a single column from medium up: room for the tiles.
      wideSingle: !twoColumns && inset > AppSpacing.lg,
    );
    final rows = twoColumns
        ? blocks
        : [for (final block in blocks) ...block.singles];
    final gap = twoColumns ? AppSpacing.lg : AppSpacing.md;
    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: filterPadding),
        sliver: SliverToBoxAdapter(
          child: ReportFilters(
            period: filter.period,
            bounds: viewModel.displayedBounds,
            today: viewModel.today,
            firstRecordDay: viewModel.firstRecordDay,
            onPeriodChanged: viewModel.setPeriod.execute,
            vehicles: viewModel.vehicles,
            selectedVehicleId: filter.vehicleId,
            onVehicleChanged: viewModel.setVehicle.execute,
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          inset,
          AppSpacing.sm,
          inset,
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        // A filter change clears any chart selection (§11.5).
        sliver: ChartSelectionReset(
          resetKey: filter,
          child: SliverList.separated(
            itemCount: rows.length,
            itemBuilder: (context, index) => rows[index].build(gap),
            separatorBuilder: (context, index) => SizedBox(height: gap),
          ),
        ),
      ),
    ];
  }

  /// The groups and their sections in the §11.2 order, paired as in the
  /// two-column layout (§11.3).
  List<_Block> _blocks(
    BuildContext context,
    Report report, {
    required bool wideSingle,
  }) {
    final l10n = context.l10n;
    final allVehicles = viewModel.filter.vehicleId == null;
    final spend = report.spend;
    final noData = spend.refuelCount == 0 && spend.serviceCount == 0;
    final reminders = RemindersSummarySection(
      section: report.reminders,
      allVehicles: allVehicles,
      onSeeReminders: () => context.go(Routes.serviceReminders),
    );
    final lastServices = LastServiceSection(
      section: report.lastServices,
      allVehicles: allVehicles,
    );
    if (noData) {
      return [
        _Heading(l10n.reportsGroupSpending),
        _Pair(SpendSection(spend: spend), _NoDataNotice(viewModel: viewModel)),
        _Heading(l10n.reportsGroupMaintenance),
        _Full(reminders),
        _Full(lastServices),
      ];
    }
    return [
      _Heading(l10n.reportsGroupSpending),
      _Pair(
        SpendSection(spend: spend),
        SpendTrendSection(trend: report.spendTrend),
      ),
      _Pair(
        CostPerKmSection(costPerKm: report.costPerKm, allVehicles: allVehicles),
        BiggestExpensesSection(
          expenses: report.biggestExpenses,
          wide: wideSingle,
        ),
      ),
      _Heading(l10n.reportsGroupFuelDistance),
      _Pair(
        KmSection(section: report.km, allVehicles: allVehicles),
        RefuelHabitsSection(
          section: report.refuelHabits,
          allVehicles: allVehicles,
        ),
      ),
      _Pair(
        ConsumptionSection(
          section: report.consumption,
          buckets: report.buckets,
        ),
        FuelPriceSection(section: report.fuelPrice, buckets: report.buckets),
      ),
      _Heading(l10n.reportsGroupMaintenance),
      _Full(reminders),
      _Pair(
        ServiceTypeSpendSection(section: report.serviceTypes),
        lastServices,
      ),
    ];
  }
}

/// One row of the section layout.
sealed class _Block {
  const _Block();

  /// The block as single-column rows.
  List<_Block> get singles => [this];

  /// The row's widget; [gap] is the space between two columns.
  Widget build(double gap);
}

/// A group heading, spanning both columns.
final class _Heading extends _Block {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(double gap) => ReportGroupHeading(text);
}

/// A section spanning both columns.
final class _Full extends _Block {
  const _Full(this.child);

  final Widget child;

  @override
  Widget build(double gap) => child;
}

/// Two sections side by side, top-aligned, each as tall as its content.
final class _Pair extends _Block {
  const _Pair(this.start, this.end);

  final Widget start;
  final Widget end;

  @override
  List<_Block> get singles => [_Full(start), _Full(end)];

  @override
  Widget build(double gap) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: start),
      SizedBox(width: gap),
      Expanded(child: end),
    ],
  );
}

/// The card shown instead of the period-scoped sections when the period
/// holds no refuel and no service in scope (§11.7): the message, the
/// range · scope, and "Mostra tutto il periodo" unless already All time.
class _NoDataNotice extends StatelessWidget {
  const _NoDataNotice({required this.viewModel});

  final ReportsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.colorScheme.onSurfaceVariant;
    final filter = viewModel.filter;
    final vehicleId = filter.vehicleId;
    final vehicle = vehicleId == null
        ? null
        : viewModel.vehicles.where((v) => v.id == vehicleId).firstOrNull;
    final scope = vehicle == null
        ? l10n.reminderFilterAllVehicles
        : vehicleLabel(l10n, vehicle, withPlate: false);
    final range = periodRangeLabel(
      l10n,
      context.formatters,
      viewModel.displayedBounds,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ReportIcons.info, color: muted),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.reportsNoDataInPeriod,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '$range · $scope',
                    style: AppTextStyles.tabular(theme.textTheme.bodySmall!)
                        .copyWith(color: muted),
                  ),
                  if (filter.period is! AllTimePeriod) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () =>
                          viewModel.setPeriod.execute(ReportPeriod.allTime),
                      child: Text(l10n.reportsShowAllTime),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
