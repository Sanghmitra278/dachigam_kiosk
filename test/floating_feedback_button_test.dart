import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dachigam_kiosk/widgets/floating_feedback_button.dart';

void main() {
  Widget buildTestApp(VoidCallback onPressed) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.centerRight,
          child: FloatingFeedbackButton(
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }

  group('Floating Feedback Button', () {
    testWidgets('Displays feedback label and icon', (tester) async {
      await tester.pumpWidget(buildTestApp(() {}));

      expect(
        find.text('Leave Your Feedback'),
        findsOneWidget,
      );

      expect(
        find.byIcon(Icons.rate_review_outlined),
        findsOneWidget,
      );
    });

    testWidgets('Tap triggers the callback once', (tester) async {
      int clickCount = 0;

      await tester.pumpWidget(
        buildTestApp(() {
          clickCount++;
        }),
      );

      await tester.tap(
        find.byType(FloatingFeedbackButton),
      );

      await tester.pump();

      expect(clickCount, 1);
    });

    testWidgets('Button scales for kiosk display', (tester) async {
      tester.view.devicePixelRatio = 1.0;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Mobile display
      tester.view.physicalSize = const Size(390, 844);

      await tester.pumpWidget(buildTestApp(() {}));

      final mobileSize = tester.getSize(
        find.byType(FloatingFeedbackButton),
      );

      // Large portrait kiosk display
      tester.view.physicalSize = const Size(1080, 1920);

      await tester.pump();
      await tester.pump(
        const Duration(milliseconds: 300),
      );

      final kioskSize = tester.getSize(
        find.byType(FloatingFeedbackButton),
      );

      expect(kioskSize.width, greaterThan(mobileSize.width));
      expect(kioskSize.height, greaterThan(mobileSize.height));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Animation is disposed when removed', (tester) async {
      await tester.pumpWidget(buildTestApp(() {}));

      await tester.pump(
        const Duration(milliseconds: 500),
      );

      // Remove feedback widget
      await tester.pumpWidget(
        const SizedBox.shrink(),
      );

      await tester.pump(
        const Duration(seconds: 3),
      );

      expect(tester.takeException(), isNull);
    });
  });
}