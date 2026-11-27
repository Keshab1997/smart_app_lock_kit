import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted SHA-256 PIN hashing with constant-time digest comparison.
class PinHasher {
  const PinHasher._();

  static String generateSalt({int length = 16}) {
    final rng = Random.secure();
    final bytes = List<int>.generate(length, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPin(String pin, {required String salt}) {
    final payload = utf8.encode('smart_app_lock_v1:$salt:$pin');
    return sha256.convert(payload).toString();
  }

  static bool verifyPin(
    String candidatePin, {
    required String salt,
    required String expectedHex,
  }) {
    final actual = hashPin(candidatePin, salt: salt);
    if (actual.length != expectedHex.length) return false;
    var diff = 0;
    for (var i = 0; i < actual.length; i++) {
      diff |= actual.codeUnitAt(i) ^ expectedHex.codeUnitAt(i);
    }
    return diff == 0;
  }
}
