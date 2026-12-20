import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/storage/app_database.dart';
import 'package:paisa_patri/features/capture/data/repositories/capture_saver.dart';
import 'package:paisa_patri/features/capture/domain/entities/captured_notification.dart';
import 'package:paisa_patri/features/onboarding/data/consent_repository.dart';
import 'package:paisa_patri/features/transactions/data/sqflite_transaction_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/in_memory_settings_store.dart';

// Made-up messages.
const _debit =
    'Dear Customer, Your 080##11111 has been withdrawn by NPR 250.00 on '
    '05/10/2026 10:11:12, Remarks: eSewa Load 1234567';

CapturedNotification _sms(String text, {String sender = 'Nabil_Alert'}) =>
    CapturedNotification(
      app: 'com.google.android.apps.messaging',
      title: sender,
      text: text,
      postTime: DateTime(2026, 10, 5, 10, 12),
      isSms: true,
    );

void main() {
  late Directory folder;
  late Database db;
  late SqfliteTransactionRepository transactions;
  late ConsentRepository consent;
  late CaptureSaver saver;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('paisapatri_capture');
    await databaseFactory.setDatabasesPath(folder.path);
    db = await AppDatabase.open();
    transactions = SqfliteTransactionRepository(db);
    consent = ConsentRepository(InMemorySettingsStore());
    await consent.saveConsent(DateTime(2026));
    saver = CaptureSaver(transactions, consent);
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  test('saves the fields read from a bank SMS', () async {
    expect(await saver.save(_sms(_debit)), CaptureOutcome.saved);

    final saved = (await transactions.loadAll()).single;
    expect(saved.amount, -250);
    expect(saved.bank, 'Nabil Bank');
    expect(saved.category, 'Wallet Load');
    expect(saved.title, 'eSewa Load 1234567');
    expect(saved.accountMask, '080##11111');
    expect(saved.date, DateTime(2026, 10, 5, 10, 11, 12));
  });

  test('the message itself is not in the database', () async {
    await saver.save(_sms(_debit));

    final row = (await db.query('transactions')).single;
    expect(row.values, isNot(contains(_debit)));
  });

  test('the same alert twice is saved once', () async {
    await saver.save(_sms(_debit));

    expect(await saver.save(_sms(_debit)), CaptureOutcome.duplicate);
    expect(await transactions.loadAll(), hasLength(1));
  });

  test('a deleted payment does not come back', () async {
    await saver.save(_sms(_debit));
    await transactions.delete((await transactions.loadAll()).single.id!);

    expect(await saver.save(_sms(_debit)), CaptureOutcome.duplicate);
    expect(await transactions.loadAll(), isEmpty);
  });

  test('a different amount is a different payment', () async {
    await saver.save(_sms(_debit));

    final other = _debit.replaceAll('250.00', '300.00');
    expect(await saver.save(_sms(other)), CaptureOutcome.saved);
  });

  test('adverts and OTPs are not saved', () async {
    for (final text in [
      'Get a data pack for only Rs 99 today!',
      'Use OTP 123456 to confirm payment of NPR 500.00',
    ]) {
      expect(await saver.save(_sms(text)), CaptureOutcome.ignored);
    }
    expect(await transactions.loadAll(), isEmpty);
  });

  test('nothing is saved without consent', () async {
    saver = CaptureSaver(
      transactions,
      ConsentRepository(InMemorySettingsStore()),
    );

    expect(await saver.save(_sms(_debit)), CaptureOutcome.ignored);
    expect(await transactions.loadAll(), isEmpty);
  });

  test('tells listeners when something is saved', () async {
    final changed = expectLater(transactions.changes, emits(null));

    await saver.save(_sms(_debit));
    await changed;
  });
}
