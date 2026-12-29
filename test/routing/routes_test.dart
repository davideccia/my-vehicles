import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/routing/routes.dart';

void main() {
  group('serviceRemindersFor', () {
    test('puts the vehicle id in the query', () {
      expect(
        Routes.serviceRemindersFor('a-b'),
        '/services/reminders?vehicle=a-b',
      );
    });

    test('encodes the id', () {
      final location = Routes.serviceRemindersFor('a b&c');
      expect(
        Uri.parse(location).queryParameters[Routes.vehicleParameter],
        'a b&c',
      );
    });
  });

  group('parseServiceReminders', () {
    test('accepts the reminders location with or without a vehicle', () {
      expect(
        Routes.parseServiceReminders(Routes.serviceReminders),
        Routes.serviceReminders,
      );
      final withVehicle = Routes.serviceRemindersFor('id 1');
      expect(Routes.parseServiceReminders(withVehicle), withVehicle);
    });

    for (final location in [
      '',
      'not a location',
      Routes.services,
      Routes.settings,
      '${Routes.serviceReminders}/x',
      '${Routes.serviceReminders}?other=1',
      '${Routes.serviceReminders}?vehicle=a&other=1',
      '${Routes.serviceReminders}?vehicle=',
      '${Routes.serviceReminders}?vehicle=a&vehicle=b',
      '${Routes.serviceReminders}#top',
      'https://example.com${Routes.serviceReminders}',
      '//example.com${Routes.serviceReminders}',
      'myapp:${Routes.serviceReminders}',
    ]) {
      test('rejects "$location"', () {
        expect(Routes.parseServiceReminders(location), isNull);
      });
    }
  });
}
