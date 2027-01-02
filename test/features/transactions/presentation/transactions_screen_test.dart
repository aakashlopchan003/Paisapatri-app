import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/transactions/data/sample_transaction_repository.dart';
import 'package:paisa_patri/features/transactions/data/sample_transactions.dart';
import 'package:paisa_patri/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:paisa_patri/shared/widgets/transaction_tile.dart';

void main() {
  testWidgets('groups by day, filters and moves between months', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: TransactionsScreen(
          repository: const SampleTransactionRepository(),
          now: () => DateTime(2026, 12, 2),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Opens on the newest month that has transactions.
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('8 November'), findsOneWidget);
    expect(find.text('Rs. 15,100.50'), findsOneWidget);
    expect(find.text('Rs. 50,000.00'), findsOneWidget);

    await tester.tap(find.text('Money in'));
    await tester.pumpAndSettle();
    expect(
      find.byType(TransactionTile),
      findsNWidgets(SampleTransactions.all.where((t) => t.amount > 0).length),
    );

    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Nothing to show in this month.'), findsOneWidget);
  });

  testWidgets('shows the eight sample transactions', (tester) async {
    // Tall window so every row is built, including the ones below the fold.
    await tester.binding.setSurfaceSize(const Size(400, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: TransactionsScreen(repository: SampleTransactionRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TransactionTile), findsNWidgets(8));
    expect(find.text('Noodle house'), findsOneWidget);
    expect(find.text('Food & Dining'), findsOneWidget);
    expect(find.text('- Rs. 350.00'), findsOneWidget);
    expect(find.text('Office pay'), findsOneWidget);
    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('+ Rs. 42,000.00'), findsOneWidget);
    expect(find.text('Festival bonus'), findsOneWidget);
    expect(find.text('Bonus'), findsOneWidget);
  });
}
