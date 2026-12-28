import '../../../domain/models/delete_vehicle_error.dart';
import '../../../domain/models/save_vehicle_error.dart';
import '../../core/l10n/l10n.dart';

/// The message for a failed vehicle save or delete (`docs/04-ui.md` §2.1):
/// one per `DeleteVehicleError` and `SaveVehicleError`, `errorUnknown` for
/// anything else.
String vehicleErrorMessage(AppLocalizations l10n, Object error) =>
    switch (error) {
      VehicleHasRefuelsError() => l10n.errorVehicleHasRefuels,
      VehicleHasServicesError() => l10n.errorVehicleHasServices,
      VehicleHasServiceRemindersError() => l10n.errorVehicleHasServiceReminders,
      DuplicatePlateError() => l10n.errorVehicleDuplicatePlate,
      _ => l10n.errorUnknown,
    };
