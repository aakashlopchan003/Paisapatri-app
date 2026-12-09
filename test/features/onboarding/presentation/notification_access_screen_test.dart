import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/onboarding/presentation/screens/notification_access_screen.dart';

Future<void> _open(WidgetTester tester) {
  return tester.pumpWidget(
    const MaterialApp(
      home: NotificationAccessScreen(next: Scaffold(body: Text('next screen'))),
    ),
  );
}

void main() {
  testWidgets('explains why, and "Allow access" moves on', (tester) async {
    await _open(tester);

    expect(find.text('Allow notification access'), findsOneWidget);
    expect(find.text('Why it is needed'), findsOneWidget);
    expect(find.text('Only money messages'), findsOneWidget);
    expect(find.text('You stay in control'), findsOneWidget);
    expect(find.text('next screen'), findsNothing);

    await tester.tap(find.text('Allow access'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
  });

  testWidgets('"Not now" also moves on', (tester) async {
    await _open(tester);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
  });
}
