import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/providers/storage_providers.dart';
import 'package:paisa_patri/features/onboarding/data/selected_banks_repository.dart';
import 'package:paisa_patri/features/onboarding/presentation/screens/choose_banks_screen.dart';

import '../../../helpers/in_memory_settings_store.dart';

Future<void> _open(WidgetTester tester, InMemorySettingsStore store) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [settingsStoreProvider.overrideWithValue(store)],
      child: const MaterialApp(
        home: ChooseBanksScreen(next: Scaffold(body: Text('next screen'))),
      ),
    ),
  );
}

void main() {
  testWidgets('ticked banks are saved and the app moves on', (tester) async {
    final store = InMemorySettingsStore();
    await _open(tester, store);

    expect(find.text('Choose your banks'), findsOneWidget);
    expect(find.text('eSewa'), findsOneWidget);
    expect(find.text('Nabil Bank'), findsOneWidget);

    // Tap in a different order than the list, to check the saved order.
    await tester.tap(find.text('Nabil Bank'));
    await tester.tap(find.text('eSewa'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
    final repo = SelectedBanksRepository(store);
    expect(await repo.loadSelected(), ['esewa', 'nabil']);
  });

  testWidgets('a tick can be removed again', (tester) async {
    final store = InMemorySettingsStore();
    await _open(tester, store);

    await tester.tap(find.text('Khalti'));
    await tester.pump();
    await tester.tap(find.text('Khalti'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(await SelectedBanksRepository(store).loadSelected(), isEmpty);
  });

  testWidgets('continuing with nothing ticked is allowed', (tester) async {
    final store = InMemorySettingsStore();
    await _open(tester, store);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
    final repo = SelectedBanksRepository(store);
    expect(await repo.loadSelected(), isEmpty);
    expect(await repo.hasChosen(), isTrue);
  });
}
