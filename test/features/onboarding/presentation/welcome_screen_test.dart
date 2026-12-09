import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/onboarding/presentation/screens/welcome_screen.dart';

void main() {
  testWidgets('shows the consent points, then moves on when agreed',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WelcomeScreen(next: Scaffold(body: Text('next screen'))),
      ),
    );

    expect(find.text('Welcome to PaisaPatri'), findsOneWidget);
    expect(find.text('What the app reads'), findsOneWidget);
    expect(find.text('What the app keeps'), findsOneWidget);
    expect(find.text('What it never keeps'), findsOneWidget);
    expect(find.text('next screen'), findsNothing);

    await tester.tap(find.text('I agree, continue'));
    await tester.pumpAndSettle();

    expect(find.text('next screen'), findsOneWidget);
    expect(find.text('Welcome to PaisaPatri'), findsNothing);
  });
}
