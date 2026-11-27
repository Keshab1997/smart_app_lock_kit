/// Pluggable biometric authenticator so apps can wire `local_auth` in 1 line
/// without forcing native Gradle/iOS plugin locks onto pure-PIN or Web builds.
abstract class BiometricBackend {
  const BiometricBackend();

  Future<bool> isAvailable();
  Future<bool> authenticate({required String localizedReason});
}

/// Default safe backend when no native biometric plugin is wired.
class NoopBiometricBackend extends BiometricBackend {
  const NoopBiometricBackend();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<bool> authenticate({required String localizedReason}) async => false;
}

/// 1-line adapter for `local_auth` or custom platform biometric checks.
class CallbackBiometricBackend extends BiometricBackend {
  const CallbackBiometricBackend({
    required this.onCheckAvailable,
    required this.onAuthenticate,
  });

  final Future<bool> Function() onCheckAvailable;
  final Future<bool> Function(String localizedReason) onAuthenticate;

  @override
  Future<bool> isAvailable() => onCheckAvailable();

  @override
  Future<bool> authenticate({required String localizedReason}) =>
      onAuthenticate(localizedReason);
}

/// Deterministic biometric fake for widget and unit tests.
class FakeBiometricBackend extends BiometricBackend {
  FakeBiometricBackend({this.available = true, this.shouldSucceed = true});

  bool available;
  bool shouldSucceed;
  int promptCount = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    promptCount++;
    return available && shouldSucceed;
  }
}
