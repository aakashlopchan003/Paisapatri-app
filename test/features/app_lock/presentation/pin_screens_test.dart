import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/providers/storage_providers.dart';
import 'package:paisa_patri/features/app_lock/data/pin_repository.dart';
import 'package:paisa_patri/features/app_lock/presentation/screens/create_pin_screen.dart';
import 'package:paisa_patri/features/app_lock/presentation/screens/enter_pin_screen.dart';

import '../../../helpers/in_memory_settings_store.dart';

const _next = Scaffold(body: Text('next screen'));

Future<void> _open(
  WidgetTester tester,
  InMemorySettingsStore store,
  Widget screen,
) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [settingsStoreProvider.overrideWithValue(store)],
      child: MaterialApp(home: screen),
    ),
  );
}

Future<void> _type(WidgetTester tester, String pin) async {
  await tester.enterText(find.byType(TextField), pin);
  await tester.pumpAndSettle();
}

void main() {
  group('Create PIN', () {
    testWidgets('same PIN twice saves it and moves on', (tester) async {
      final store = InMemorySettingsStore();
      await _open(tester, store, const CreatePinScreen(next: _next));

      expect(find.text('Create a 4-digit PIN'), findsOneWidget);
      await _type(tester, '2468');
      expect(find.text('Enter it again'), findsOneWidget);
      await _type(tester, '2468');

      expect(find.text('next screen'), findsOneWidget);
      expect(await PinRepository(store).checkPin('2468'), isTrue);
    });

    testWidgets('different PINs show a message and save nothing',
        (tester) async {
      final store = InMemorySettingsStore();
      await _open(tester, store, const CreatePinScreen(next: _next));

      await _type(tester, '2468');
      await _type(tester, '1357');

      expect(find.text('The PINs did not match. Start again.'),
          findsOneWidget);
      expect(find.text('Create a 4-digit PIN'), findsOneWidget);
      expect(find.text('next screen'), findsNothing);
      expect(await PinRepository(store).hasPin(), isFalse);
    });
  });

  group('Enter PIN', () {
    testWidgets('wrong PIN shows a message, right PIN opens the app',
        (tester) async {
      final store = InMemorySettingsStore();
      await PinRepository(store).savePin('2468');
      await _open(tester, store, const EnterPinScreen(next: _next));

      await _type(tester, '1111');
      expect(find.text('Wrong PIN, try again.'), findsOneWidget);
      expect(find.text('next screen'), findsNothing);

      await _type(tester, '2468');
      expect(find.text('next screen'), findsOneWidget);
    });
  });
}
