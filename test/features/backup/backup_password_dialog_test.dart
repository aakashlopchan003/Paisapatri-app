import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/backup/presentation/screens/backup_password_dialog.dart';

void main() {
  testWidgets('the eye button shows and hides both passwords', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: BackupPasswordDialog(isNew: true)),
    );
    List<bool> hidden() => tester
        .widgetList<TextField>(find.byType(TextField))
        .map((field) => field.obscureText)
        .toList();
    expect(hidden(), [true, true]);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(hidden(), [false, false]);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(hidden(), [true, true]);
  });
}
