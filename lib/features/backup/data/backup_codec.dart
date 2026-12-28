import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// A backup that cannot be read. [message] is shown to the user.
class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Turns the backup's contents into a locked file and back (DEC-35).
/// The key comes from the user's password (PBKDF2-SHA256) and the contents are
/// sealed with AES-256-GCM, so a wrong password or a changed file is refused.
class BackupCodec {
  const BackupCodec({this.iterations = 600000});

  static const minPasswordLength = 8;
  static const _app = 'paisapatri';
  static const _format = 1;
  static const _maxIterations = 2000000;

  final int iterations;

  Future<Uint8List> encode(Map<String, Object?> contents, String password) {
    final rounds = iterations;
    // Away from the screen's thread: making the key takes a few seconds.
    return Isolate.run(() => _encode(contents, password, rounds));
  }

  Future<Map<String, Object?>> decode(Uint8List file, String password) =>
      Isolate.run(() => _decode(file, password));

  static Future<SecretKey> _key(String password, List<int> salt, int rounds) =>
      Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: rounds,
        bits: 256,
      ).deriveKeyFromPassword(password: password, nonce: salt);

  static Future<Uint8List> _encode(
    Map<String, Object?> contents,
    String password,
    int rounds,
  ) async {
    final cipher = AesGcm.with256bits();
    final salt = SecretKeyData.random(length: 16).bytes;
    final box = await cipher.encrypt(
      utf8.encode(jsonEncode(contents)),
      secretKey: await _key(password, salt, rounds),
    );
    return utf8.encode(
      jsonEncode({
        'app': _app,
        'format': _format,
        'iterations': rounds,
        'salt': base64Encode(salt),
        'nonce': base64Encode(box.nonce),
        'mac': base64Encode(box.mac.bytes),
        'data': base64Encode(box.cipherText),
      }),
    );
  }

  static Future<Map<String, Object?>> _decode(
    Uint8List file,
    String password,
  ) async {
    const notBackup = BackupException('This is not a PaisaPatri backup file.');
    final int rounds;
    final List<int> salt;
    final SecretBox box;
    try {
      final outer = jsonDecode(utf8.decode(file)) as Map<String, Object?>;
      if (outer['app'] != _app || outer['format'] != _format) throw notBackup;
      rounds = outer['iterations'] as int;
      if (rounds < 1 || rounds > _maxIterations) throw notBackup;
      List<int> bytes(String name) => base64Decode(outer[name] as String);
      salt = bytes('salt');
      box = SecretBox(
        bytes('data'),
        nonce: bytes('nonce'),
        mac: Mac(bytes('mac')),
      );
    } catch (_) {
      throw notBackup;
    }

    try {
      final clear = await AesGcm.with256bits().decrypt(
        box,
        secretKey: await _key(password, salt, rounds),
      );
      return jsonDecode(utf8.decode(clear)) as Map<String, Object?>;
    } on SecretBoxAuthenticationError {
      throw const BackupException('Wrong password, or the file is damaged.');
    }
  }
}
