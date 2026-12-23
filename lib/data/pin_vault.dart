import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// حفظ الرمز السري والتحقق منه.
abstract interface class PinVault {
  Future<bool> get hasPin;
  Future<void> save(String pin);
  Future<bool> verify(String pin);
  Future<void> clear();
}

/// لا يُحفظ الرمز نفسه، بل بصمة رقمية له لا يمكن عكسها مباشرة،
/// داخل المخزن الآمن المشفر الذي يوفره نظام التشغيل.
class SecurePinVault implements PinVault {
  const SecurePinVault([this._storage = const FlutterSecureStorage()]);

  static const _key = 'khatira_pin';
  final FlutterSecureStorage _storage;

  @override
  Future<bool> get hasPin async => await _storage.read(key: _key) != null;

  @override
  Future<void> save(String pin) {
    final random = Random.secure();
    // قيمة عشوائية تجعل بصمة الرمز نفسه مختلفة من جهاز إلى آخر.
    final salt = base64Url.encode(
      List.generate(16, (_) => random.nextInt(256)),
    );
    return _storage.write(key: _key, value: '$salt.${_hash(salt, pin)}');
  }

  @override
  Future<bool> verify(String pin) async {
    final stored = await _storage.read(key: _key);
    if (stored == null) return false;
    final [salt, hash] = stored.split('.');
    return _hash(salt, pin) == hash;
  }

  @override
  Future<void> clear() => _storage.delete(key: _key);

  static String _hash(String salt, String pin) {
    final hmac = Hmac(sha256, utf8.encode(salt));
    var digest = hmac.convert(utf8.encode(pin));
    for (var i = 0; i < 2000; i++) {
      digest = hmac.convert(digest.bytes);
    }
    return digest.toString();
  }
}

/// نسخة في الذاكرة للاختبارات.
class MemoryPinVault implements PinVault {
  String? _pin;

  @override
  Future<bool> get hasPin async => _pin != null;

  @override
  Future<void> save(String pin) async => _pin = pin;

  @override
  Future<bool> verify(String pin) async => pin == _pin;

  @override
  Future<void> clear() async => _pin = null;
}
