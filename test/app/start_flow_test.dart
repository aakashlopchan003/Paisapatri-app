import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/app/app.dart';
import 'package:paisa_patri/core/providers/storage_providers.dart';

import '../helpers/in_memory_settings_store.dart';

/// Opens the app and waits for the two-second splash to finish.
Future<void> _startApp(
  WidgetTester tester, {
  required bool hasConsent,
  required bool hasPin,
  bool hasChosenBanks = false,
  bool hasAnsweredPayDay = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(InMemorySettingsStore()),
      ],
      child: PaisaPatriApp(
        hasConsent: hasConsent,
        hasPin: hasPin,
        hasChosenBanks: hasChosenBanks,
        hasAnsweredPayDay: hasAnsweredPayDay,
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first time: splash leads to Welcome', (tester) async {
    await _startApp(tester, hasConsent: false, hasPin: false);
    expect(find.text('Welcome to PaisaPatri'), findsOneWidget);
  });

  testWidgets(
    'first run goes Welcome, Notification access, Choose banks, Pay day, PIN',
    (tester) async {
      await _startApp(tester, hasConsent: false, hasPin: false);

      await tester.tap(find.text('I agree, continue'));
      await tester.pumpAndSettle();
      expect(find.text('Allow notification access'), findsOneWidget);

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Choose your banks'), findsOneWidget);

      await tester.tap(find.text('eSewa'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('When do you get paid?'), findsOneWidget);

      await tester.tap(find.text('Skip for now'));
      await tester.pumpAndSettle();
      expect(find.text('Create a 4-digit PIN'), findsOneWidget);
    },
  );

  testWidgets('agreed, banks and pay day done, no PIN: splash leads to PIN', (
    tester,
  ) async {
    await _startApp(
      tester,
      hasConsent: true,
      hasPin: false,
      hasChosenBanks: true,
      hasAnsweredPayDay: true,
    );
    expect(find.text('Create a 4-digit PIN'), findsOneWidget);
  });

  testWidgets('agreed but quit before banks: resumes at notification access', (
    tester,
  ) async {
    await _startApp(tester, hasConsent: true, hasPin: false);
    expect(find.text('Allow notification access'), findsOneWidget);
  });

  testWidgets('banks done but pay day not answered: resumes at Pay day', (
    tester,
  ) async {
    await _startApp(
      tester,
      hasConsent: true,
      hasPin: false,
      hasChosenBanks: true,
    );
    expect(find.text('When do you get paid?'), findsOneWidget);
  });

  testWidgets('after making a PIN comes the Done screen', (tester) async {
    await _startApp(
      tester,
      hasConsent: true,
      hasPin: false,
      hasChosenBanks: true,
      hasAnsweredPayDay: true,
    );
    await tester.enterText(find.byType(TextField), '2468');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '2468');
    await tester.pumpAndSettle();

    expect(find.text("You're all set"), findsOneWidget);
    expect(find.text('Go to Home'), findsOneWidget);
  });

  testWidgets('set up already: splash leads to Enter PIN', (tester) async {
    await _startApp(tester, hasConsent: true, hasPin: true);
    expect(find.text('Enter your PIN'), findsOneWidget);
    expect(find.text('Welcome to PaisaPatri'), findsNothing);
  });
}
