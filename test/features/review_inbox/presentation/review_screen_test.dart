import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/review_inbox/presentation/screens/review_screen.dart';
import 'package:paisa_patri/features/review_inbox/presentation/widgets/review_item_card.dart';
import 'package:paisa_patri/features/transactions/domain/entities/transaction.dart';
import 'package:paisa_patri/features/transactions/domain/repositories/transaction_repository.dart';

class _Fake implements TransactionRepository {
  _Fake(this.list);

  final List<Transaction> list;
  final _changes = StreamController<void>.broadcast();

  @override
  Future<List<Transaction>> loadAll() async => [...list];

  @override
  Future<String> save(Transaction transaction) async {
    list[list.indexWhere((t) => t.id == transaction.id)] = transaction;
    _changes.add(null);
    return transaction.id!;
  }

  @override
  Future<bool> hasMatch(Transaction transaction) async => false;

  @override
  Stream<void> get changes => _changes.stream;
}

Transaction _t(String id, {bool needsReview = true}) => Transaction(
  id: id,
  title: 'Item $id',
  category: 'Uncategorised',
  amount: -100,
  date: DateTime(2026, 10, 15),
  needsReview: needsReview,
  reviewReason: 'Made-up reason',
);

Future<void> _show(WidgetTester tester, _Fake repository) async {
  await tester.pumpWidget(
    MaterialApp(home: ReviewScreen(repository: repository)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists only the items that need review', (tester) async {
    await _show(tester, _Fake([_t('a'), _t('b', needsReview: false)]));

    expect(find.byType(ReviewItemCard), findsOneWidget);
    expect(find.text('Item a'), findsOneWidget);
    expect(find.text('Made-up reason'), findsOneWidget);
  });

  testWidgets('picking a category saves it and clears the item', (
    tester,
  ) async {
    final repository = _Fake([_t('a')]);
    await _show(tester, repository);

    await tester.tap(find.text('Pick category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Groceries'));
    await tester.pumpAndSettle();

    expect(repository.list.single.category, 'Groceries');
    expect(repository.list.single.needsReview, isFalse);
    expect(find.text('Nothing to review.'), findsOneWidget);
  });

  testWidgets('Skip moves the item to the bottom', (tester) async {
    await _show(tester, _Fake([_t('a'), _t('b')]));

    await tester.tap(find.text('Skip').first);
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Item b')).dy,
      lessThan(tester.getTopLeft(find.text('Item a')).dy),
    );
  });
}
