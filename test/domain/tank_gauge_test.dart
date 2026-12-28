import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/tank_gauge.dart';

List<double> fills(int status) => [
  for (var i = 0; i < tankGaugeSegmentCount; i++) segmentFill(status, i),
];

void main() {
  group('segmentFill', () {
    test('60% fills two segments and 40% of the third', () {
      expect(fills(60), [1.0, 1.0, closeTo(0.4, 1e-9), 0.0]);
    });

    test('0% leaves every segment empty', () {
      expect(fills(0), [0.0, 0.0, 0.0, 0.0]);
    });

    test('100% fills every segment', () {
      expect(fills(100), [1.0, 1.0, 1.0, 1.0]);
    });

    test('a segment boundary fills the segment below it only', () {
      expect(fills(25), [1.0, 0.0, 0.0, 0.0]);
      expect(fills(50), [1.0, 1.0, 0.0, 0.0]);
    });

    test('1% fills 1/25 of the first segment', () {
      expect(fills(1), [closeTo(0.04, 1e-9), 0.0, 0.0, 0.0]);
    });
  });
}
