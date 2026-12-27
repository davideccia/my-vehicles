import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';

void main() {
  const type = VehicleServiceType(
    id: 'st1',
    icon: 'build',
    label: 'Oil Change',
  );

  group('VehicleServiceType', () {
    test('has value equality', () {
      expect(
        type,
        const VehicleServiceType(id: 'st1', icon: 'build', label: 'Oil Change'),
      );
      expect(type, isNot(type.copyWith(label: 'Engine Oil')));
    });

    test('copyWith replaces fields', () {
      final edited = type.copyWith(label: 'Engine Oil', icon: 'engineering');
      expect(edited.label, 'Engine Oil');
      expect(edited.icon, 'engineering');
      expect(edited.id, 'st1');
      expect(type.copyWith(), type);
    });
  });
}
