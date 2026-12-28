import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_color_palette.dart';
import 'package:my_vehicles/l10n/app_localizations_en.dart';
import 'package:my_vehicles/l10n/app_localizations_it.dart';
import 'package:my_vehicles/ui/core/vehicle_colors.dart';

void main() {
  group('parseVehicleColor', () {
    test('parses #RRGGBB as an opaque colour', () {
      expect(parseVehicleColor('#FF0000'), const Color(0xFFFF0000));
      expect(parseVehicleColor('#4CAF50'), const Color(0xFF4CAF50));
    });

    test('ignores letter case', () {
      expect(parseVehicleColor('#a52a2a'), const Color(0xFFA52A2A));
    });

    test('parses #AARRGGBB like Android parseColor', () {
      expect(parseVehicleColor('#80FF0000'), const Color(0x80FF0000));
    });

    test('falls back to #4CAF50 on null or malformed input', () {
      for (final bad in [
        null,
        '',
        '#',
        'FF0000',
        '#FF00',
        '#FF00000',
        '#GG0000',
        ' #FF0000',
        'red',
      ]) {
        expect(parseVehicleColor(bad), vehicleColorFallback, reason: '$bad');
      }
      expect(vehicleColorFallback, parseVehicleColor(Vehicle.defaultColor));
    });

    test('uses the given fallback', () {
      const fallback = Color(0xFF123456);
      expect(parseVehicleColor('nope', fallback: fallback), fallback);
    });

    test('parses every palette swatch', () {
      for (final hex in kVehicleColorPalette) {
        expect(vehicleColorToHex(parseVehicleColor(hex)), hex);
      }
    });
  });

  group('vehicleColorToHex', () {
    test('formats upper-case #RRGGBB and drops alpha', () {
      expect(vehicleColorToHex(const Color(0xFF0000FF)), '#0000FF');
      expect(vehicleColorToHex(const Color(0x80a52a2a)), '#A52A2A');
      expect(vehicleColorToHex(const Color(0xFF000000)), '#000000');
    });
  });

  group('contentColorForVehicleColor', () {
    Color on(String hex) => contentColorForVehicleColor(parseVehicleColor(hex));

    test('is black on light colours', () {
      expect(on('#FFFFFF'), Colors.black);
      expect(on('#FFFF00'), Colors.black);
      expect(on('#FFC0CB'), Colors.black);
    });

    test('is white on dark colours', () {
      expect(on('#800080'), Colors.white);
      expect(on('#0000FF'), Colors.white);
      expect(on('#FF0000'), Colors.white);
      expect(on('#008000'), Colors.white);
      expect(on('#A52A2A'), Colors.white);
    });
  });

  group('vehicleColorName', () {
    final it = AppLocalizationsIt();
    final en = AppLocalizationsEn();

    test('names every palette swatch in palette order', () {
      expect(kVehicleColorPalette.map((h) => vehicleColorName(it, h)), [
        'Bianco',
        'Rosso',
        'Blu',
        'Verde',
        'Giallo',
        'Marrone',
        'Arancione',
        'Rosa',
        'Viola',
      ]);
      expect(vehicleColorName(en, '#FFFFFF'), 'White');
      expect(vehicleColorName(en, '#800080'), 'Purple');
    });

    test('ignores case and returns null for other colours', () {
      expect(vehicleColorName(en, '#ffff00'), 'Yellow');
      expect(vehicleColorName(en, '#4CAF50'), isNull);
      expect(vehicleColorName(en, 'garbage'), isNull);
    });
  });

  group('vehicleLabel', () {
    const vehicle = Vehicle(
      id: 'v1',
      plateNumber: 'AB123CD',
      brand: 'Fiat',
      model: 'Panda',
      year: 2020,
      fuelType: FuelType.petrol,
      fuelUnit: FuelUnit.liters,
    );
    final it = AppLocalizationsIt();

    test('includes the plate by default', () {
      expect(vehicleLabel(it, vehicle), 'Fiat Panda (AB123CD)');
    });

    test('omits the plate when asked', () {
      expect(vehicleLabel(it, vehicle, withPlate: false), 'Fiat Panda');
    });
  });
}
