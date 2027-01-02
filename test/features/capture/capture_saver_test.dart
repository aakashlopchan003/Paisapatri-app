import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/storage/app_database.dart';
import 'package:paisa_patri/features/capture/data/repositories/capture_saver.dart';
import 'package:paisa_patri/features/capture/data/repositories/own_wallet_repository.dart';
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
  late OwnWalletRepository wallet;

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
    wallet = OwnWalletRepository(InMemorySettingsStore());
    saver = CaptureSaver(transactions, consent, wallet);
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

  test('an SMS from an unknown sender is not saved', () async {
    for (final sender in ['Friend', '+9779800000000', 'NABIL BANK']) {
      expect(
        await saver.save(_sms(_debit, sender: sender)),
        CaptureOutcome.ignored,
      );
    }
    expect(await transactions.loadAll(), isEmpty);
  });

  CapturedNotification esewa(String service) => CapturedNotification(
    app: 'com.f1soft.esewa',
    title: service,
    text:
        'Dear Ram,\nYour transaction of Rs. 50.0 for $service has been '
        'successfully completed.\nThank you.\neSewa.',
    postTime: DateTime(2026, 10, 5, 10, 12),
    isSms: false,
  );

  test('an eSewa top-up is money out', () async {
    expect(await saver.save(esewa('Ncell Topup')), CaptureOutcome.saved);

    final saved = (await transactions.loadAll()).single;
    expect(saved.amount, -50);
    expect(saved.bank, 'eSewa');
    expect(saved.title, 'Ncell Topup');
    expect(saved.category, 'Mobile & Internet');
    expect(saved.needsReview, isFalse);
  });

  test('an eSewa payment to an unknown shop goes to review', () async {
    await saver.save(esewa('Deposit Corner'));

    final saved = (await transactions.loadAll()).single;
    expect(saved.amount, -50);
    expect(saved.category, 'Uncategorised');
    expect(saved.needsReview, isTrue);
  });

  test('nothing is saved without consent', () async {
    saver = CaptureSaver(
      transactions,
      ConsentRepository(InMemorySettingsStore()),
      wallet,
    );

    expect(await saver.save(_sms(_debit)), CaptureOutcome.ignored);
    expect(await transactions.loadAll(), isEmpty);
  });

  // The made-up load in [_debit] is to a number starting 1234567, which is
  // not a mobile number, so these use their own.
  String load(String number) =>
      _debit.replaceAll('eSewa Load 1234567', 'eSewa Load $number');

  Future<String> categoryOf(String message) async {
    await saver.save(_sms(message));
    return (await transactions.loadAll()).single.category;
  }

  test('a load to my own number is a wallet load', () async {
    await wallet.saveEsewaNumber('9800000123');

    expect(await categoryOf(load('9800000')), 'Wallet Load');
  });

  test('a load to another number is a transfer', () async {
    await wallet.saveEsewaNumber('9800000123');

    expect(await categoryOf(load('9811111')), 'Transfer');
  });

  test('with no number saved, a load stays a wallet load', () async {
    expect(await categoryOf(load('9811111')), 'Wallet Load');
  });

  test('saving my number corrects the loads already saved', () async {
    await saver.save(_sms(load('9800000')));
    await saver.save(_sms(load('9811111').replaceAll('250.00', '300.00')));
    await wallet.saveEsewaNumber('9800000123');

    expect(await wallet.relabelLoads(transactions), 1);
    final saved = await transactions.loadAll();
    expect(
      {for (final t in saved) t.amount: t.category},
      {-250.0: 'Wallet Load', -300.0: 'Transfer'},
    );

    // A corrected number puts them right again.
    await wallet.saveEsewaNumber('9811111456');
    expect(await wallet.relabelLoads(transactions), 2);
  });

  test('a Khalti load saves the money received in Khalti', () async {
    final bank = _sms(
      _debit.replaceAll('eSewa Load 1234567', 'Load Wallet Khalti'),
    );
    final khalti = CapturedNotification(
      app: 'com.khalti',
      title: 'Fund Received',
      text: 'Rs. 250 has been loaded successfully from Nabil Bank Limited.',
      postTime: DateTime(2026, 10, 5, 10, 11, 20),
      isSms: false,
    );

    expect(await saver.save(bank), CaptureOutcome.saved);
    expect(await saver.save(khalti), CaptureOutcome.saved);
    expect(await saver.save(khalti), CaptureOutcome.duplicate);

    final received = (await transactions.loadAll()).singleWhere(
      (t) => t.bank == 'Khalti',
    );
    expect(received.amount, 250);
    expect(received.category, 'Wallet Load');
    expect(received.needsReview, isFalse);
  });

  test('tells listeners when something is saved', () async {
    final changed = expectLater(transactions.changes, emits(null));

    await saver.save(_sms(_debit));
    await changed;
  });
}
