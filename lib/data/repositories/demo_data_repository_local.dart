import '../../utils/result.dart';
import '../services/database/app_database.dart';
import '../services/database/seeder.dart';
import 'demo_data_repository.dart';
import 'guarded.dart';

/// [DemoDataRepository] on the drift database and its seeder.
class DemoDataRepositoryLocal implements DemoDataRepository {
  /// Creates the repository on `database`.
  DemoDataRepositoryLocal({required this._database});

  final AppDatabase _database;

  @override
  Future<Result<void>> replaceWithDemoData() =>
      guarded(() => seedDatabase(_database));
}
