import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/capture/data/datasources/notification_access.dart';
import 'package:paisa_patri/features/capture/presentation/providers/capture_providers.dart';
import 'package:paisa_patri/features/settings/presentation/screens/settings_screen.dart';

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
        overrides: [notificationAccessProvider.overrideWithValue(access)],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    await tester.tap(find.text('Notification access'));
    await tester.pumpAndSettle();

    expect(access.opened, 1);
  });
}
