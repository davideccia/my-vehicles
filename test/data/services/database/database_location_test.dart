import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';

void main() {
  group('databaseInSupportDirectory', () {
    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      test('is true on desktop: ${platform.name}', () {
        expect(databaseInSupportDirectory(platform), isTrue);
      });
    }

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.fuchsia,
    ]) {
      test('is false on ${platform.name} (drift default)', () {
        expect(databaseInSupportDirectory(platform), isFalse);
      });
    }
  });
}
