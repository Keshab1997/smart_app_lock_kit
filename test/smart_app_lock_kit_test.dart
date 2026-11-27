import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_app_lock_kit/smart_app_lock_kit.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('PinHasher stores salted SHA-256 digest and verifies constant-time', () {
    final salt = PinHasher.generateSalt();
    final digest = PinHasher.hashPin('2580', salt: salt);
    expect(digest, isNot(contains('2580')));
    expect(
      PinHasher.verifyPin('2580', salt: salt, expectedHex: digest),
      isTrue,
    );
    expect(
      PinHasher.verifyPin('2581', salt: salt, expectedHex: digest),
      isFalse,
    );
  });

  test(
    'AppLockController enforces cooldown and auto-locks after background grace',
    () async {
      var now = DateTime.utc(2026, 11, 28, 10, 0, 0);
      final prefs = await SharedPreferences.getInstance();
      final bio = FakeBiometricBackend(available: true, shouldSucceed: true);
      final controller = AppLockController(
        prefs: prefs,
        biometricBackend: bio,
        maxFailedAttempts: 3,
        cooldownDuration: const Duration(seconds: 30),
        backgroundGracePeriod: const Duration(seconds: 15),
        clock: () => now,
      );
      await controller.refreshBiometricAvailability();
      await controller.setPin('1234');
      await controller.setBiometricEnabled(true);
      expect(controller.isLocked, isFalse);

      controller.onAppBackgrounded();
      now = now.add(const Duration(seconds: 20));
      controller.onAppResumed();
      expect(controller.isLocked, isTrue);

      expect(controller.verifyAndUnlock('0000'), isFalse);
      expect(controller.verifyAndUnlock('0000'), isFalse);
      expect(controller.verifyAndUnlock('0000'), isFalse);
      expect(controller.isInCooldown, isTrue);
      expect(controller.verifyAndUnlock('1234'), isFalse);

      now = now.add(const Duration(seconds: 31));
      expect(controller.isInCooldown, isFalse);
      expect(
        await controller.unlockWithBiometrics(localizedReason: 'Unlock'),
        isTrue,
      );
      expect(controller.isLocked, isFalse);
    },
  );

  testWidgets('AppLockGate blocks child until correct PIN is entered', (
    WidgetTester tester,
  ) async {
    final controller = await AppLockController.init();
    await controller.setPin('4321');
    controller.lockNow();

    await tester.pumpWidget(
      MaterialApp(
        home: AppLockGate(
          controller: controller,
          strings: const AppLockStrings.bn(),
          child: const Scaffold(body: Text('SECRET_VAULT')),
        ),
      ),
    );

    expect(find.text('SECRET_VAULT'), findsNothing);
    expect(find.text('অ্যাপ লক করা আছে'), findsOneWidget);

    for (final digit in <String>['4', '3', '2', '1']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('SECRET_VAULT'), findsOneWidget);
  });
}
