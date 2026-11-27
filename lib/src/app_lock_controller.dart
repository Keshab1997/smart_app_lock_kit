import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backend/biometric_backend.dart';
import 'pin_hasher.dart';

/// Manages salted PIN storage, brute-force cooldowns, background grace-period
/// auto-locking, and optional biometric unlock.
class AppLockController extends ChangeNotifier {
  AppLockController({
    required SharedPreferences prefs,
    this.biometricBackend = const NoopBiometricBackend(),
    this.pinLength = 4,
    this.maxFailedAttempts = 5,
    this.cooldownDuration = const Duration(seconds: 30),
    this.backgroundGracePeriod = const Duration(seconds: 20),
    DateTime Function()? clock,
  }) : _prefs = prefs,
       _clock = clock ?? DateTime.now {
    _isLocked = isPinEnabled;
  }

  static const String _hashKey = 'smart_app_lock_hash_v1';
  static const String _saltKey = 'smart_app_lock_salt_v1';
  static const String _biometricEnabledKey = 'smart_app_lock_bio_v1';

  final SharedPreferences _prefs;
  final BiometricBackend biometricBackend;
  final int pinLength;
  final int maxFailedAttempts;
  final Duration cooldownDuration;
  final Duration backgroundGracePeriod;
  final DateTime Function() _clock;

  bool _isLocked = false;
  bool _biometricHardwareAvailable = false;
  int _failedAttempts = 0;
  DateTime? _cooldownUntil;
  DateTime? _backgroundedAt;

  static Future<AppLockController> init({
    BiometricBackend biometricBackend = const NoopBiometricBackend(),
    Duration backgroundGracePeriod = const Duration(seconds: 20),
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    final controller = AppLockController(
      prefs: resolvedPrefs,
      biometricBackend: biometricBackend,
      backgroundGracePeriod: backgroundGracePeriod,
    );
    await controller.refreshBiometricAvailability();
    return controller;
  }

  bool get isPinEnabled {
    final h = _prefs.getString(_hashKey);
    final s = _prefs.getString(_saltKey);
    return h != null && h.isNotEmpty && s != null && s.isNotEmpty;
  }

  bool get isLocked => isPinEnabled && _isLocked;

  bool get biometricHardwareAvailable => _biometricHardwareAvailable;

  bool get isBiometricEnabled =>
      _biometricHardwareAvailable &&
      (_prefs.getBool(_biometricEnabledKey) ?? false);

  int get failedAttempts => _failedAttempts;

  int get cooldownSecondsRemaining {
    final until = _cooldownUntil;
    if (until == null) return 0;
    final diff = until.difference(_clock()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  bool get isInCooldown => cooldownSecondsRemaining > 0;

  Future<void> refreshBiometricAvailability() async {
    _biometricHardwareAvailable = await biometricBackend.isAvailable();
    notifyListeners();
  }

  /// Configures a new PIN (salted SHA-256) and unlocks the current session.
  Future<void> setPin(String pin) async {
    if (pin.length != pinLength) {
      throw ArgumentError('PIN must be exactly $pinLength digits.');
    }
    final salt = PinHasher.generateSalt();
    final digest = PinHasher.hashPin(pin, salt: salt);
    await _prefs.setString(_saltKey, salt);
    await _prefs.setString(_hashKey, digest);
    _failedAttempts = 0;
    _cooldownUntil = null;
    _isLocked = false;
    notifyListeners();
  }

  /// Disables PIN lock and clears stored hash & salt.
  Future<void> disableLock() async {
    await _prefs.remove(_hashKey);
    await _prefs.remove(_saltKey);
    await _prefs.remove(_biometricEnabledKey);
    _failedAttempts = 0;
    _cooldownUntil = null;
    _isLocked = false;
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _prefs.setBool(_biometricEnabledKey, enabled);
    notifyListeners();
  }

  /// Locks the app immediately if a PIN is configured.
  void lockNow() {
    if (!isPinEnabled) return;
    _isLocked = true;
    notifyListeners();
  }

  /// Attempts to unlock with [candidatePin]. Enforces cooldown after
  /// [maxFailedAttempts] wrong tries.
  bool verifyAndUnlock(String candidatePin) {
    if (!isPinEnabled) {
      _isLocked = false;
      return true;
    }
    if (isInCooldown) return false;

    final salt = _prefs.getString(_saltKey) ?? '';
    final expected = _prefs.getString(_hashKey) ?? '';
    final ok = PinHasher.verifyPin(
      candidatePin,
      salt: salt,
      expectedHex: expected,
    );
    if (ok) {
      _failedAttempts = 0;
      _cooldownUntil = null;
      _isLocked = false;
      notifyListeners();
      return true;
    }

    _failedAttempts++;
    if (_failedAttempts >= maxFailedAttempts) {
      _cooldownUntil = _clock().add(cooldownDuration);
      _failedAttempts = 0;
    }
    notifyListeners();
    return false;
  }

  /// Attempts biometric unlock via [biometricBackend].
  Future<bool> unlockWithBiometrics({required String localizedReason}) async {
    if (!isPinEnabled || !isBiometricEnabled || isInCooldown) return false;
    final ok = await biometricBackend.authenticate(
      localizedReason: localizedReason,
    );
    if (ok) {
      _failedAttempts = 0;
      _cooldownUntil = null;
      _isLocked = false;
      notifyListeners();
    }
    return ok;
  }

  /// Lifecycle hook called when the app enters background.
  void onAppBackgrounded() {
    if (!isPinEnabled) return;
    _backgroundedAt = _clock();
  }

  /// Lifecycle hook called when the app resumes to foreground.
  void onAppResumed() {
    if (!isPinEnabled) return;
    final bg = _backgroundedAt;
    _backgroundedAt = null;
    if (bg == null) return;
    if (_clock().difference(bg) >= backgroundGracePeriod) {
      _isLocked = true;
      notifyListeners();
    }
  }
}
