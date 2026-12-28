import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/main.dart';

void main() {
  testWidgets('the app root builds', (tester) async {
    await tester.pumpWidget(const MyVehiclesApp());

    expect(find.text('My Vehicles'), findsOneWidget);
  });
}
