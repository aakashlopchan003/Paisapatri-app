import '../../dashboard/domain/monthly_spending.dart';
import 'entities/transaction.dart';

/// Which rows the Transactions tab lists.
enum FlowFilter { all, moneyOut, moneyIn }

/// The transactions of one day, newest first.
class DayGroup {
  const DayGroup(this.day, this.items, this.total);

  final DateTime day;
  final List<Transaction> items;

  /// Spending that day, or money received when showing money in.
  final double total;
}

/// What the Transactions tab shows for one calendar month.
class MonthView {
  const MonthView._(this.spent, this.received, this.days);

  /// [month] is any date inside the wanted month.
  factory MonthView.from(
    List<Transaction> transactions, {
    required DateTime month,
    FlowFilter filter = FlowFilter.all,
  }) {
    final inMonth =
        transactions
            .where(
              (t) => t.date.year == month.year && t.date.month == month.month,
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    final byDay = <DateTime, List<Transaction>>{};
    for (final t in inMonth.where((t) => _shows(t, filter))) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      (byDay[day] ??= []).add(t);
    }
    final counts = filter == FlowFilter.moneyIn
        ? _isReceived
        : MonthlySpending.isSpending;

    return MonthView._(
      _sum(inMonth.where(MonthlySpending.isSpending)),
      _sum(inMonth.where(_isReceived)),
      [
        for (final entry in byDay.entries)
          DayGroup(entry.key, entry.value, _sum(entry.value.where(counts))),
      ],
    );
  }

  /// A wallet load is the user's own money, so it is in "All" only.
  static bool _shows(Transaction t, FlowFilter filter) => switch (filter) {
    FlowFilter.all => true,
    FlowFilter.moneyOut => t.amount < 0 && t.category != 'Wallet Load',
    FlowFilter.moneyIn => _isReceived(t),
  };

  static bool _isReceived(Transaction t) =>
      t.amount > 0 && t.category != 'Wallet Load';

  /// Added in paisa, so decimals do not drift.
  static double _sum(Iterable<Transaction> items) =>
      items.fold(0, (sum, t) => sum + (t.amount.abs() * 100).round()) / 100;

  final double spent;
  final double received;
  final List<DayGroup> days;
}
