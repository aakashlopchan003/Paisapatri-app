import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/providers/storage_providers.dart';
import 'package:paisa_patri/features/onboarding/data/consent_repository.dart';
import 'package:paisa_patri/features/onboarding/presentation/screens/welcome_screen.dart';

import '../../../helpers/in_memory_settings_store.dart';

void main() {
  testWidgets('shows the consent points; agreeing saves consent and moves on',
      (tester) async {
    final store = InMemorySettingsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(
          home: WelcomeScreen(next: Scaffold(body: Text('next screen'))),
        ),
      ),
    );

    expect(find.text('Welcome to PaisaPatri'), findsOneWidget);
    expect(find.text('What the app reads'), findsOneWidget);
    expect(find.text('What the app keeps'), findsOneWidget);
    expect(find.text('What it never keeps'), findsOneWidget);
    expect(await ConsentRepository(store).hasConsent(), isFalse);

    await tester.tap(find.text('I agree, continue'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
    expect(await ConsentRepository(store).hasConsent(), isTrue);
    expect(await ConsentRepository(store).consentTime(), isNotNull);
  });
}
