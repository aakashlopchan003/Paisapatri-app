import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../../../core/storage/settings_store.dart';

/// Saves and checks the 4-digit app PIN (the local "login", DEC-30).
/// The PIN itself is never saved: only a random salt and a SHA-256 hash.
class PinRepository {
  PinRepository(this._store, {Random? random})
      : _random = random ?? Random.secure();

  static const _key = 'pin_hash';

  final SettingsStore _store;
  final Random _random;

  Future<bool> hasPin() async => await _store.read(_key) != null;

  Future<void> savePin(String pin) async {
    final salt = base64Encode(
      List<int>.generate(16, (_) => _random.nextInt(256)),
    );
    await _store.write(_key, '$salt:${_hash(salt, pin)}');
  }

  /// True if [pin] matches the saved PIN. False if none is saved.
  Future<bool> checkPin(String pin) async {
    final saved = await _store.read(_key);
    if (saved == null) return false;
    final parts = saved.split(':');
    if (parts.length != 2) return false;
    return _hash(parts[0], pin) == parts[1];
  }

  static String _hash(String salt, String pin) =>
      sha256.convert(utf8.encode('$salt$pin')).toString();
}
