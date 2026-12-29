// End-to-end backup and restore against a fake backup
// agent on a real loopback socket: the repository over a real HTTP client
// and an in-memory database, then the whole app on the Settings screen.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/config/dependencies.dart';
import 'package:my_vehicles/data/repositories/backup_repository_remote.dart';
import 'package:my_vehicles/data/services/backup/backup_api.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/backup_store.dart';
import 'package:my_vehicles/data/services/notifications/notification_service.dart';
import 'package:my_vehicles/domain/models/backup_endpoint.dart';
import 'package:my_vehicles/domain/models/backup_error.dart';
import 'package:my_vehicles/domain/models/dashboard_stats.dart';
import 'package:my_vehicles/main.dart';
import 'package:my_vehicles/routing/router.dart';
import 'package:my_vehicles/ui/core/view_models/app_view_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'data/repositories/result_helpers.dart';
import 'helpers/fake_backup_agent.dart';

/// Every table with rows covering each column, nullable ones both set and
/// omitted (as the app serializes nulls; reminders write them as null),
/// keyed by table name. The reminders are km only, time only and mixed.
final Map<String, List<Map<String, Object?>>> _dataset = {
  'vehicles': [
    {
      'id': 'v1',
      'plate_number': 'FP482KX',
      'brand': 'Fiat',
      'model': 'Panda',
      'year': 2019,
      'fuel_type': 'PETROL',
      'fuel_unit': 'LITERS',
      'purchase_date': 18000,
      'purchase_odometer': 1000,
      'color': '#4CAF50',
    },
    {
      'id': 'v2',
      'plate_number': 'GK917RT',
      'brand': 'Volkswagen',
      'model': 'Golf',
      'year': 2021,
      'fuel_type': 'DIESEL',
      'fuel_unit': 'LITERS',
      'color': '#FF0000',
    },
  ],
  'vehicle_refuels': [
    {
      'id': 'r1',
      'vehicle_id': 'v1',
      'date': 19737,
      'unit_price': 1.859,
      'liters': 40.5,
      'total_price': 75.29,
      'tank_status': 80,
      'place': 'Eni Via Roma',
      'odometer': 12000,
    },
    {
      'id': 'r2',
      'vehicle_id': 'v2',
      'date': 19740,
      'unit_price': 1.7,
      'liters': 30.0,
      'total_price': 51.0,
    },
  ],
  'vehicle_services': [
    {
      'id': 's1',
      'vehicle_id': 'v1',
      'vehicle_service_type_id': 'st1',
      'date': 19792,
      'amount': 150.0,
      'place': 'Officina Rossi',
      'notes': 'Olio e filtri — tutto ok',
      'odometer': 15000,
    },
    {
      'id': 's2',
      'vehicle_id': 'v2',
      'vehicle_service_type_id': 'st2',
      'date': 19800,
      'amount': 89.9,
    },
  ],
  'vehicle_service_types': [
    {'id': 'st1', 'icon': 'mdi-car-wrench', 'label': 'Tagliando'},
    {'id': 'st2', 'icon': 'mdi-tire', 'label': 'Gomme'},
  ],
  'vehicle_service_reminders': [
    {
      'id': 'rem1',
      'vehicle_id': 'v1',
      'vehicle_service_type_id': 'st1',
      'every': 15000,
      'interval_value': null,
      'interval_unit': null,
      'created_at': 20000,
    },
    {
      'id': 'rem2',
      'vehicle_id': 'v1',
      'vehicle_service_type_id': 'st2',
      'every': null,
      'interval_value': 2,
      'interval_unit': 'YEARS',
      'created_at': 20100,
    },
    {
      'id': 'rem3',
      'vehicle_id': 'v2',
      'vehicle_service_type_id': 'st1',
      'every': 15000,
      'interval_value': 1,
      'interval_unit': 'YEARS',
      'created_at': 20200,
    },
  ],
};

/// The epoch day the tests use as today.
const _today = 20816;

final int _datasetSize = _dataset.values.fold(0, (sum, t) => sum + t.length);

/// The local tables as backup JSON, keyed by table name.
Future<Map<String, List<Map<String, Object?>>>> _localTables(
  AppDatabase database,
) async => {
  for (final MapEntry(:key, :value) in (await BackupStore(
    database,
  ).readAll()).entries)
    key.tableName: value,
};

/// The agent's tables, keyed by table name.
Map<String, List<Map<String, Object?>>> _remoteTables(FakeBackupAgent agent) =>
    {for (final table in backupAgentTables) table: agent.rows(table)};

/// Fills [database] with [_dataset].
Future<void> _seed(AppDatabase database) => BackupStore(database).restoreAll({
  for (final table in BackupTable.values) table: _dataset[table.tableName]!,
});

/// Edits, deletes and adds local rows in every table.
Future<void> _scramble(AppDatabase database) async {
  await database.customStatement(
    "UPDATE vehicles SET brand = 'Lancia', purchase_date = NULL "
    "WHERE id = 'v1'",
  );
  await database.customStatement("DELETE FROM vehicles WHERE id = 'v2'");
  await database.customStatement('DELETE FROM vehicle_refuels');
  await database.customStatement(
    "UPDATE vehicle_services SET notes = NULL, amount = 1 WHERE id = 's1'",
  );
  await database.customStatement(
    'INSERT INTO vehicle_service_types (id, icon, label) '
    "VALUES ('st3', 'mdi-oil', 'Olio')",
  );
  await database.customStatement('DELETE FROM vehicle_service_reminders');
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  group('BackupRepositoryRemote against the agent', () {
    late FakeBackupAgent agent;
    late AppDatabase database;
    late http.Client client;

    Future<void> start({String schemaVersion = '7'}) async {
      agent = await FakeBackupAgent.start(schemaVersion: schemaVersion);
      database = AppDatabase(NativeDatabase.memory());
      client = realHttpClient();
      addTearDown(() async {
        client.close();
        await database.close();
        await agent.close();
      });
      await _seed(database);
    }

    BackupRepositoryRemote repository() => BackupRepositoryRemote(
      api: BackupApi(client: client, schemaVersion: kBackupSchemaVersion),
      store: BackupStore(database, today: () => _today),
    );

    BackupEndpoint endpoint({String apiKey = 'secret'}) =>
        BackupEndpoint(url: agent.url, apiKey: apiKey);

    test('the seeded data reads back as the dataset', () async {
      await start();
      expect(await _localTables(database), _dataset);
    });

    test(
      'backup, then local edits, then restore gives back the data',
      () async {
        await start();
        final repo = repository();

        expect(okValue(await repo.ping(endpoint())), FakeBackupAgent.timestamp);
        expect(okValue(await repo.backup(endpoint())), _datasetSize);
        expect(_remoteTables(agent), _dataset);
        expect(
          okValue(await repo.dashboardStats(endpoint())),
          const DashboardStats(
            vehicles: 2,
            refuels: 2,
            services: 2,
            serviceTypes: 2,
            serviceReminders: 3,
          ),
        );

        await _scramble(database);
        expect(await _localTables(database), isNot(_dataset));

        expect(okValue(await repo.restore(endpoint())), _datasetSize);
        final restored = await _localTables(database);
        for (final table in backupAgentTables) {
          expect(restored[table], _dataset[table], reason: table);
        }
        expect(restored, _dataset);

        // Every request carried the key; uploads went in table order.
        expect(agent.requests.map((r) => r.apiKey), everyElement('secret'));
        expect(
          [
            for (final r in agent.requests)
              if (r.method == 'POST') r.path,
          ],
          [for (final table in backupAgentTables) '/backup/$table'],
        );
      },
    );

    test('a second backup mirrors the local tables', () async {
      await start();
      final repo = repository();
      okValue(await repo.backup(endpoint()));

      await _scramble(database);
      okValue(await repo.backup(endpoint()));

      expect(_remoteTables(agent), await _localTables(database));
      expect(agent.rows('vehicle_refuels'), isEmpty);
    });

    test('restore gives today to a reminder the agent holds without '
        'created_at', () async {
      await start();
      okValue(await repository().backup(endpoint()));
      // A row stored by the agent before v7, then migrated.
      agent.tables['vehicle_service_reminders']!['rem1']!.remove('created_at');

      okValue(await repository().restore(endpoint()));

      final reminders = (await _localTables(
        database,
      ))['vehicle_service_reminders']!;
      expect(reminders.first, {
        ..._dataset['vehicle_service_reminders']!.first,
        'created_at': _today,
      });
      expect(reminders.skip(1), _dataset['vehicle_service_reminders']!.skip(1));
    });

    test('a v6 agent fails every call with 409', () async {
      await start(schemaVersion: '6');
      final repo = repository();

      expect(
        errorOf(await repo.ping(endpoint())),
        isA<BackupVersionMismatch>(),
      );
      expect(
        errorOf(await repo.dashboardStats(endpoint())),
        isA<BackupVersionMismatch>(),
      );
      expect(
        errorOf(await repo.backup(endpoint())),
        isA<BackupVersionMismatch>(),
      );
      expect(_remoteTables(agent).values, everyElement(isEmpty));

      expect(
        errorOf(await repo.restore(endpoint())),
        isA<BackupVersionMismatch>(),
      );
      expect(await _localTables(database), _dataset);
    });

    test('a wrong API key fails the protected calls with 401', () async {
      await start();
      final repo = repository();
      final wrong = endpoint(apiKey: 'wrong');

      // The agent does not check the key on /ping.
      expect(okValue(await repo.ping(wrong)), FakeBackupAgent.timestamp);
      expect(
        errorOf(await repo.dashboardStats(wrong)),
        isA<BackupServerError>().having((e) => e.code, 'code', 401),
      );
      expect(
        errorOf(await repo.backup(wrong)),
        isA<BackupServerError>().having((e) => e.code, 'code', 401),
      );
      expect(_remoteTables(agent).values, everyElement(isEmpty));

      okValue(await repo.backup(endpoint()));
      await _scramble(database);
      expect(
        errorOf(await repo.restore(wrong)),
        isA<BackupServerError>().having((e) => e.code, 'code', 401),
      );
      // The failed restore left the local data untouched.
      expect(await _localTables(database), isNot(_dataset));
    });
  });

  group('Settings screen against the agent', () {
    late FakeBackupAgent agent;
    late AppDatabase database;

    /// Starts the agent and pumps the whole app in Italian on a 400dp
    /// phone, over an in-memory database holding [_dataset], on the
    /// Impostazioni tab.
    Future<void> pumpSettings(
      WidgetTester tester, {
      String schemaVersion = '7',
    }) async {
      agent = (await tester.runAsync(
        () => FakeBackupAgent.start(schemaVersion: schemaVersion),
      ))!;
      addTearDown(() => tester.runAsync(agent.close));
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(400, 800);
      addTearDown(tester.view.reset);
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      database = AppDatabase(NativeDatabase.memory());
      await _seed(database);
      final router = buildRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ...providersLocal(
              database: database,
              preferences: SharedPreferencesAsync(),
              notificationService: const NoopNotificationService(),
              httpClient: realHttpClient(),
            ),
            ChangeNotifierProvider<AppViewModel>(
              create: (context) => AppViewModel(
                settingsRepository: context.read(),
                systemLanguageCode: 'it',
                notificationScheduler: context.read(),
              ),
            ),
          ],
          child: Builder(
            builder: (context) => MyVehiclesApp(
              viewModel: context.read<AppViewModel>(),
              router: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Unmount first: the providers close the database and the client.
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      });
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Opzioni'),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Lets real I/O run until [finder] finds something: each round gives
    /// the socket 10 ms of real time, then pumps the frame (and the fake
    /// zone's microtasks) that handles its answer.
    Future<void> waitFor(WidgetTester tester, Finder finder) async {
      for (var i = 0; i < 300; i++) {
        if (finder.evaluate().isNotEmpty) return;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      fail('Timed out waiting for $finder');
    }

    Future<void> enter(WidgetTester tester, String key, String text) async {
      final field = find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(field);
      await tester.enterText(field, text);
      await tester.pump();
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pump();
      await tester.tap(finder);
      await tester.pump();
    }

    Future<void> connect(
      WidgetTester tester, {
      String apiKey = 'secret',
    }) async {
      await enter(tester, 'backupUrl', agent.url);
      await enter(tester, 'backupApiKey', apiKey);
      await tap(tester, find.text('Testa connessione'));
    }

    /// Taps OK on the finished step progress dialog.
    Future<void> closeProgress(WidgetTester tester) async {
      await tap(tester, find.widgetWithText(TextButton, 'OK'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    }

    testWidgets('test connection, backup, then restore with confirmation', (
      tester,
    ) async {
      await pumpSettings(tester);
      expect(find.text('Ping non ancora eseguito'), findsOneWidget);

      await connect(tester);
      await waitFor(tester, find.text('OK — ${FakeBackupAgent.timestamp}'));

      await tap(tester, find.text('Esegui backup'));
      expect(find.text('Verifica connessione al server'), findsOneWidget);
      await waitFor(tester, find.text('$_datasetSize record aggiornati'));
      expect(find.text('Caricamento dati'), findsOneWidget);
      await closeProgress(tester);
      expect(_remoteTables(agent), _dataset);

      await tester.runAsync(() => _scramble(database));
      await tester.pump();

      await tap(tester, find.widgetWithText(OutlinedButton, 'Ripristina dati'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('eliminerà tutti i dati locali'),
        findsOneWidget,
      );
      await tap(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Ripristina dati'),
        ),
      );
      await waitFor(tester, find.text('$_datasetSize record importati'));
      expect(find.text('Download e importazione dati'), findsOneWidget);
      await closeProgress(tester);

      expect(await tester.runAsync(() => _localTables(database)), _dataset);
    });

    testWidgets('a schema version mismatch shows the 409 message', (
      tester,
    ) async {
      await pumpSettings(tester, schemaVersion: '6');

      await connect(tester);
      await waitFor(
        tester,
        find.text('Errore: Versione payload non compatibile con il server'),
      );

      await tap(tester, find.text('Esegui backup'));
      await waitFor(
        tester,
        find.text('Versione payload non compatibile con il server'),
      );
      await closeProgress(tester);
      expect(_remoteTables(agent).values, everyElement(isEmpty));
    });

    testWidgets('a wrong API key shows "Errore server: 401"', (tester) async {
      await pumpSettings(tester);

      // The ping passes (the agent ignores the key there); the stats it
      // triggers fail.
      await connect(tester, apiKey: 'wrong');
      await waitFor(tester, find.text('OK — ${FakeBackupAgent.timestamp}'));
      await waitFor(
        tester,
        find.text('Errore statistiche: Errore server: 401'),
      );

      await tap(tester, find.text('Esegui backup'));
      await waitFor(tester, find.text('Errore server: 401'));
      await closeProgress(tester);
      expect(_remoteTables(agent).values, everyElement(isEmpty));
    });
  });
}
