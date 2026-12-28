import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/storage/app_database.dart';
import 'package:paisa_patri/core/storage/sqflite_settings_store.dart';
import 'package:paisa_patri/features/backup/data/backup_codec.dart';
import 'package:paisa_patri/features/backup/data/backup_store.dart';
import 'package:paisa_patri/features/transactions/data/sqflite_transaction_repository.dart';
import 'package:paisa_patri/features/transactions/domain/entities/transaction.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

Transaction _t(double amount, {int minute = 0}) => Transaction(
  title: 'Made up',
  category: 'Groceries',
  amount: amount,
  date: DateTime(2026, 10, 5, 10, minute),
  bank: 'Nabil Bank',
);

void main() {
  late Directory folder;
  late Database db;
  late SqfliteTransactionRepository transactions;
  late SqfliteSettingsStore settings;
  late BackupStore store;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('paisapatri_backup');
    await databaseFactory.setDatabasesPath(folder.path);
    db = await AppDatabase.open();
    transactions = SqfliteTransactionRepository(db);
    settings = SqfliteSettingsStore(db);
    store = BackupStore(db);
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  test('leaves the PIN and consent out', () async {
    await settings.write('pin_hash', 'secret');
    await settings.write('consent_given_at', '1');
    await settings.write('salary_day', '5');

    expect((await store.contents())['settings'], {'salary_day': '5'});
  });

  test('brings everything back on an empty phone', () async {
    await transactions.save(_t(-100));
    await transactions.save(_t(-100, minute: 1));
    await settings.write('salary_day', '5');
    final backup = await store.contents();
    await db.delete('transactions');
    await db.delete('settings');

    expect(await store.restore(backup), 2);
    expect(await transactions.loadAll(), hasLength(2));
    expect(await settings.read('salary_day'), '5');
  });

  test('restoring twice adds nothing and keeps current values', () async {
    await transactions.save(_t(-100));
    await settings.write('salary_day', '5');
    final backup = await store.contents();
    await settings.write('salary_day', '10');

    expect(await store.restore(backup), 0);
    expect(await settings.read('salary_day'), '10');
  });

  test('the same payment captured again is not added twice', () async {
    await transactions.save(_t(-100));
    final backup = await store.contents();
    await db.delete('transactions');
    await transactions.save(_t(-100));

    expect(await store.restore(backup), 0);
    expect(await transactions.loadAll(), hasLength(1));
  });

  test('a bad row leaves the phone unchanged', () async {
    await transactions.save(_t(-100));
    final good = Map<String, Object?>.of(
      (await db.query('transactions')).single,
    );
    await db.delete('transactions');

    await expectLater(
      store.restore({
        'transactions': [
          good,
          {'id': 'broken'},
        ],
        'settings': <String, Object?>{},
      }),
      throwsA(isA<BackupException>()),
    );
    expect(await transactions.loadAll(), isEmpty);
  });
}
