import 'package:sqflite/sqflite.dart';

import 'backup_codec.dart';

/// Reads what goes into a backup, and adds a backup's contents to the phone.
/// The PIN and the database key are never included.
class BackupStore {
  BackupStore(this._db, {this.onRestored});

  /// The only settings that travel to another phone.
  static const _settingKeys = {
    'salary_day',
    'expected_salary',
    'monthly_budget',
    'pay_day_answered',
    'selected_bank_ids',
    'own_esewa_number',
  };

  final Database _db;

  /// Lets the screens reload.
  final void Function()? onRestored;

  Future<Map<String, Object?>> contents() async {
    final settings = await _db.query('settings');
    return {
      'transactions': await _db.query('transactions'),
      'settings': {
        for (final row in settings)
          if (_settingKeys.contains(row['key']))
            row['key'] as String: row['value'],
      },
    };
  }

  /// Adds what is missing and never changes or deletes what is on the phone.
  /// Returns how many payments were added. All of it happens, or none.
  Future<int> restore(Map<String, Object?> contents) async {
    final int added;
    try {
      added = await _db.transaction((txn) async {
        // Only what was here before is compared, so two real payments in the
        // backup are never taken for one another.
        // A copy, because matched rows are taken out of it.
        final here = List.of(await txn.query('transactions'));
        final ids = {for (final row in here) row['id']};
        var count = 0;

        for (final item in contents['transactions'] as List) {
          final row = Map<String, Object?>.from(item as Map);
          if (ids.contains(row['id'])) continue;
          // The same payment, captured separately on this phone.
          final match = here.indexWhere((other) => _samePayment(row, other));
          if (match >= 0) {
            here.removeAt(match);
            continue;
          }
          await txn.insert('transactions', row);
          count++;
        }

        final settings = contents['settings'] as Map;
        for (final key in _settingKeys) {
          final value = settings[key];
          if (value == null) continue;
          await txn.insert('settings', {
            'key': key,
            'value': value as String,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
        return count;
      });
    } catch (_) {
      throw const BackupException('The backup could not be restored.');
    }
    onRestored?.call();
    return added;
  }

  static bool _samePayment(Map<String, Object?> a, Map<String, Object?> b) =>
      a['amount'] == b['amount'] &&
      a['direction'] == b['direction'] &&
      a['bank'] == b['bank'] &&
      a['account_mask'] == b['account_mask'] &&
      ((a['occurred_at'] as int) - (b['occurred_at'] as int)).abs() <= 60000;
}
