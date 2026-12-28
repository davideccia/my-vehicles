import '../../utils/result.dart';

/// Replaces the user's data with the demo data set (the hidden Settings
/// gesture, `docs/04-ui.md` §2.7).
abstract class DemoDataRepository {
  /// Deletes every vehicle, refuel, service, service type and reminder and
  /// inserts the demo data, in one transaction.
  Future<Result<void>> replaceWithDemoData();
}
