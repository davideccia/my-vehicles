import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/delete_service_type_error.dart';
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
import '../../core/widgets/primary_action.dart';
import '../../core/widgets/record_card.dart';
import '../../core/widgets/service_type_icon_tile.dart';
import '../../core/widgets/snack_bars.dart';
import '../view_models/service_types_view_model.dart';
import 'service_type_form.dart';

/// The Tipologie sub-screen of the Manutenzioni tab (`docs/04-ui.md` §2.4,
/// `docs/07-design-system.md` §6.1, §6.2).
///
/// Small pinned app bar with back; every service type (not paged) as a
/// compact card with its icon tile and name. Deleting a type that services
/// or reminders still use fails (roadmap D4(2)) and shows the reason in a
/// snackbar.
class ServiceTypesScreen extends StatelessWidget {
  /// Creates the Tipologie screen driven by [viewModel].
  const ServiceTypesScreen({required this.viewModel, super.key});

  /// The screen's state and commands.
  final ServiceTypesViewModel viewModel;

  Future<void> _openForm(
    BuildContext context, [
    VehicleServiceType? serviceType,
  ]) => showServiceTypeForm(
    context,
    serviceType: serviceType,
    onSubmit: serviceType == null
        ? (value) => _run(viewModel.add, value)
        : (value) => _run(viewModel.edit, value),
  );

  Future<Result<void>> _run<T>(
    Command1<T, VehicleServiceType> command,
    VehicleServiceType value,
  ) async {
    await command.execute(value);
    return command.result!;
  }

  Future<void> _delete(
    BuildContext context,
    VehicleServiceType serviceType,
  ) async {
    if (await showDeleteConfirmationDialog(context) != true) return;
    await viewModel.delete.execute(serviceType.id);
    if (!context.mounted) return;
    if (viewModel.delete.result case Error(:final error)) {
      final l10n = context.l10n;
      final message = switch (error) {
        ServiceTypeHasServicesError() => l10n.errorServiceTypeHasServices,
        ServiceTypeHasServiceRemindersError() =>
          l10n.errorServiceTypeHasServiceReminders,
        _ => l10n.errorUnknown,
      };
      showMessageSnackBar(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final layout = ContentLayout.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final types = viewModel.serviceTypes;
        final isEmpty =
            !viewModel.loading && viewModel.error == null && types.isEmpty;
        return Scaffold(
          floatingActionButton: PrimaryActionFab(
            icon: AppIcons.add,
            label: l10n.actionAddServiceType,
            onPressed: () => _openForm(context),
            visible: !isEmpty,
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
                      child: Text(l10n.navServiceTypes),
                    ),
                  ),
                  if (types.isEmpty)
                    StateSliver(
                      child: viewModel.error != null
                          ? ErrorState(message: l10n.errorUnknown)
                          : viewModel.loading
                          ? const LoadingState()
                          : EmptyState(
                              icon: AppIcons.serviceTypes,
                              message: l10n.serviceTypesEmpty,
                              actionLabel: l10n.actionAddServiceType,
                              onAction: () => _openForm(context),
                            ),
                    )
                  else
                    PagedSliverList(
                      padding: EdgeInsets.fromLTRB(
                        inset,
                        AppSpacing.sm,
                        inset,
                        layout.listBottom(context),
                      ),
                      spacing: AppSpacing.sm,
                      itemCount: types.length,
                      itemBuilder: (context, index) {
                        final type = types[index];
                        return RecordCard(
                          key: ValueKey(type.id),
                          leading: ServiceTypeIconTile(iconKey: type.icon),
                          title: Text(type.label),
                          editLabel: l10n.cdEditServiceType,
                          deleteLabel: l10n.cdDeleteServiceType,
                          onEdit: () => _openForm(context, type),
                          onDelete: () => _delete(context, type),
                        );
                      },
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
