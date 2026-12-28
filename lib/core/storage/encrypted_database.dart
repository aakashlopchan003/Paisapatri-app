import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:path/path.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'app_database.dart';
import 'database_key.dart';
import 'encryption_migration.dart';

/// Opens the encrypted database the app uses on the phone (DEC-3, DEC-34).
class EncryptedDatabase {
  static const fileName = 'paisapatri_secure.db';
  static const _lockName = 'paisapatri.database';

  static Future<Database> open() => _oneAtATime(() async {
    final folder = await getDatabasesPath();
    final plain = join(folder, AppDatabase.fileName);
    final encrypted = join(folder, fileName);

    var key = await DatabaseKey.read();
    if (key == null) {
      // A new key could never open an existing file, so do not make one.
      if (await File(encrypted).exists()) {
        throw StateError('The database key is missing.');
      }
      key = await DatabaseKey.create();
    }

    await moveToEncrypted(
      plain: plain,
      encrypted: encrypted,
      export: (from, to) => _export(from, to, key!),
      count: (path, {required isEncrypted}) =>
          _count(path, isEncrypted ? key : null),
    );

    return openDatabase(
      encrypted,
      password: key,
      version: AppDatabase.version,
      onCreate: AppDatabase.onCreate,
      onUpgrade: AppDatabase.onUpgrade,
    );
  });

  /// The app and the background capture share one process. Only one of them
  /// may make the key or move the data at a time.
  static Future<T> _oneAtATime<T>(Future<T> Function() work) async {
    final port = ReceivePort();
    try {
      while (!IsolateNameServer.registerPortWithName(
        port.sendPort,
        _lockName,
      )) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      try {
        return await work();
      } finally {
        IsolateNameServer.removePortNameMapping(_lockName);
      }
    } finally {
      port.close();
    }
  }

  static Future<void> _export(String from, String to, String key) async {
    final db = await openDatabase(from, singleInstance: false);
    try {
      final version = await db.getVersion();
      await db.execute('ATTACH DATABASE ? AS secure KEY ?', [to, key]);
      await db.rawQuery("SELECT sqlcipher_export('secure')");
      await db.execute('PRAGMA secure.user_version = $version');
      await db.execute('DETACH DATABASE secure');
    } finally {
      await db.close();
    }
  }

  static Future<int> _count(String path, String? key) async {
    final db = await openDatabase(path, password: key, singleInstance: false);
    try {
      final rows = await db.rawQuery(
        'SELECT (SELECT COUNT(*) FROM settings) + '
        '(SELECT COUNT(*) FROM transactions) AS total',
      );
      return rows.single['total'] as int;
    } finally {
      await db.close();
    }
  }
}
