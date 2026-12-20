import 'dart:async';
import 'dart:math';

import 'package:sqflite/sqflite.dart';

import '../domain/entities/transaction.dart' as entity;
import '../domain/repositories/transaction_repository.dart';

/// Saves and loads transactions in the `transactions` table.
class SqfliteTransactionRepository implements TransactionRepository {
  SqfliteTransactionRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _table = 'transactions';

  final Database _db;
  final DateTime Function() _now;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  /// Call when the background capture has saved something, so screens reload.
  void refresh() => _changes.add(null);

  /// The same amount at the same bank and account within a minute is the
  /// same payment, shown twice.
  @override
  Future<bool> hasMatch(entity.Transaction transaction) async {
    final time = transaction.date.millisecondsSinceEpoch;
    const window = 60 * 1000;
    final rows = await _db.query(
      _table,
      columns: ['id'],
      where:
          'amount = ? AND direction = ? AND occurred_at BETWEEN ? AND ? '
          'AND (bank IS NULL OR ? = \'\' OR bank = ?) '
          'AND (account_mask IS NULL OR ? = \'\' OR account_mask = ?)',
      whereArgs: [
        (transaction.amount.abs() * 100).round(),
        transaction.amount < 0 ? 'out' : 'in',
        time - window,
        time + window,
        transaction.bank ?? '',
        transaction.bank ?? '',
        transaction.accountMask ?? '',
        transaction.accountMask ?? '',
      ],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Every transaction that is not deleted, newest first.
  @override
  Future<List<entity.Transaction>> loadAll() async {
    final rows = await _db.query(
      _table,
      where: 'deleted_at IS NULL',
      orderBy: 'occurred_at DESC',
    );
    return rows.map(_fromRow).toList();
  }

  /// Columns not listed here keep their saved values.
  @override
  Future<String> save(entity.Transaction transaction) async {
    final id = transaction.id ?? _newId();
    final now = _now().millisecondsSinceEpoch;
    final values = <String, Object?>{
      'occurred_at': transaction.date.millisecondsSinceEpoch,
      'amount': (transaction.amount.abs() * 100).round(),
      'direction': transaction.amount < 0 ? 'out' : 'in',
      'bank': transaction.bank,
      'merchant': transaction.title,
      'remark': transaction.remark,
      'my_note': transaction.myNote,
      'category': transaction.category,
      'needs_review': transaction.needsReview ? 1 : 0,
      'account_mask': transaction.accountMask,
      'review_reason': transaction.reviewReason,
      'updated_at': now,
    };

    final changed = await _db.update(
      _table,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (changed == 0) {
      await _db.insert(_table, {...values, 'id': id, 'created_at': now});
    }
    _changes.add(null);
    return id;
  }

  /// Hides the transaction but keeps the row, so sync can pass it on.
  Future<void> delete(String id) async {
    final now = _now().millisecondsSinceEpoch;
    await _db.update(
      _table,
      {'deleted_at': now, 'updated_at': now},
      where: 'id = ?',
      whereArgs: [id],
    );
    _changes.add(null);
  }

  entity.Transaction _fromRow(Map<String, Object?> row) {
    final rupees = (row['amount'] as int) / 100;
    return entity.Transaction(
      id: row['id'] as String,
      title: row['merchant'] as String? ?? '',
      category: row['category'] as String,
      amount: row['direction'] == 'out' ? -rupees : rupees,
      date: DateTime.fromMillisecondsSinceEpoch(row['occurred_at'] as int),
      bank: row['bank'] as String?,
      remark: row['remark'] as String?,
      myNote: row['my_note'] as String?,
      needsReview: row['needs_review'] == 1,
      accountMask: row['account_mask'] as String?,
      reviewReason: row['review_reason'] as String?,
    );
  }

  /// A random (version 4) UUID, so two phones never make the same id.
  static String _newId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
