import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/storage/app_database.dart';
import 'package:paisa_patri/features/transactions/data/sqflite_transaction_repository.dart';
import 'package:paisa_patri/features/transactions/domain/entities/transaction.dart'
    as entity;
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

entity.Transaction sample({
  String? id,
  String title = 'Bhatbhateni',
  double amount = -1250.50,
  DateTime? date,
}) => entity.Transaction(
  id: id,
  title: title,
  category: 'Groceries',
  amount: amount,
  date: date ?? DateTime(2026, 12, 1, 10, 30),
  bank: 'eSewa',
  needsReview: true,
);

void main() {
  late Directory folder;
  late Database db;
  late SqfliteTransactionRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('paisapatri_test');
    await databaseFactory.setDatabasesPath(folder.path);
    db = await AppDatabase.open();
    repository = SqfliteTransactionRepository(db);
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  test('a saved transaction loads with the same values', () async {
    final id = await repository.save(sample());

    final loaded = (await repository.loadAll()).single;
    expect(loaded.id, id);
    expect(loaded.title, 'Bhatbhateni');
    expect(loaded.category, 'Groceries');
    expect(loaded.amount, -1250.50);
    expect(loaded.date, DateTime(2026, 12, 1, 10, 30));
    expect(loaded.bank, 'eSewa');
    expect(loaded.needsReview, isTrue);
  });

  test('lists the newest first', () async {
    await repository.save(sample(title: 'Old', date: DateTime(2026, 11, 1)));
    await repository.save(sample(title: 'New', date: DateTime(2026, 12, 1)));

    final titles = (await repository.loadAll()).map((t) => t.title);
    expect(titles, ['New', 'Old']);
  });

  test('saving with the same id changes the row', () async {
    final id = await repository.save(sample());
    await repository.save(sample(id: id, amount: 500));

    expect((await repository.loadAll()).single.amount, 500);
  });

  test('a deleted transaction is hidden but kept', () async {
    final id = await repository.save(sample());
    await repository.delete(id);

    expect(await repository.loadAll(), isEmpty);
    final rows = await db.query('transactions');
    expect(rows.single['deleted_at'], isNotNull);
  });

  test('upgrading from version 1 adds the table and keeps settings', () async {
    await db.close();
    await deleteDatabase(join(folder.path, AppDatabase.fileName));
    final old = await openDatabase(
      join(folder.path, AppDatabase.fileName),
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
        await db.insert('settings', {'key': 'consent', 'value': 'yes'});
      },
    );
    await old.close();

    db = await AppDatabase.open();

    expect((await db.query('settings')).single['value'], 'yes');
    expect(await db.query('transactions'), isEmpty);
  });
}
