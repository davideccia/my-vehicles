import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle.dart';
import '../../../utils/result.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/content_layout.dart';
import '../../core/widgets/delete_confirmation_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/list_slivers.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/primary_action.dart';
import '../../core/widgets/snack_bars.dart';
import '../view_models/vehicles_view_model.dart';
import 'vehicle_card.dart';
import 'vehicle_error_message.dart';
import 'vehicle_form.dart';

/// The Veicoli tab (`docs/04-ui.md` §2.1, `docs/07-design-system.md` §6.2,
/// §6.7, §7).
///
/// A paged list of [VehicleCard]s: a single column at the [ContentLayout]
/// width on compact and medium windows, a grid of cards at most
/// [gridMaxCardWidth] wide from [AppBreakpoints.expanded] (within the
/// layout's margins). The next page loads when the paging footer comes
/// into view.
///
/// Add and edit open the vehicle form, which saves through
/// [VehiclesViewModel.save] while open: a duplicate plate shows under the
/// plate field, other failures in the form's banner. Delete asks for
/// confirmation; a refused delete shows its reason in a snackbar.
class VehiclesScreen extends StatefulWidget {
  /// Creates the Veicoli screen driven by [viewModel].
  const VehiclesScreen({required this.viewModel, super.key});

  /// The screen's state and commands.
  final VehiclesViewModel viewModel;

  /// The grid's maximum card width on expanded and wider windows.
  static const double gridMaxCardWidth = 420;

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  VehiclesViewModel get _viewModel => widget.viewModel;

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
    showMessageSnackBar(context, vehicleErrorMessage(context.l10n, error));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final vm = _viewModel;
        final showList =
            !vm.loading && vm.error == null && vm.vehicles.isNotEmpty;
        return Scaffold(
          floatingActionButton: PrimaryActionFab(
            icon: AppIcons.add,
            label: l10n.actionAddVehicle,
            onPressed: _openForm,
            visible: showList,
          ),
          // The list's layout depends only on the width: measured here, not
          // per scroll frame in a SliverLayoutBuilder.
          body: LayoutBuilder(
            builder: (context, constraints) => CustomScrollView(
              slivers: [
                SliverAppBar.medium(
                  pinned: true,
                  title: Semantics(header: true, child: Text(l10n.navVehicles)),
                ),
                if (vm.loading)
                  const StateSliver(child: LoadingState())
                else if (vm.error != null && vm.vehicles.isEmpty)
                  StateSliver(
                    child: ErrorState(message: l10n.vehiclesLoadingError),
                  )
                else if (vm.vehicles.isEmpty)
                  StateSliver(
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
                    width: constraints.maxWidth,
                    onEdit: _openForm,
                    onDelete: _delete,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The vehicle cards, laid out for the window size class, with the paging
/// footer and room for the FAB and the bottom system inset.
class _VehicleList extends StatelessWidget {
  const _VehicleList({
    required this.viewModel,
    required this.width,
    required this.onEdit,
    required this.onDelete,
  });

  final VehiclesViewModel viewModel;
  final double width;
  final ValueChanged<Vehicle> onEdit;
  final ValueChanged<Vehicle> onDelete;

  @override
  Widget build(BuildContext context) {
    final layout = ContentLayout.of(context);
    final grid = layout.expanded;
    final bottom = layout.listBottom(context);
    final vehicles = viewModel.vehicles;

    Widget card(Vehicle vehicle) => VehicleCard(
      key: ValueKey(vehicle.id),
      vehicle: vehicle,
      currentOdometer: viewModel.currentOdometerOf(vehicle.id),
      refuelCount: viewModel.refuelCountOf(vehicle.id),
      serviceCount: viewModel.serviceCountOf(vehicle.id),
      onEdit: () => onEdit(vehicle),
      onDelete: () => onDelete(vehicle),
    );

    // The grid spans the whole width within the margins.
    final side = grid ? layout.margin : layout.insetFor(width);
    // Rows are built by hand so each card keeps its natural height (text
    // scaling) instead of a fixed grid tile extent.
    final columns = grid ? _gridColumns(width - 2 * side) : 1;
    final rows = (vehicles.length / columns).ceil();
    return PagedSliverList(
      padding: EdgeInsets.fromLTRB(side, AppSpacing.sm, side, bottom),
      itemCount: rows,
      hasMore: viewModel.hasMore,
      onLoadMore: viewModel.loadMore,
      itemBuilder: (context, row) {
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
    );
  }
}

/// The column count of a grid of cards at most
/// [VehiclesScreen.gridMaxCardWidth] wide in [width], as
/// `SliverGridDelegateWithMaxCrossAxisExtent` computes it.
int _gridColumns(double width) => math.max(
  1,
  (width / (VehiclesScreen.gridMaxCardWidth + AppSpacing.md)).ceil(),
);
