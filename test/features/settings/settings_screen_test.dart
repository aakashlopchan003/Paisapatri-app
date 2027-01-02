import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/providers/storage_providers.dart';
import 'package:paisa_patri/features/capture/data/datasources/notification_access.dart';
import 'package:paisa_patri/features/capture/presentation/providers/capture_providers.dart';
import 'package:paisa_patri/features/settings/presentation/screens/settings_screen.dart';
import 'package:paisa_patri/features/transactions/data/sample_transaction_repository.dart';
import 'package:paisa_patri/features/transactions/presentation/providers/transaction_providers.dart';

import '../../helpers/in_memory_settings_store.dart';

/// Counts the calls instead of opening the phone's settings.
class _FakeAccess extends NotificationAccess {
  int opened = 0;

  @override
  Future<bool> openSettings() async {
    opened++;
    return true;
  }
}

void main() {
  testWidgets('"Notification access" opens the phone settings', (tester) async {
    final access = _FakeAccess();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationAccessProvider.overrideWithValue(access),
          settingsStoreProvider.overrideWithValue(InMemorySettingsStore()),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    await tester.tap(find.text('Notification access'));
    await tester.pumpAndSettle();

    expect(access.opened, 1);
  });

  testWidgets('sets and removes the monthly budget', (tester) async {
    final store = InMemorySettingsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    Future<void> enter(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Monthly budget'));
    await tester.pumpAndSettle();
    await enter('0');
    expect(find.text('Type a number, like 30000'), findsOneWidget);
    await enter('30,000');
    expect(find.text('Rs. 30,000.00'), findsOneWidget);

    await tester.tap(find.text('Monthly budget'));
    await tester.pumpAndSettle();
    await enter('');
    expect(find.textContaining('Set a limit'), findsOneWidget);
  });

  testWidgets('saves a valid eSewa number and refuses a short one', (
    tester,
  ) async {
    final store = InMemorySettingsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(store),
          transactionRepositoryProvider.overrideWithValue(
            SampleTransactionRepository(),
          ),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    await tester.tap(find.text('My wallet number'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '98000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter 10 digits starting with 9'), findsOneWidget);
    expect(store.values, isEmpty);

    await tester.enterText(find.byType(TextField), '9800000123');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.values.values, contains('9800000123'));
    expect(find.text('9800000123'), findsOneWidget);
  });
}
