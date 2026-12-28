import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/backup_url.dart';

void main() {
  group('isValidBackupUrl', () {
    test('rejects blank input', () {
      expect(isValidBackupUrl(''), isFalse);
      expect(isValidBackupUrl('   '), isFalse);
    });

    test('rejects schemes other than http and https', () {
      expect(isValidBackupUrl('ftp://x'), isFalse);
      expect(isValidBackupUrl('file:///tmp/a'), isFalse);
    });

    test('rejects a scheme without a host', () {
      expect(isValidBackupUrl('http://'), isFalse);
    });

    test('rejects a host and port without a scheme', () {
      expect(isValidBackupUrl('192.168.1.10:3000'), isFalse);
      expect(isValidBackupUrl('host.example'), isFalse);
    });

    test('accepts http with an IP and port', () {
      expect(isValidBackupUrl('http://192.168.1.10:3000'), isTrue);
    });

    test('accepts https with a host and path', () {
      expect(isValidBackupUrl('https://host.example/path'), isTrue);
    });

    test('ignores surrounding whitespace', () {
      expect(isValidBackupUrl('  http://nas.local  '), isTrue);
    });
  });
}
