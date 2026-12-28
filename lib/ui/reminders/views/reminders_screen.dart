import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle_service_reminder.dart';
import '../../../routing/routes.dart';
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
import '../../core/widgets/overdue_banner.dart';
import '../../core/widgets/primary_action.dart';
import '../../core/widgets/snack_bars.dart';
import '../../core/widgets/vehicle_filter_chips.dart';
import '../view_models/reminders_view_model.dart';
import 'reminder_card.dart';
import 'reminder_form.dart';

/// The Promemoria sub-screen of the Manutenzioni tab (`docs/04-ui.md`
/// §2.5, `docs/07-design-system.md` §6.1, §6.4).
///
/// Small app bar with back; vehicle filter chips (its own filter, not the
/// services one); the overdue banner when a listed reminder is overdue;
/// the reminders a page at a time, loading the next page when the list end
/// is reached. The FAB is hidden while the empty state carries the add
/// action. A new reminder starts on the filtered vehicle. With no vehicle
/// the list offers to add one (`07` §6.7); with no service type it points
/// to Tipologie, since a reminder needs both.
class RemindersScreen extends StatefulWidget {
  /// Creates the Promemoria screen driven by [viewModel].
  const RemindersScreen({required this.viewModel, super.key});

  /// The screen's state and commands.
  final RemindersViewModel viewModel;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  RemindersViewModel get _vm => widget.viewModel;

  /// Opens the add form, or the Tipologie screen while no service type
  /// exists (the form could not be submitted without one).
  Future<void> _add() async {
    if (_vm.serviceTypes.isEmpty) return _openServiceTypes();
    await _openForm();
  }

  Future<void> _openForm([VehicleServiceReminder? reminder]) =>
      showReminderForm(
        context,
        vehicles: _vm.allVehicles,
        serviceTypes: _vm.serviceTypes,
        reminder: reminder,
        vehicleId: _vm.vehicleFilter,
        onSubmit: reminder == null ? _vm.add.run : _vm.edit.run,
      );

  void _openServiceTypes() => context.go(Routes.serviceTypes);

  Future<void> _delete(VehicleServiceReminder reminder) async {
    if (await showDeleteConfirmationDialog(context) != true) return;
    await _vm.delete.execute(reminder.id);
    if (!mounted || _vm.delete.result is! Error) return;
    showMessageSnackBar(context, context.l10n.errorUnknown);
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
            label: l10n.actionAddServiceReminder,
            onPressed: _add,
            visible: state.showsFab,
          ),
          body: ContentInset(
            builder: (context, inset) {
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    pinned: true,
                    leading: IconButton(
                      icon: const BackButtonIcon(),
                      tooltip: l10n.cdBack,
                      onPressed: context.pop,
                    ),
                    title: Semantics(
                      header: true,
                      child: Text(l10n.navServiceReminders),
                    ),
                  ),
                  if (_vm.allVehicles.isNotEmpty)
                    SliverPadding(
                      padding: EdgeInsets.only(
                        left: inset - AppSpacing.lg,
                        right: inset - AppSpacing.lg,
                        bottom: AppSpacing.sm,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: VehicleFilterChips(
                          vehicles: _vm.allVehicles,
                          selectedVehicleId: _vm.vehicleFilter,
                          onSelected: _vm.setVehicleFilter,
                        ),
                      ),
                    ),
                  ..._content(context, state, inset),
                ],
              );
            },
          ),
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, _ListState state, double inset) {
    final l10n = context.l10n;
    final Widget? empty = switch (state) {
      _ListState.error => ErrorState(
        message: l10n.serviceRemindersLoadingError,
      ),
      _ListState.loading => const LoadingState(),
      _ListState.noVehicles => EmptyState(
        icon: AppIcons.vehicles,
        illustration: const BrandSymbol(size: 88),
        message: l10n.vehiclesEmpty,
        actionLabel: l10n.actionAddVehicle,
        onAction: () => context.go(Routes.vehicles),
        primaryAction: true,
      ),
      _ListState.noServiceTypes => EmptyState(
        icon: AppIcons.serviceTypes,
        message: l10n.serviceTypesEmpty,
        actionLabel: l10n.actionAddServiceType,
        onAction: _openServiceTypes,
      ),
      _ListState.empty => EmptyState(
        icon: AppIcons.reminders,
        message: l10n.serviceRemindersEmpty,
        actionLabel: l10n.actionAddServiceReminder,
        onAction: _openForm,
      ),
      _ListState.filteredEmpty => EmptyState(
        icon: AppIcons.reminders,
        message: l10n.serviceRemindersEmpty,
      ),
      _ListState.list => null,
    };
    if (empty != null) return [StateSliver(child: empty)];
    final reminders = _vm.reminders;
    return [
      if (_vm.anyOverdue)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(inset, AppSpacing.sm, inset, 0),
          sliver: const SliverToBoxAdapter(child: OverdueBanner()),
        ),
      PagedSliverList(
        padding: EdgeInsets.fromLTRB(
          inset,
          AppSpacing.md,
          inset,
          ContentLayout.of(context).listBottom(context),
        ),
        itemCount: reminders.length,
        hasMore: _vm.hasMore,
        onLoadMore: _vm.loadMore,
        itemBuilder: (context, index) => _card(reminders[index]),
      ),
    ];
  }

  Widget _card(VehicleServiceReminder reminder) => ReminderCard(
    key: ValueKey(reminder.id),
    reminder: reminder,
    progress: _vm.progressFor(reminder),
    vehicle: _vm.vehicleById[reminder.vehicleId],
    serviceType: _vm.typeById[reminder.vehicleServiceTypeId],
    lastServiceDate: _vm.lastServiceFor(reminder)?.lastDate,
    onEdit: () => _openForm(reminder),
    onDelete: () => _delete(reminder),
  );
}

/// What the screen shows under the filter.
enum _ListState {
  error,
  loading,

  /// No vehicle exists: a reminder needs one, so offer to add a vehicle.
  noVehicles,

  /// No reminder and no service type: a reminder needs a type, so point to
  /// Tipologie.
  noServiceTypes,

  /// No reminder at all.
  empty,

  /// The filtered vehicle has no reminders (no add button: the FAB stays).
  filteredEmpty,
  list;

  static _ListState of(RemindersViewModel vm) {
    if (vm.error != null) return error;
    if (vm.loading || vm.vehiclesLoading || vm.serviceTypesLoading) {
      return loading;
    }
    if (vm.allVehicles.isEmpty) return noVehicles;
    if (vm.reminders.isNotEmpty) return list;
    if (vm.vehicleFilter != null) return filteredEmpty;
    return vm.serviceTypes.isEmpty ? noServiceTypes : empty;
  }

  /// The empty states carry their action themselves (`07` §6.5).
  bool get showsFab => this == list || this == filteredEmpty;
}
