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
import '../../core/widgets/delete_confirmation_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/overdue_banner.dart';
import '../../core/widgets/primary_action.dart';
import '../../core/widgets/vehicle_filter_chips.dart';
import '../../services/views/list_layout.dart';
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
/// action.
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

  /// The list length at the last [RemindersViewModel.loadMore] request, so
  /// each page is asked for once.
  int? _loadMoreRequestedAt;

  Future<void> _openForm([VehicleServiceReminder? reminder]) =>
      showReminderForm(
        context,
        vehicles: _vm.allVehicles,
        serviceTypes: _vm.serviceTypes,
        reminder: reminder,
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
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.errorUnknown)));
  }

  void _requestMore() {
    final length = _vm.reminders.length;
    if (_loadMoreRequestedAt == length) return;
    _loadMoreRequestedAt = length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _vm.loadMore();
    });
  }

  bool get _showsEmptyAction =>
      !_vm.loading &&
      _vm.error == null &&
      _vm.reminders.isEmpty &&
      _vm.vehicleFilter == null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final layout = ListLayout.of(context);
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => Scaffold(
        floatingActionButton: PrimaryActionFab(
          icon: AppIcons.add,
          label: l10n.actionAddServiceReminder,
          onPressed: _openForm,
          visible: !_showsEmptyAction,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final inset = layout.insetFor(constraints.maxWidth);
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
                        onSelected: (id) {
                          _loadMoreRequestedAt = null;
                          _vm.setVehicleFilter(id);
                        },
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
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(child: state),
          ),
        ),
      ];
    }
    final reminders = _vm.reminders;
    final vehicles = {for (final v in _vm.allVehicles) v.id: v};
    final types = {for (final t in _vm.serviceTypes) t.id: t};
    final hasMore = _vm.hasMore;
    return [
      if (_vm.anyOverdue)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(inset, AppSpacing.sm, inset, 0),
          sliver: const SliverToBoxAdapter(child: OverdueBanner()),
        ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          inset,
          AppSpacing.md,
          inset,
          MediaQuery.paddingOf(context).bottom + AppSpacing.fabClearance,
        ),
        sliver: SliverList.separated(
          itemCount: reminders.length + (hasMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            if (index == reminders.length) {
              _requestMore();
              return const LoadingState.footer();
            }
            return _card(reminders[index], vehicles, types);
          },
        ),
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
