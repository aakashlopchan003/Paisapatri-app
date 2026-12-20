import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/providers/storage_providers.dart';
import 'core/storage/app_database.dart';
import 'core/storage/sqflite_settings_store.dart';
import 'features/app_lock/data/pin_repository.dart';
import 'features/capture/data/datasources/capture_log.dart';
import 'features/capture/data/datasources/notification_stream.dart';
import 'features/capture/data/repositories/capture_saver.dart';
import 'features/onboarding/data/consent_repository.dart';
import 'features/onboarding/data/pay_day_repository.dart';
import 'features/onboarding/data/selected_banks_repository.dart';
import 'features/transactions/data/sqflite_transaction_repository.dart';
import 'features/transactions/presentation/providers/transaction_providers.dart';

/// Opens the database, checks what setup is done, then starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = await AppDatabase.open();
  final store = SqfliteSettingsStore(db);
  final hasConsent = await ConsentRepository(store).hasConsent();
  final hasPin = await PinRepository(store).hasPin();
  final hasChosenBanks = await SelectedBanksRepository(store).hasChosen();
  final hasAnsweredPayDay = await PayDayRepository(store).hasAnswered();

  final transactions = SqfliteTransactionRepository(db);
  if (defaultTargetPlatform == TargetPlatform.android) {
    final saver = CaptureSaver(transactions, ConsentRepository(store));
    // asyncMap saves one at a time, so a repeat cannot slip past the check.
    const NotificationStream().notifications
        .asyncMap((notification) async {
          final outcome = await saver.save(notification);
          if (kDebugMode) {
            debugPrint(describeCapture(notification, outcome.name));
          }
        })
        .listen(null);
  }

  runApp(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        transactionRepositoryProvider.overrideWithValue(transactions),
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
