import 'package:sqflite/sqflite.dart';

import 'settings_store.dart';

/// [SettingsStore] backed by the `settings` table in the app database.
class SqfliteSettingsStore implements SettingsStore {
  SqfliteSettingsStore(this._db);

  final Database _db;

  @override
  Future<String?> read(String key) async {
    final rows = await _db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  @override
  Future<void> write(String key, String value) async {
    await _db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
