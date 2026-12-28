import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/backup_repository_unavailable.dart';
import 'package:my_vehicles/domain/models/backup_endpoint.dart';
import 'package:my_vehicles/domain/models/backup_error.dart';

import 'result_helpers.dart';

void main() {
  const repository = BackupRepositoryUnavailable();
  const endpoint = BackupEndpoint(url: 'http://nas.local', apiKey: 'k');

  test('every call fails with BackupUnavailable', () async {
    expect(errorOf(await repository.ping(endpoint)), isA<BackupUnavailable>());
    expect(
      errorOf(await repository.dashboardStats(endpoint)),
      isA<BackupUnavailable>(),
    );
    expect(
      errorOf(await repository.backup(endpoint)),
      isA<BackupUnavailable>(),
    );
    expect(
      errorOf(await repository.restore(endpoint)),
      isA<BackupUnavailable>(),
    );
  });
}
