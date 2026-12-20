import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/capture/data/datasources/notification_access.dart';
import 'package:paisa_patri/features/capture/presentation/providers/capture_providers.dart';
import 'package:paisa_patri/features/onboarding/presentation/screens/notification_access_screen.dart';

/// Counts the calls instead of opening the phone's settings.
class _FakeAccess extends NotificationAccess {
  _FakeAccess({this.works = true});

  final bool works;
  int opened = 0;

  @override
  Future<bool> openSettings() async {
    opened++;
    return works;
  }
}

Future<void> _open(WidgetTester tester, _FakeAccess access) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [notificationAccessProvider.overrideWithValue(access)],
      child: const MaterialApp(
        home: NotificationAccessScreen(
          next: Scaffold(body: Text('next screen')),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('"Allow access" opens settings and moves on', (tester) async {
    final access = _FakeAccess();
    await _open(tester, access);

    expect(find.text('Allow notification access'), findsOneWidget);
    expect(find.text('Why it is needed'), findsOneWidget);
    expect(find.text('Only money messages'), findsOneWidget);
    expect(find.text('You stay in control'), findsOneWidget);
    expect(find.text('next screen'), findsNothing);

    await tester.tap(find.text('Allow access'));
    await tester.pumpAndSettle();

    expect(access.opened, 1);
    expect(find.text('next screen'), findsOneWidget);
  });

  testWidgets('says so if settings cannot open', (tester) async {
    await _open(tester, _FakeAccess(works: false));

    await tester.tap(find.text('Allow access'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not open settings'), findsOneWidget);
    expect(find.text('next screen'), findsOneWidget);
  });

  testWidgets('"Not now" moves on without opening settings', (tester) async {
    final access = _FakeAccess();
    await _open(tester, access);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(access.opened, 0);
    expect(find.text('next screen'), findsOneWidget);
  });
}
