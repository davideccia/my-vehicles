import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/formatters.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_refuel.dart';
import '../../../routing/routes.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/delete_confirmation_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/primary_action.dart';
import '../../core/widgets/vehicle_filter_chips.dart';
import '../view_models/refuels_view_model.dart';
import 'refuel_card.dart';
import 'refuel_form.dart';

/// The Rifornimenti tab (`docs/04-ui.md` §2.2, `docs/07-design-system.md`
/// §6–7): a vehicle filter over the paged refuel cards, newest first.
///
/// Adding goes through `RefuelsViewModel.add`: the form stays open and shows
/// the error under the odometer when it is below the vehicle's highest
/// reading, and closes on success. Edits save without the odometer check.
/// Delete failures show the generic error in a snackbar.
///
/// The list is centred with the content width of the window class (`07`
/// §7); the next page loads when the paging footer comes into view.
class RefuelsScreen extends StatefulWidget {
  /// Creates the Rifornimenti screen driven by [viewModel].
  const RefuelsScreen({required this.viewModel, super.key});

  /// The screen's state and commands.
  final RefuelsViewModel viewModel;

  /// The room left under the last card for the floating FAB (56dp + its
  /// 16dp margin + 16dp gap) on compact windows.
  static const double fabRoom = 88;

  @override
  State<RefuelsScreen> createState() => _RefuelsScreenState();
}

class _RefuelsScreenState extends State<RefuelsScreen> {
  late Formatters _formatters;

  /// The list length a next page was last requested for, so the footer
  /// asks only once per page.
  int? _loadMoreRequestedAt;

  RefuelsViewModel get _vm => widget.viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _formatters = Formatters(Localizations.localeOf(context).toLanguageTag());
  }

  Future<void> _add() => showRefuelForm(
    context,
    vehicles: _vm.allVehicles,
    onSubmit: (refuel) => _run(_vm.add, refuel),
  );

  Future<void> _edit(VehicleRefuel refuel) => showRefuelForm(
    context,
    vehicles: _vm.allVehicles,
    refuel: refuel,
    onSubmit: (updated) => _run(_vm.edit, updated),
  );

  Future<void> _delete(VehicleRefuel refuel) async {
    if (await showDeleteConfirmationDialog(context) != true) return;
    await _vm.delete.execute(refuel.id);
    if (!mounted || _vm.delete.result is! Error) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.errorUnknown)));
  }

  /// Runs [command] with [refuel] and hands its outcome to the form.
  static Future<Result<void>> _run<T>(
    Command1<T, VehicleRefuel> command,
    VehicleRefuel refuel,
  ) async {
    await command.execute(refuel);
    return switch (command.result) {
      Error(:final error) => Result.error(error),
      _ => const Result.ok(null),
    };
  }

  void _requestMore() {
    final length = _vm.refuels.length;
    if (_loadMoreRequestedAt == length) return;
    _loadMoreRequestedAt = length;
    // Not during build: loading notifies the listeners synchronously.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _vm.loadMore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final state = _ListState.of(_vm);
        return Scaffold(
          floatingActionButton: PrimaryActionFab(
            icon: AppIcons.add,
            label: l10n.actionAddRefuel,
            onPressed: _add,
            visible: state.showsFab,
          ),
          body: _ContentWidth(
            builder: (context, horizontal) => CustomScrollView(
              slivers: [
                SliverAppBar.medium(
                  title: Semantics(header: true, child: Text(l10n.navRefuels)),
                ),
                if (state.showsFilter && _vm.allVehicles.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: horizontal - AppSpacing.lg,
                        end: horizontal - AppSpacing.lg,
                        top: AppSpacing.sm,
                        bottom: AppSpacing.lg,
                      ),
                      child: VehicleFilterChips(
                        vehicles: _vm.allVehicles,
                        selectedVehicleId: _vm.vehicleFilter,
                        onSelected: _vm.setVehicleFilter,
                      ),
                    ),
                  ),
                ..._body(context, state, horizontal),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _body(BuildContext context, _ListState state, double h) {
    final l10n = context.l10n;
    Widget fill(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);
    switch (state) {
      case _ListState.error:
        return [fill(ErrorState(message: l10n.refuelsLoadingError))];
      case _ListState.loading:
        return [fill(const LoadingState())];
      case _ListState.noVehicles:
        return [
          fill(
            EmptyState(
              icon: AppIcons.vehicles,
              illustration: const BrandSymbol(size: 88),
              message: l10n.vehiclesEmpty,
              actionLabel: l10n.actionAddVehicle,
              onAction: () => context.go(Routes.vehicles),
              primaryAction: true,
            ),
          ),
        ];
      case _ListState.empty:
        return [
          fill(
            EmptyState(
              icon: AppIcons.refuels,
              message: l10n.refuelsEmpty,
              actionLabel: l10n.actionAddRefuel,
              onAction: _add,
            ),
          ),
        ];
      case _ListState.filteredEmpty:
        return [
          fill(EmptyState(icon: AppIcons.refuels, message: l10n.refuelsEmpty)),
        ];
      case _ListState.list:
        return [_list(context, h)];
    }
  }

  Widget _list(BuildContext context, double horizontal) {
    final refuels = _vm.refuels;
    final hasMore = _vm.hasMore;
    final vehicles = {for (final v in _vm.allVehicles) v.id: v};
    final labels = VehicleFilterChips.labelsFor(context.l10n, _vm.allVehicles);
    final compact = MediaQuery.sizeOf(context).width < AppBreakpoints.medium;
    final bottom =
        MediaQuery.paddingOf(context).bottom +
        (compact ? RefuelsScreen.fabRoom : AppSpacing.lg);
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, bottom),
      sliver: SliverList.separated(
        itemCount: refuels.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          if (index == refuels.length) {
            _requestMore();
            return const LoadingState.footer();
          }
          final refuel = refuels[index];
          final Vehicle? vehicle = vehicles[refuel.vehicleId];
          return RefuelCard(
            key: ValueKey(refuel.id),
            refuel: refuel,
            vehicle: vehicle,
            vehicleLabel: labels[refuel.vehicleId],
            formatters: _formatters,
            onEdit: () => _edit(refuel),
            onDelete: () => _delete(refuel),
          );
        },
      ),
    );
  }
}

/// What the screen shows under the app bar.
enum _ListState {
  error,
  loading,

  /// No vehicle exists: a refuel needs one, so offer to add a vehicle.
  noVehicles,

  /// No refuel at all.
  empty,

  /// The filtered vehicle has no refuels (no add button: the FAB stays).
  filteredEmpty,
  list;

  static _ListState of(RefuelsViewModel vm) {
    if (vm.error != null || vm.vehiclesError != null) return error;
    if (vm.loading || vm.vehiclesLoading) return loading;
    if (vm.allVehicles.isEmpty) return noVehicles;
    if (vm.refuels.isNotEmpty) return list;
    return vm.vehicleFilter == null ? empty : filteredEmpty;
  }

  /// The empty states carry the add action themselves (`07` §6.5).
  bool get showsFab => this == list || this == filteredEmpty;

  /// The filter is hidden only where it can't filter anything.
  bool get showsFilter => this != noVehicles && this != empty;
}

/// Gives its [builder] the horizontal list padding that centres the content
/// at the width of the window class (`docs/07-design-system.md` §7):
/// margin 16 on compact; 640 max and margin 24 on medium; 720 max on
/// expanded; 840 max and gutters 32 from large.
class _ContentWidth extends StatelessWidget {
  const _ContentWidth({required this.builder});

  final Widget Function(BuildContext context, double horizontal) builder;

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.sizeOf(context).width;
    final (double? maxWidth, double margin) = switch (window) {
      < AppBreakpoints.medium => (null, AppSpacing.lg),
      < AppBreakpoints.expanded => (640, AppSpacing.xl),
      < AppBreakpoints.large => (720, AppSpacing.xl),
      _ => (840, AppSpacing.xxl),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = maxWidth == null
            ? margin
            : math.max(margin, (width - maxWidth) / 2);
        return builder(context, horizontal);
      },
    );
  }
}
