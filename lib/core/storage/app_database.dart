import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Opens the app's database file on the phone (`paisapatri.db`).
/// Plain SQLite for now; it is swapped for SQLCipher in Phase 6 (DEC-3).
class AppDatabase {
  static const fileName = 'paisapatri.db';

  /// Raise this by one when a table is added or changed, and add the
  /// change to [_onUpgrade].
  static const version = 1;

  static Future<Database> open() async {
    final folder = await getDatabasesPath();
    return openDatabase(
      join(folder, fileName),
      version: version,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Simple key/value pairs: consent time, PIN hash, later pay day etc.
    await db.execute('''
      CREATE TABLE settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }
}
