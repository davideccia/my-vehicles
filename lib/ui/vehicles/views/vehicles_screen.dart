import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/formatters.dart';
import '../../../domain/models/vehicle.dart';
import '../../../utils/result.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/view_models/paged_list.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/delete_confirmation_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/primary_action.dart';
import '../view_models/vehicles_view_model.dart';
import 'vehicle_card.dart';
import 'vehicle_error_message.dart';
import 'vehicle_form.dart';

/// The Veicoli tab (`docs/04-ui.md` §2.1, `docs/07-design-system.md` §6.2,
/// §6.7, §7).
///
/// A paged list of [VehicleCard]s: a single column on compact windows
/// (margin 16), centred at most [mediumMaxWidth] wide on medium ones
/// (margin 24), a grid of cards at most [gridMaxCardWidth] wide from
/// [AppBreakpoints.expanded] (gutters 32 from [AppBreakpoints.large]).
/// The next page loads when the list is scrolled near its end.
///
/// Add and edit open the vehicle form, which saves through
/// [VehiclesViewModel.save] while open: a duplicate plate shows under the
/// plate field, other failures in the form's banner. Delete asks for
/// confirmation; a refused delete shows its reason in a snackbar. The
/// screen has its own [ScaffoldMessenger], so snackbars float in its
/// [Scaffold] and the FAB moves up with them.
class VehiclesScreen extends StatefulWidget {
  /// Creates the Veicoli screen driven by [viewModel].
  const VehiclesScreen({required this.viewModel, super.key});

  /// The screen's state and commands.
  final VehiclesViewModel viewModel;

  /// The list's maximum width on medium windows.
  static const double mediumMaxWidth = 640;

  /// The grid's maximum card width on expanded and wider windows.
  static const double gridMaxCardWidth = 420;

  /// How close to the end of the list (in logical pixels) the next page
  /// starts loading.
  static const double loadMoreThreshold = 600;

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _scrollController = ScrollController();

  /// The vehicle count when the last page was requested: [PagedList]
  /// stays `hasMore` until the page arrives, so this keeps scroll events
  /// from requesting the same page again.
  int? _requestedAt;

  VehiclesViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Loads the next page when the end of the list is near (or already
  /// visible, when a page does not fill the window).
  void _maybeLoadMore() {
    final count = _viewModel.vehicles.length;
    if (!_viewModel.hasMore ||
        _requestedAt == count ||
        !_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    if (position.extentAfter < VehiclesScreen.loadMoreThreshold) {
      _requestedAt = count;
      _viewModel.loadMore();
    }
  }

  Future<void> _openForm([Vehicle? vehicle]) async {
    await showVehicleForm(context, vehicle: vehicle, onSubmit: _save);
  }

  Future<Result<void>> _save(Vehicle vehicle) async {
    await _viewModel.save.execute(vehicle);
    return _viewModel.save.result ??
        Result.error(Exception('A vehicle save is already running'));
  }

  Future<void> _delete(Vehicle vehicle) async {
    final confirmed = await showDeleteConfirmationDialog(context);
    if (confirmed != true || !mounted) return;
    await _viewModel.delete.execute(vehicle.id);
    if (!mounted) return;
    if (_viewModel.delete.result case Error(:final error)) {
      _showError(error);
    }
  }

  void _showError(Object error) {
    final message = vehicleErrorMessage(context.l10n, error);
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ScaffoldMessenger(
      key: _messengerKey,
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final vm = _viewModel;
          final showList =
              !vm.loading && vm.error == null && vm.vehicles.isNotEmpty;
          if (vm.hasMore) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _maybeLoadMore(),
            );
          }
          return Scaffold(
            floatingActionButton: PrimaryActionFab(
              icon: AppIcons.add,
              label: l10n.actionAddVehicle,
              onPressed: _openForm,
              visible: showList,
            ),
            body: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverAppBar.medium(
                  pinned: true,
                  title: Semantics(header: true, child: Text(l10n.navVehicles)),
                ),
                if (vm.loading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: LoadingState(),
                  )
                else if (vm.error != null && vm.vehicles.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(message: l10n.vehiclesLoadingError),
                  )
                else if (vm.vehicles.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: AppIcons.vehicles,
                      message: l10n.vehiclesEmpty,
                      actionLabel: l10n.actionAddVehicle,
                      onAction: _openForm,
                      illustration: const BrandSymbol(size: 88),
                      primaryAction: true,
                    ),
                  )
                else
                  _VehicleList(
                    viewModel: vm,
                    onEdit: _openForm,
                    onDelete: _delete,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The vehicle cards, laid out for the window size class, with the paging
/// footer and room for the FAB and the bottom system inset.
class _VehicleList extends StatelessWidget {
  const _VehicleList({
    required this.viewModel,
    required this.onEdit,
    required this.onDelete,
  });

  final VehiclesViewModel viewModel;
  final ValueChanged<Vehicle> onEdit;
  final ValueChanged<Vehicle> onDelete;

  @override
  Widget build(BuildContext context) {
    final formatters = Formatters(Localizations.localeOf(context).toString());
    final windowWidth = MediaQuery.sizeOf(context).width;
    final compact = windowWidth < AppBreakpoints.medium;
    final grid = windowWidth >= AppBreakpoints.expanded;
    final margin = switch (windowWidth) {
      < AppBreakpoints.medium => AppSpacing.lg,
      < AppBreakpoints.large => AppSpacing.xl,
      _ => AppSpacing.xxl,
    };
    // On compact windows the FAB floats over the list; from medium up it
    // sits in the navigation rail.
    final bottom =
        MediaQuery.paddingOf(context).bottom +
        (compact ? AppSpacing.fabClearance : margin);
    final vehicles = viewModel.vehicles;

    Widget card(Vehicle vehicle) => VehicleCard(
      key: ValueKey(vehicle.id),
      vehicle: vehicle,
      currentOdometer: viewModel.currentOdometerOf(vehicle.id),
      refuelCount: viewModel.refuelCountOf(vehicle.id),
      serviceCount: viewModel.serviceCountOf(vehicle.id),
      formatters: formatters,
      onEdit: () => onEdit(vehicle),
      onDelete: () => onDelete(vehicle),
    );

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final maxWidth = grid ? double.infinity : VehiclesScreen.mediumMaxWidth;
        final side = width - 2 * margin > maxWidth
            ? (width - maxWidth) / 2
            : margin;
        // The column count of a max-420dp grid, from the stock delegate;
        // rows are built by hand so each card keeps its natural height
        // (text scaling) instead of a fixed tile extent.
        final columns = grid ? _gridColumns(constraints, width - 2 * side) : 1;
        final rows = (vehicles.length / columns).ceil();
        final itemCount = rows + (viewModel.hasMore ? 1 : 0);
        return SliverPadding(
          padding: EdgeInsets.fromLTRB(side, AppSpacing.sm, side, bottom),
          sliver: SliverList.separated(
            itemCount: itemCount,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, row) {
              if (row == rows) return const LoadingState.footer();
              if (columns == 1) return card(vehicles[row]);
              final start = row * columns;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  for (var i = start; i < start + columns; i++)
                    Expanded(
                      child: i < vehicles.length
                          ? card(vehicles[i])
                          : const SizedBox.shrink(),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// The column count of the stock max-[VehiclesScreen.gridMaxCardWidth]
/// grid delegate for [width].
int _gridColumns(SliverConstraints constraints, double width) {
  final layout = const SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: VehiclesScreen.gridMaxCardWidth,
    crossAxisSpacing: AppSpacing.md,
  ).getLayout(constraints.copyWith(crossAxisExtent: width));
  return layout is SliverGridRegularTileLayout ? layout.crossAxisCount : 1;
}
