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
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(InMemorySettingsStore()),
      ],
      child: PaisaPatriApp(hasConsent: hasConsent, hasPin: hasPin),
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

  testWidgets('first run goes Welcome, Notification access, Choose banks, PIN',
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
    expect(find.text('Create a 4-digit PIN'), findsOneWidget);
  });

  testWidgets('agreed but no PIN yet: splash leads to Create PIN',
      (tester) async {
    await _startApp(tester, hasConsent: true, hasPin: false);
    expect(find.text('Create a 4-digit PIN'), findsOneWidget);
  });

  testWidgets('set up already: splash leads to Enter PIN', (tester) async {
    await _startApp(tester, hasConsent: true, hasPin: true);
    expect(find.text('Enter your PIN'), findsOneWidget);
    expect(find.text('Welcome to PaisaPatri'), findsNothing);
  });
}
