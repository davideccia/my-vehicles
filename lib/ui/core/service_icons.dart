/// The service-type icon registry.
///
/// All icons are Material Symbols Rounded (`docs/07-design-system.md` §5).
/// They are `const` constants so release builds can tree-shake the icon
/// font; never build an [IconData] from a code point at runtime.
library;

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The icon key a service type gets by default, and the icon shown for an
/// unknown key.
const String defaultServiceIconKey = 'build';

/// Every icon a service type can have, keyed by the snake_case name stored
/// in `vehicle_service_types.icon` (and in backups), in picker order.
///
/// Same keys and order as the Kotlin app's `IconRegistry.kt`: the first
/// entry is the default, and the order is the icon picker's grid order.
/// Never rename or remove a key: stored data refers to it.
const Map<String, IconData> serviceIcons = {
  // Original 14 icons, kept first for backward compatibility.
  'build': Symbols.build_rounded,
  'handyman': Symbols.handyman_rounded,
  'engineering': Symbols.engineering_rounded,
  'tire_repair': Symbols.tire_repair_rounded,
  'local_car_wash': Symbols.local_car_wash_rounded,
  'local_gas_station': Symbols.local_gas_station_rounded,
  'battery_full': Symbols.battery_full_rounded,
  'electric_bolt': Symbols.electric_bolt_rounded,
  'ac_unit': Symbols.ac_unit_rounded,
  'directions_car': Symbols.directions_car_rounded,
  'schedule': Symbols.schedule_rounded,
  'settings': Symbols.settings_rounded,
  'check_circle': Symbols.check_circle_rounded,
  'warning': Symbols.warning_rounded,
  // Tools and repair.
  'construction': Symbols.construction_rounded,
  'hardware': Symbols.hardware_rounded,
  'plumbing': Symbols.plumbing_rounded,
  'electrical_services': Symbols.electrical_services_rounded,
  'car_repair': Symbols.car_repair_rounded,
  // Vehicle and transport.
  'car_crash': Symbols.car_crash_rounded,
  'no_crash': Symbols.no_crash_rounded,
  'two_wheeler': Symbols.two_wheeler_rounded,
  'airport_shuttle': Symbols.airport_shuttle_rounded,
  'directions_bus': Symbols.directions_bus_rounded,
  'local_shipping': Symbols.local_shipping_rounded,
  'speed': Symbols.speed_rounded,
  'ev_station': Symbols.ev_station_rounded,
  // Electrical and battery.
  'battery_charging_full': Symbols.battery_charging_full_rounded,
  'power': Symbols.power_rounded,
  'flash_on': Symbols.flash_on_rounded,
  // Climate and fluids.
  'water_drop': Symbols.water_drop_rounded,
  'thermostat': Symbols.thermostat_rounded,
  'opacity': Symbols.opacity_rounded,
  // Scheduling and admin.
  'event': Symbols.event_rounded,
  'calendar_today': Symbols.calendar_today_rounded,
  'history': Symbols.history_rounded,
  'assignment': Symbols.assignment_rounded,
  'receipt_long': Symbols.receipt_long_rounded,
  'receipt': Symbols.receipt_rounded,
  'content_paste': Symbols.content_paste_rounded,
  'featured_play_list': Symbols.featured_play_list_rounded,
  'verified': Symbols.verified_rounded,
  'info': Symbols.info_rounded,
  'priority_high': Symbols.priority_high_rounded,
  'report_problem': Symbols.report_problem_rounded,
  'error': Symbols.error_rounded,
  'autorenew': Symbols.autorenew_rounded,
  // Safety and health.
  'security': Symbols.security_rounded,
  'shield': Symbols.shield_rounded,
  'health_and_safety': Symbols.health_and_safety_rounded,
  'emergency': Symbols.emergency_rounded,
  'monitor_heart': Symbols.monitor_heart_rounded,
  'medication': Symbols.medication_rounded,
  // Finance.
  'payments': Symbols.payments_rounded,
  'attach_money': Symbols.attach_money_rounded,
  'price_check': Symbols.price_check_rounded,
  'local_offer': Symbols.local_offer_rounded,
  'account_balance': Symbols.account_balance_rounded,
  // Misc maintenance.
  'cleaning_services': Symbols.cleaning_services_rounded,
  'recycling': Symbols.recycling_rounded,
  'loop': Symbols.loop_rounded,
  'refresh': Symbols.refresh_rounded,
};

/// The service-type icon keys in picker order.
final List<String> serviceIconKeys = List.unmodifiable(serviceIcons.keys);

/// The icon for a stored service-type icon [key], or the `build` icon when
/// [key] is null or unknown (e.g. a corrupt backup).
IconData serviceIconForKey(String? key) =>
    serviceIcons[key] ?? serviceIcons[defaultServiceIconKey]!;
