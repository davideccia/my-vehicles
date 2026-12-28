// D4 deviation: Kotlin has no service-type delete guard.
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/delete_service_type_error.dart';
import 'package:my_vehicles/utils/result.dart';

String describe(DeleteServiceTypeError error) => switch (error) {
  ServiceTypeHasServicesError() => 'services',
  ServiceTypeHasServiceRemindersError() => 'reminders',
};

void main() {
  test('D4 deviation: every case is matched by an exhaustive switch', () {
    expect(describe(const ServiceTypeHasServicesError()), 'services');
    expect(describe(const ServiceTypeHasServiceRemindersError()), 'reminders');
  });

  test('D4 deviation: is an Exception that fits Result.error', () {
    const Result<void> result = Result.error(ServiceTypeHasServicesError());
    expect(result, isA<Error<void>>());
    expect((result as Error<void>).error, isA<DeleteServiceTypeError>());
  });
}
