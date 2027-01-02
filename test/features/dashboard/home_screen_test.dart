import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/dashboard/presentation/screens/home_screen.dart';
import 'package:paisa_patri/features/transactions/domain/entities/transaction.dart';
import 'package:paisa_patri/features/transactions/domain/repositories/transaction_repository.dart';

class _Fake implements TransactionRepository {
  final list = <Transaction>[];
  final _changes = StreamController<void>.broadcast();

  @override
  Future<List<Transaction>> loadAll() async => [...list];

  @override
  Future<String> save(Transaction transaction) async {
    list.insert(0, transaction);
    _changes.add(null);
    return 'id';
  }

  @override
  Future<bool> hasMatch(Transaction transaction) async => false;

  @override
  Stream<void> get changes => _changes.stream;
}

Transaction _t(String title, double amount, String bank) => Transaction(
  title: title,
  category: 'Groceries',
  amount: amount,
  date: DateTime(2026, 10, 15),
  bank: bank,
);

void main() {
  testWidgets('shows what is left of the budget, from all sources', (
    tester,
  ) async {
    final repository = _Fake();
    await repository.save(_t('Shop', -100, 'Nabil Bank'));
    await repository.save(_t('Tea', -50, 'eSewa'));
    Future<void> show(double? budget) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            repository: repository,
            budget: budget,
            now: () => DateTime(2026, 10, 20),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show(null);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await show(1000);
    const left = 'Rs. 850.00 left of Rs. 1,000.00 budget';
    expect(find.text(left), findsOneWidget);
    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(find.text(left), findsOneWidget);

    await show(120);
    expect(find.text('Rs. 30.00 over your Rs. 120.00 budget'), findsOneWidget);
  });

  testWidgets('shows the empty state, then updates and filters', (
    tester,
  ) async {
    final repository = _Fake();
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          repository: repository,
          now: () => DateTime(2026, 10, 20),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No transactions yet'), findsOneWidget);

    await repository.save(_t('Shop', -100, 'Nabil Bank'));
    await repository.save(_t('Tea', -50, 'eSewa'));
    await tester.pumpAndSettle();
    expect(find.text('Rs. 150.00'), findsOneWidget);

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Rs. 50.00'), findsOneWidget);
    expect(find.text('Shop'), findsNothing);
  });
}
