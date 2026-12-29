import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:my_vehicles/ui/core/service_icons.dart';

/// The stored icon keys, in picker order: stored data depends on them.
const _storedKeys = [
  'build', 'handyman', 'engineering', 'tire_repair', 'local_car_wash', //
  'local_gas_station', 'battery_full', 'electric_bolt', 'ac_unit',
  'directions_car', 'schedule', 'settings', 'check_circle', 'warning',
  'construction', 'hardware', 'plumbing', 'electrical_services', 'car_repair',
  'car_crash', 'no_crash', 'two_wheeler', 'airport_shuttle', 'directions_bus',
  'local_shipping', 'speed', 'ev_station',
  'battery_charging_full', 'power', 'flash_on',
  'water_drop', 'thermostat', 'opacity',
  'event', 'calendar_today', 'history', 'assignment', 'receipt_long',
  'receipt', 'content_paste', 'featured_play_list', 'verified', 'info',
  'priority_high', 'report_problem', 'error', 'autorenew',
  'security', 'shield', 'health_and_safety', 'emergency', 'monitor_heart',
  'medication',
  'payments', 'attach_money', 'price_check', 'local_offer', 'account_balance',
  'cleaning_services', 'recycling', 'loop', 'refresh',
];

void main() {
  group('serviceIcons', () {
    test('holds exactly 62 unique keys', () {
      expect(serviceIconKeys, hasLength(62));
      expect(serviceIconKeys.toSet(), hasLength(62));
    });

    test('keeps the stored key order', () {
      expect(serviceIconKeys, _storedKeys);
    });

    test('starts with the default key build', () {
      expect(serviceIconKeys.first, 'build');
      expect(defaultServiceIconKey, 'build');
    });

    test('maps every key to a Material Symbols Rounded icon', () {
      for (final key in serviceIconKeys) {
        final icon = serviceIconForKey(key);
        expect(icon.fontFamily, 'MaterialSymbolsRounded', reason: key);
      }
    });

    test('shares a glyph only between the known Material Symbols aliases', () {
      final keysByCodePoint = <int, List<String>>{};
      serviceIcons.forEach((key, icon) {
        (keysByCodePoint[icon.codePoint] ??= []).add(key);
      });
      final shared = keysByCodePoint.values.where((keys) => keys.length > 1);
      // In Material Symbols these names are aliases of one glyph.
      expect(shared, [
        ['warning', 'report_problem'],
        ['autorenew', 'loop'],
      ]);
    });

    test('spot-checks a few key to icon pairs', () {
      expect(serviceIconForKey('build'), Symbols.build_rounded);
      expect(serviceIconForKey('tire_repair'), Symbols.tire_repair_rounded);
      expect(serviceIconForKey('refresh'), Symbols.refresh_rounded);
    });

    test('the key list cannot be modified', () {
      expect(() => serviceIconKeys.add('x'), throwsUnsupportedError);
    });
  });

  group('serviceIconForKey', () {
    test('falls back to build for an unknown key', () {
      expect(serviceIconForKey('rocket_launch'), Symbols.build_rounded);
      expect(serviceIconForKey(''), Symbols.build_rounded);
      expect(serviceIconForKey('BUILD_'), Symbols.build_rounded);
    });

    test('falls back to build for null', () {
      expect(serviceIconForKey(null), Symbols.build_rounded);
    });
  });
}
