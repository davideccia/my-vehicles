import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_service_reminder.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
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
/// action. A new reminder starts on the filtered vehicle.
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

  Future<void> _openForm([VehicleServiceReminder? reminder]) =>
      showReminderForm(
        context,
        vehicles: _vm.allVehicles,
        serviceTypes: _vm.serviceTypes,
        reminder: reminder,
        vehicleId: _vm.vehicleFilter,
        onSubmit: reminder == null
            ? (value) => _run(_vm.add, value)
            : (value) => _run(_vm.edit, value),
      );

  Future<Result<void>> _run<T>(
    Command1<T, VehicleServiceReminder> command,
    VehicleServiceReminder value,
  ) async {
    await command.execute(value);
    return command.result!;
  }

  Future<void> _delete(VehicleServiceReminder reminder) async {
    if (await showDeleteConfirmationDialog(context) != true) return;
    await _vm.delete.execute(reminder.id);
    if (!mounted || _vm.delete.result is! Error) return;
    showMessageSnackBar(context, context.l10n.errorUnknown);
  }

  bool get _showsEmptyAction =>
      !_vm.loading &&
      _vm.error == null &&
      _vm.reminders.isEmpty &&
      _vm.vehicleFilter == null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => Scaffold(
        floatingActionButton: PrimaryActionFab(
          icon: AppIcons.add,
          label: l10n.actionAddServiceReminder,
          onPressed: _openForm,
          visible: !_showsEmptyAction,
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
                ..._content(context, inset),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, double inset) {
    final l10n = context.l10n;
    if (_vm.reminders.isEmpty) {
      final Widget state;
      if (_vm.error != null) {
        state = ErrorState(message: l10n.serviceRemindersLoadingError);
      } else if (_vm.loading) {
        state = const LoadingState();
      } else {
        state = EmptyState(
          icon: AppIcons.reminders,
          message: l10n.serviceRemindersEmpty,
          actionLabel: _showsEmptyAction ? l10n.actionAddServiceReminder : null,
          onAction: _showsEmptyAction ? _openForm : null,
        );
      }
      return [StateSliver(child: state)];
    }
    final reminders = _vm.reminders;
    final vehicles = {for (final v in _vm.allVehicles) v.id: v};
    final types = {for (final t in _vm.serviceTypes) t.id: t};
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
        itemBuilder: (context, index) =>
            _card(reminders[index], vehicles, types),
      ),
    ];
  }

  Widget _card(
    VehicleServiceReminder reminder,
    Map<String, Vehicle> vehicles,
    Map<String, VehicleServiceType> types,
  ) => ReminderCard(
    key: ValueKey(reminder.id),
    reminder: reminder,
    progress: _vm.progressFor(reminder),
    vehicle: vehicles[reminder.vehicleId],
    serviceType: types[reminder.vehicleServiceTypeId],
    lastServiceDate: _vm.lastServiceFor(reminder)?.lastDate,
    onEdit: () => _openForm(reminder),
    onDelete: () => _delete(reminder),
  );
}
