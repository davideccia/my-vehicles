import 'package:material_ui/material_ui.dart';

import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';

/// The five top-level destinations, in tab order (`docs/04-ui.md` §1.1).
///
/// The order matches the branches of the router's `StatefulShellRoute`:
/// `AppDestination.values[i]` is branch `i`.
enum AppDestination {
  /// Veicoli.
  vehicles(AppIcons.vehicles),

  /// Rifornimenti.
  refuels(AppIcons.refuels),

  /// Manutenzioni (with the Tipologie and Promemoria sub-screens).
  services(AppIcons.services),

  /// Report.
  reports(AppIcons.reports),

  /// Impostazioni.
  settings(AppIcons.settings);

  const AppDestination(this.icon);

  /// The glyph; the theme draws it with fill 0 unselected and fill 1
  /// selected (`docs/07-design-system.md` §7).
  final IconData icon;

  /// The localized label in the navigation bar and rail, always visible
  /// (it names the item for screen readers, so the icon is decorative).
  ///
  /// Services and Settings use short nav-only strings ("Interventi",
  /// "Opzioni") that fit the bar's slot on a phone; their screen titles
  /// keep the long ones (`docs/07-design-system.md` §10.14).
  String label(AppLocalizations l10n) => switch (this) {
    vehicles => l10n.navVehicles,
    refuels => l10n.navRefuels,
    services => l10n.navBarServices,
    reports => l10n.navReports,
    settings => l10n.navBarSettings,
  };
}
