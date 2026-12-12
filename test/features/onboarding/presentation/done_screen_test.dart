import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/onboarding/presentation/screens/done_screen.dart';

void main() {
  testWidgets('shows "You\'re all set"; the button opens the next screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DoneScreen(next: Scaffold(body: Text('next screen'))),
      ),
    );

    expect(find.text("You're all set"), findsOneWidget);
    expect(find.text('next screen'), findsNothing);

    await tester.tap(find.text('Go to Home'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
    expect(find.text("You're all set"), findsNothing);
  });
}
