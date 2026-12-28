import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/loading_state.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('shows nothing for 300ms, then a spinner', (tester) async {
    await pumpInApp(tester, const LoadingState());

    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(const Duration(milliseconds: 299));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('disposing before the delay cancels the timer', (tester) async {
    await pumpInApp(tester, const LoadingState());
    await pumpInApp(tester, const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('the paging footer shows a 32dp spinner at once', (tester) async {
    await pumpInApp(tester, const LoadingState.footer());

    expect(
      tester.getSize(find.byType(CircularProgressIndicator)),
      const Size.square(LoadingState.footerIndicatorSize),
    );
  });
}
