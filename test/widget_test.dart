import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/app/app.dart';
import 'package:paisa_patri/shared/widgets/paisapatri_logo.dart';

void main() {
  testWidgets('shows the logo', (tester) async {
    await tester.pumpWidget(const PaisaPatriApp());
    // The real app starts at the splash, which shows the logo.
    expect(find.byType(PaisaPatriLogo), findsOneWidget);
    // Let the two-second splash timer finish so the test ends cleanly.
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}
