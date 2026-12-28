import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/dashboard/domain/monthly_spending.dart';
import 'package:paisa_patri/features/dashboard/presentation/widgets/summary_card.dart';
import 'package:paisa_patri/features/transactions/domain/entities/transaction.dart';

final _now = DateTime(2026, 10, 15);

Transaction _t(
  double amount, {
  String? bank = 'Nabil Bank',
  String category = 'Groceries',
  DateTime? date,
  bool needsReview = false,
}) => Transaction(
  title: 'Made up',
  category: category,
  amount: amount,
  date: date ?? _now,
  bank: bank,
  needsReview: needsReview,
);

double _total(List<Transaction> list, [SourceFilter f = SourceFilter.all]) =>
    MonthlySpending.from(list, now: _now, filter: f).total;

void main() {
  test('wallet loads and savings are not counted', () {
    expect(
      _total([
        _t(-100),
        _t(-500, category: 'Wallet Load'),
        _t(-900, category: 'Savings & Investment'),
      ]),
      100,
    );
  });

  test('cash and money sent to a person are counted', () {
    expect(
      _total([
        _t(-100, category: 'Cash Withdrawal'),
        _t(-200, category: 'Transfer'),
      ]),
      300,
    );
  });

  test('bank and wallet add up to all', () {
    final list = [_t(-0.1), _t(-0.2, bank: 'eSewa')];

    expect(_total(list, SourceFilter.bank), 0.1);
    expect(_total(list, SourceFilter.wallet), 0.2);
    expect(_total(list), 0.3);
  });

  test('an unknown source counts in all only', () {
    final list = [_t(-100, bank: null)];

    expect(_total(list), 100);
    expect(_total(list, SourceFilter.bank), 0);
    expect(_total(list, SourceFilter.wallet), 0);
  });

  test('other months and money in are left out', () {
    expect(
      _total([
        _t(-100, date: DateTime(2026, 9, 30)),
        _t(-100, date: DateTime(2025, 10, 15)),
        _t(5000),
      ]),
      0,
    );
  });

  test('counts the items to review among those in the total', () {
    final spending = MonthlySpending.from([
      _t(-100, needsReview: true),
      _t(5000, needsReview: true),
    ], now: _now);

    expect(spending.toReview, 1);
  });

  test('no transactions gives zero and no recent rows', () {
    final spending = MonthlySpending.from(const [], now: _now);

    expect(spending.total, 0);
    expect(spending.recent, isEmpty);
  });

  test('writes amounts in lakh style', () {
    expect(SummaryCard.rupees(0), 'Rs. 0.00');
    expect(SummaryCard.rupees(1581.9), 'Rs. 1,581.90');
    expect(SummaryCard.rupees(12345678), 'Rs. 1,23,45,678.00');
  });
}
