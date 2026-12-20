import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Opens the app's database file on the phone (`paisapatri.db`).
/// Plain SQLite for now; it is swapped for SQLCipher in Phase 6 (DEC-3).
class AppDatabase {
  static const fileName = 'paisapatri.db';

  /// Raise this by one when a table is added or changed, and add the
  /// change to [_onUpgrade].
  static const version = 2;

  static Future<Database> open() async {
    final folder = await getDatabasesPath();
    return openDatabase(
      join(folder, fileName),
      version: version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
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
    await _createTransactions(db);
  }

  /// Runs when the phone already has an older version of the database.
  static Future<void> _onUpgrade(Database db, int from, int to) async {
    if (from < 2) await _createTransactions(db);
  }

  /// No column holds the raw message. `amount` is in whole paisa and always
  /// positive; `direction` says which way the money went. Times are
  /// milliseconds since 1970 (UTC). A deleted row keeps `deleted_at`, so
  /// sync can pass the deletion on.
  static Future<void> _createTransactions(Database db) async {
    await db.execute('''
      CREATE TABLE transactions (
        id            TEXT PRIMARY KEY,
        occurred_at   INTEGER NOT NULL,
        amount        INTEGER NOT NULL CHECK (amount >= 0),
        direction     TEXT NOT NULL CHECK (direction IN ('in', 'out')),
        bank          TEXT,
        account_mask  TEXT,
        merchant      TEXT,
        remark        TEXT,
        my_note       TEXT,
        category      TEXT NOT NULL DEFAULT 'Uncategorised',
        confidence    REAL,
        source        TEXT,
        channel       TEXT,
        needs_review  INTEGER NOT NULL DEFAULT 0,
        review_reason TEXT,
        created_at    INTEGER NOT NULL,
        updated_at    INTEGER NOT NULL,
        deleted_at    INTEGER
      )
    ''');
    await db.execute(
      'CREATE INDEX transactions_occurred_at ON transactions (occurred_at)',
    );
  }
}
