import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/config/dependencies.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_reminder_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/use_cases/add_refuel_use_case.dart';
import 'package:my_vehicles/domain/use_cases/add_service_use_case.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('providersLocal resolves every dependency', (tester) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MultiProvider(
        providers: providersLocal(
          database: AppDatabase(NativeDatabase.memory()),
        ),
        child: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(captured.read<AppDatabase>(), isA<AppDatabase>());
    expect(captured.read<VehicleRepository>(), isA<VehicleRepository>());
    expect(
      captured.read<VehicleRefuelRepository>(),
      isA<VehicleRefuelRepository>(),
    );
    expect(
      captured.read<VehicleServiceRepository>(),
      isA<VehicleServiceRepository>(),
    );
    expect(
      captured.read<VehicleServiceTypeRepository>(),
      isA<VehicleServiceTypeRepository>(),
    );
    expect(
      captured.read<VehicleServiceReminderRepository>(),
      isA<VehicleServiceReminderRepository>(),
    );
    expect(captured.read<AddRefuelUseCase>(), isA<AddRefuelUseCase>());
    expect(captured.read<AddServiceUseCase>(), isA<AddServiceUseCase>());

    // Unmounting disposes the providers, closing the database.
    await tester.pumpWidget(const SizedBox());
  });
}
