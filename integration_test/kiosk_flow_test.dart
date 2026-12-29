import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:dachigam_kiosk/main.dart' as app;
import 'package:dachigam_kiosk/shell.dart';
import 'package:dachigam_kiosk/screens/splash.dart';
import 'package:dachigam_kiosk/screens/feedback_screen.dart';
import 'package:dachigam_kiosk/widgets/floating_feedback_button.dart';

Future<void> waitForWidget(
    WidgetTester tester,
    Finder finder,
    ) async {
  for (int i = 0; i < 80; i++) {
    if (finder.evaluate().isNotEmpty) {
      return;
    }

    await tester.pump(
      const Duration(milliseconds: 250),
    );
  }

  expect(finder, findsOneWidget);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Complete kiosk feedback navigation flow',
        (WidgetTester tester) async {
      // Preserve the testing framework's error handler.
      final originalErrorHandler = FlutterError.onError;

      try {
        await app.main();
      } finally {
        FlutterError.onError = originalErrorHandler;
      }

      try {
        await tester.pump();

        // Verify splash screen.
        expect(
          find.byType(DachigamSplashScreen),
          findsOneWidget,
        );

        // Wait for the main kiosk shell.
        await waitForWidget(
          tester,
          find.byType(Shell),
        );

        final feedbackButton = find.byType(
          FloatingFeedbackButton,
        );

        await waitForWidget(
          tester,
          feedbackButton.hitTestable(),
        );

        expect(feedbackButton, findsOneWidget);

        // Open feedback screen.
        await tester.tap(feedbackButton);
        await tester.pump(
          const Duration(milliseconds: 500),
        );

        await waitForWidget(
          tester,
          find.byType(FeedbackScreen),
        );

        expect(
          find.text('Your rating'),
          findsOneWidget,
        );

        // Feedback button should now be hidden.
        expect(feedbackButton, findsNothing);

        // Simulate the system Back action.
        await tester.binding.handlePopRoute();

        await tester.pump(
          const Duration(milliseconds: 500),
        );

        await waitForWidget(
          tester,
          feedbackButton.hitTestable(),
        );

        expect(
          find.byType(FeedbackScreen),
          findsNothing,
        );

        expect(feedbackButton, findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        // Dispose widgets, timers and animation controllers.
        await tester.pumpWidget(
          const SizedBox.shrink(),
        );
      }
    },
  );
}