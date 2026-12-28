import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/providers/storage_providers.dart';
import 'core/storage/encrypted_database.dart';
import 'core/storage/sqflite_settings_store.dart';
import 'features/app_lock/data/pin_repository.dart';
import 'features/backup/data/backup_store.dart';
import 'features/backup/presentation/providers/backup_providers.dart';
import 'features/capture/data/datasources/background_capture.dart';
import 'features/capture/data/repositories/capture_saver.dart';
import 'features/capture/data/repositories/own_wallet_repository.dart';
import 'features/onboarding/data/consent_repository.dart';
import 'features/onboarding/data/pay_day_repository.dart';
import 'features/onboarding/data/selected_banks_repository.dart';
import 'features/transactions/data/sqflite_transaction_repository.dart';
import 'features/transactions/presentation/providers/transaction_providers.dart';

/// Started by the Android listener with no screen, to save payments even when
/// the app is closed.
@pragma('vm:entry-point')
Future<void> captureMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await EncryptedDatabase.open();
  final store = SqfliteSettingsStore(db);
  await startBackgroundCapture(
    CaptureSaver(
      SqfliteTransactionRepository(db),
      ConsentRepository(store),
      OwnWalletRepository(store),
    ),
  );
}

/// Opens the database, checks what setup is done, then starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = await EncryptedDatabase.open();
  final store = SqfliteSettingsStore(db);
  final hasConsent = await ConsentRepository(store).hasConsent();
  final hasPin = await PinRepository(store).hasPin();
  final hasChosenBanks = await SelectedBanksRepository(store).hasChosen();
  final hasAnsweredPayDay = await PayDayRepository(store).hasAnswered();

  final transactions = SqfliteTransactionRepository(db);
  if (defaultTargetPlatform == TargetPlatform.android) {
    // The background capture saves; this only tells the screens to reload.
    const EventChannel(
      'paisapatri/saved',
    ).receiveBroadcastStream().listen((_) => transactions.refresh());
  }

  runApp(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        transactionRepositoryProvider.overrideWithValue(transactions),
        backupStoreProvider.overrideWithValue(
          BackupStore(db, onRestored: transactions.refresh),
        ),
      ],
      child: PaisaPatriApp(
        hasConsent: hasConsent,
        hasPin: hasPin,
        hasChosenBanks: hasChosenBanks,
        hasAnsweredPayDay: hasAnsweredPayDay,
      ),
    ),
  );
}
