import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/transactions/domain/entities/transaction.dart';
import 'package:paisa_patri/features/transactions/domain/month_view.dart';

Transaction _t(double amount, String category, DateTime date) => Transaction(
  title: category,
  category: category,
  amount: amount,
  date: date,
);

void main() {
  final list = [
    _t(-20, 'Wallet Load', DateTime(2027, 1, 1, 14)),
    _t(20, 'Wallet Load', DateTime(2027, 1, 1, 14, 1)),
    _t(-250, 'Food & Dining', DateTime(2027, 1, 2, 9)),
    _t(500, 'Transfer', DateTime(2027, 1, 2, 10)),
    _t(-99, 'Groceries', DateTime(2026, 12, 31)),
  ];
  MonthView view([FlowFilter filter = FlowFilter.all]) =>
      MonthView.from(list, month: DateTime(2027), filter: filter);

  test('totals leave out wallet loads and other months', () {
    expect(view().spent, 250);
    expect(view().received, 500);
  });

  test('days and rows are newest first', () {
    final days = view().days;

    expect(days.map((d) => d.day.day), [2, 1]);
    expect(days.first.items.map((t) => t.amount), [500, -250]);
    expect(days.map((d) => d.total), [250, 0]);
  });

  test('money out and money in hide wallet loads', () {
    expect(view(FlowFilter.moneyOut).days.single.items.single.amount, -250);
    expect(view(FlowFilter.moneyIn).days.single.items.single.amount, 500);
    expect(view(FlowFilter.moneyIn).days.single.total, 500);
  });
}
