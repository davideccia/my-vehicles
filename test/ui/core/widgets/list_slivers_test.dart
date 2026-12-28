import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/list_slivers.dart';
import 'package:my_vehicles/ui/core/widgets/loading_state.dart';

void main() {
  Future<void> pumpList(
    WidgetTester tester, {
    required int itemCount,
    required bool hasMore,
    required VoidCallback onLoadMore,
  }) => tester.pumpWidget(
    MaterialApp(
      home: CustomScrollView(
        slivers: [
          PagedSliverList(
            itemCount: itemCount,
            hasMore: hasMore,
            onLoadMore: onLoadMore,
            padding: EdgeInsets.zero,
            itemBuilder: (_, index) =>
                SizedBox(height: 50, child: Text('item $index')),
          ),
        ],
      ),
    ),
  );

  testWidgets('the footer shows while hasMore and asks for the next page '
      'after the frame', (tester) async {
    var calls = 0;
    await pumpList(
      tester,
      itemCount: 2,
      hasMore: true,
      onLoadMore: () => calls++,
    );

    expect(find.text('item 1'), findsOneWidget);
    expect(find.byType(LoadingState), findsOneWidget);
    expect(calls, 1);
  });

  testWidgets('no footer and no request without more items', (tester) async {
    var calls = 0;
    await pumpList(
      tester,
      itemCount: 2,
      hasMore: false,
      onLoadMore: () => calls++,
    );
    await tester.pump();

    expect(find.byType(LoadingState), findsNothing);
    expect(calls, 0);
  });

  testWidgets('a far-away footer is not built, so it does not ask yet', (
    tester,
  ) async {
    var calls = 0;
    await pumpList(
      tester,
      itemCount: 100,
      hasMore: true,
      onLoadMore: () => calls++,
    );

    expect(calls, 0);
  });

  testWidgets('StateSliver centres its child in the remaining space', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CustomScrollView(slivers: [StateSliver(child: Text('empty'))]),
      ),
    );

    final center = tester.getCenter(find.text('empty'));
    expect(center.dx, 400);
    expect(center.dy, 300);
  });
}
