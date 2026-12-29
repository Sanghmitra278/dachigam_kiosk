import 'package:flutter_test/flutter_test.dart';
import 'package:dachigam_kiosk/core/idle_policy.dart';

void main() {
  IdleAction evaluate({
    required int seconds,
    bool adminOpen = false,
    bool videoPlaying = false,
    bool screensaverActive = false,
  }) {
    return IdlePolicy.evaluate(
      idleMs: seconds * 1000,
      idleSeconds: 60,
      adminOpen: adminOpen,
      videoPlaying: videoPlaying,
      screensaverActive: screensaverActive,
    );
  }

  group('Kiosk Idle Policy', () {
    test('Normal activity does not start screensaver', () {
      expect(evaluate(seconds: 30), IdleAction.none);
    });

    test('Exactly 60 seconds does not trigger screensaver', () {
      expect(evaluate(seconds: 60), IdleAction.none);
    });

    test('Inactivity starts screensaver', () {
      expect(
        evaluate(seconds: 61),
        IdleAction.startScreensaver,
      );
    });

    test('Video playback prevents screensaver', () {
      expect(
        evaluate(seconds: 120, videoPlaying: true),
        IdleAction.none,
      );
    });

    test('Admin mode prevents screensaver', () {
      expect(
        evaluate(seconds: 120, adminOpen: true),
        IdleAction.none,
      );
    });

    test('Admin exits after five minutes of inactivity', () {
      expect(
        evaluate(seconds: 301, adminOpen: true),
        IdleAction.exitAdmin,
      );
    });

    test('Active screensaver is not restarted', () {
      expect(
        evaluate(seconds: 120, screensaverActive: true),
        IdleAction.none,
      );
    });
  });
}