import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The random key that opens the database. It is made once, on this phone,
/// and kept in storage protected by the Android Keystore.
class DatabaseKey {
  static const _name = 'database_key';

  // resetOnError is off: the default wipes the storage after a read error,
  // and without the key the database cannot be opened again.
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );

  static Future<String?> read() => _storage.read(key: _name);

  static Future<String> create() async {
    final random = Random.secure();
    final key = List<int>.generate(
      32,
      (_) => random.nextInt(256),
    ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _name, value: key);
    return key;
  }
}
