/// The fixed icons of the app chrome, Material Symbols Rounded
/// (`docs/07-design-system.md` §5).
library;

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The fixed icons of the app chrome (`docs/07-design-system.md` §5).
abstract final class AppIcons {
  /// The Vehicles tab and the vehicle avatar glyph.
  static const IconData vehicles = Symbols.directions_car_rounded;

  /// The Refuels tab.
  static const IconData refuels = Symbols.local_gas_station_rounded;

  /// The Services tab.
  static const IconData services = Symbols.car_repair_rounded;

  /// The Reports tab.
  static const IconData reports = Symbols.monitoring_rounded;

  /// The Settings tab.
  static const IconData settings = Symbols.settings_rounded;

  /// The service types screen.
  static const IconData serviceTypes = Symbols.category_rounded;

  /// The reminders screen.
  static const IconData reminders = Symbols.event_repeat_rounded;

  /// Add a record.
  static const IconData add = Symbols.add_rounded;

  /// Edit a record.
  static const IconData edit = Symbols.edit_rounded;

  /// Delete a record.
  static const IconData delete = Symbols.delete_rounded;

  /// The overflow menu.
  static const IconData more = Symbols.more_vert_rounded;

  /// The date field's picker button.
  static const IconData date = Symbols.calendar_month_rounded;

  /// A record's place.
  static const IconData place = Symbols.place_rounded;

  /// A record's notes.
  static const IconData notes = Symbols.sticky_note_2_rounded;

  /// An odometer reading.
  static const IconData odometer = Symbols.speed_rounded;

  /// The tank level gauge.
  static const IconData tank = Symbols.local_gas_station_rounded;

  /// Status: OK (reminder in order, step succeeded).
  static const IconData statusOk = Symbols.check_circle_rounded;

  /// Status: due soon.
  static const IconData statusDueSoon = Symbols.schedule_rounded;

  /// Status: overdue.
  static const IconData statusOverdue = Symbols.error_rounded;

  /// Status: error (step failed).
  static const IconData statusError = Symbols.error_rounded;

  /// Back up data.
  static const IconData backup = Symbols.backup_rounded;

  /// Restore data.
  static const IconData restore = Symbols.restore_rounded;

  /// Test the backup server connection.
  static const IconData testConnection = Symbols.cloud_done_rounded;

  /// Reload.
  static const IconData reload = Symbols.refresh_rounded;

  /// A destructive, irreversible action (the demo-data reset dialog).
  static const IconData warning = Symbols.warning_rounded;

  /// Closes a full-screen form without saving (Annulla).
  static const IconData close = Symbols.close_rounded;

  /// Clears the value of an optional field (the purchase date).
  static const IconData clear = Symbols.cancel_rounded;

  /// The check mark on the selected colour swatch.
  static const IconData check = Symbols.check_rounded;

  /// The leading glyph of a search field (the icon picker's search).
  static const IconData search = Symbols.search_rounded;
}
