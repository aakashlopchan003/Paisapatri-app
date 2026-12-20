import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/providers/storage_providers.dart';
import 'core/storage/app_database.dart';
import 'core/storage/sqflite_settings_store.dart';
import 'features/app_lock/data/pin_repository.dart';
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

  runApp(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        transactionRepositoryProvider.overrideWithValue(
          SqfliteTransactionRepository(db),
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
