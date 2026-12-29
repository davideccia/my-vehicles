import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/demo_data_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';

import 'result_helpers.dart';

void main() {
  late AppDatabase db;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('replaces the data with the demo set', () async {
    final repository = DemoDataRepositoryLocal(database: db);

    okValue(await repository.replaceWithDemoData());

    expect(await db.select(db.vehicles).get(), hasLength(2));
    expect(await db.select(db.vehicleServiceTypes).get(), hasLength(3));
    expect(await db.select(db.vehicleServiceReminders).get(), hasLength(4));
  });

  test('running it twice keeps one demo set', () async {
    final repository = DemoDataRepositoryLocal(database: db);

    okValue(await repository.replaceWithDemoData());
    okValue(await repository.replaceWithDemoData());

    expect(await db.select(db.vehicles).get(), hasLength(2));
  });
}
