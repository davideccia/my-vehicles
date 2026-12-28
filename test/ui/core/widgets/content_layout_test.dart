import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/content_layout.dart';

void main() {
  group('ContentLayout.forWindow', () {
    test('follows the window size classes of 07 §7', () {
      final cases = {
        360.0: (double.infinity, 16.0, true),
        599.0: (double.infinity, 16.0, true),
        600.0: (640.0, 24.0, false),
        839.0: (640.0, 24.0, false),
        840.0: (720.0, 24.0, false),
        1199.0: (720.0, 24.0, false),
        1200.0: (840.0, 32.0, false),
      };
      for (final MapEntry(key: width, value: (maxWidth, margin, compact))
          in cases.entries) {
        final layout = ContentLayout.forWindow(width);
        expect(layout.maxWidth, maxWidth, reason: '$width');
        expect(layout.margin, margin, reason: '$width');
        expect(layout.compact, compact, reason: '$width');
      }
    });

    test('insetFor centres the content, never below the margin', () {
      expect(const ContentLayout.forWindow(400).insetFor(400), 16);
      expect(const ContentLayout.forWindow(700).insetFor(700), 30);
      expect(const ContentLayout.forWindow(650).insetFor(650), 24);
      expect(const ContentLayout.forWindow(1400).insetFor(1000), 80);
    });

    test('a side system inset widens the margin on both sides', () {
      const layout = ContentLayout.forWindow(900, sideInset: 48);
      expect(layout.margin, 24 + 48);
      expect(layout.insetFor(771), 72);
    });
  });

  testWidgets('listBottom leaves FAB room only on compact windows', (
    tester,
  ) async {
    Future<double> bottomAt(double width) async {
      late double bottom;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            padding: const EdgeInsets.only(bottom: 10),
          ),
          child: Builder(
            builder: (context) {
              bottom = ContentLayout.of(context).listBottom(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return bottom;
    }

    expect(await bottomAt(400), 10 + 96);
    expect(await bottomAt(700), 10 + 24);
    expect(await bottomAt(1300), 10 + 32);
  });

  testWidgets('of reads the larger side inset (landscape cutout)', (
    tester,
  ) async {
    late ContentLayout layout;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(900, 420),
          padding: EdgeInsets.only(left: 12, right: 48),
        ),
        child: Builder(
          builder: (context) {
            layout = ContentLayout.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(layout.sideInset, 48);
    expect(layout.margin, 24 + 48);
  });

  testWidgets('ContentInset measures the space it gets', (tester) async {
    late double inset;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(1000, 800)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              const SizedBox(width: 360),
              Expanded(
                child: ContentInset(
                  builder: (context, value) {
                    inset = value;
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Expanded window (max 720) in a 640dp pane: the 24dp margin wins.
    expect(inset, 24);
  });
}
