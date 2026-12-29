import 'package:flutter_test/flutter_test.dart';
import 'package:dachigam_kiosk/store.dart';

void main() {
  late Store testStore;

  setUp(() {
    testStore = Store();
    testStore.c = {};
  });

  tearDown(() {
    testStore.dispose();
  });

  group('Kiosk idle configuration', () {
    test('Default idle timeout is 60 seconds', () {
      expect(testStore.idleSeconds, 60);
    });

    test('Content configuration sets idle timeout', () {
      testStore.c = {
        'settings': {'idleSeconds': 120}
      };

      expect(testStore.idleSeconds, 120);
    });

    test('Admin settings override content configuration', () {
      testStore.c = {
        'settings': {'idleSeconds': 120}
      };

      testStore.settings = {'idleSeconds': 180};

      expect(testStore.idleSeconds, 180);
    });
  });
}