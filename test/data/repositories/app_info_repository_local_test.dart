import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/app_info_repository_local.dart';
import 'package:my_vehicles/data/services/app_info/app_info_service.dart';
import 'package:my_vehicles/domain/models/app_info.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'result_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads the version and adds backup schema 6', () async {
    PackageInfo.setMockInitialValues(
      appName: 'My Vehicles',
      packageName: 'com.example',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
    final repository = AppInfoRepositoryLocal(service: const AppInfoService());

    expect(
      okValue(await repository.load()),
      const AppInfo(version: '1.2.3', backupSchemaVersion: 6),
    );
  });

  test('keeps the schema version when the version cannot be read', () async {
    final repository = AppInfoRepositoryLocal(
      service: _FailingAppInfoService(),
    );

    expect(repository.backupSchemaVersion, 6);
    expect(
      okValue(await repository.load()),
      const AppInfo(version: null, backupSchemaVersion: 6),
    );
  });
}

class _FailingAppInfoService implements AppInfoService {
  @override
  Future<String> fetchVersion() async =>
      throw Exception('package info unavailable');
}
