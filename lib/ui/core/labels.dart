/// Localized display names of domain enums, shared by every feature.
library;

import '../../domain/models/fuel_type.dart';
import 'l10n/l10n.dart';

/// The localized name of [type], e.g. "Benzina".
String fuelTypeLabel(AppLocalizations l10n, FuelType type) => switch (type) {
  FuelType.petrol => l10n.fuelTypePetrol,
  FuelType.diesel => l10n.fuelTypeDiesel,
};
