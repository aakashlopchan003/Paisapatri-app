import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/providers/storage_providers.dart';
import 'package:paisa_patri/features/onboarding/data/pay_day_repository.dart';
import 'package:paisa_patri/features/onboarding/presentation/screens/pay_day_screen.dart';

import '../../../helpers/in_memory_settings_store.dart';

Future<void> _open(WidgetTester tester, InMemorySettingsStore store) {
  // A tall test screen, so the whole day grid is on screen.
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [settingsStoreProvider.overrideWithValue(store)],
      child: const MaterialApp(
        home: PayDayScreen(next: Scaffold(body: Text('next screen'))),
      ),
    ),
  );
}

Future<void> _pickDay(WidgetTester tester, int day) async {
  await tester.tap(find.text('$day'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Save is off until a salary day is picked', (tester) async {
    await _open(tester, InMemorySettingsStore());

    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(save.onPressed, isNull);
  });

  testWidgets('saving the day and amounts stores them and moves on', (
    tester,
  ) async {
    final store = InMemorySettingsStore();
    await _open(tester, store);

    await _pickDay(tester, 25);
    await tester.enterText(find.byType(TextField).at(0), '45000');
    await tester.enterText(find.byType(TextField).at(1), '30,000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
    final repo = PayDayRepository(store);
    expect(await repo.salaryDay(), 25);
    expect(await repo.expectedSalary(), 45000);
    expect(await repo.monthlyBudget(), 30000);
  });

  testWidgets('last day of the month can be chosen and saved', (tester) async {
    final store = InMemorySettingsStore();
    await _open(tester, store);

    await tester.tap(find.text('Last day of the month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
    expect(await PayDayRepository(store).salaryDay(), 0);
  });

  testWidgets('a typed amount that is not a number shows an error', (
    tester,
  ) async {
    final store = InMemorySettingsStore();
    await _open(tester, store);

    await _pickDay(tester, 5);
    await tester.enterText(find.byType(TextField).at(0), 'abc');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('Type the amounts as numbers, like 45000.'),
      findsOneWidget,
    );
    expect(find.text('next screen'), findsNothing);
    expect(await PayDayRepository(store).hasPayDay(), isFalse);
  });

  testWidgets('Skip for now moves on and saves nothing', (tester) async {
    final store = InMemorySettingsStore();
    await _open(tester, store);

    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
    expect(await PayDayRepository(store).hasPayDay(), isFalse);
    // Remembered, so the screen is not shown again on the next launch.
    expect(await PayDayRepository(store).hasAnswered(), isTrue);
  });
}
