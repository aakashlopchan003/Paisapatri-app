import '../../transactions/domain/entities/transaction.dart';

/// Which money sources Home shows.
enum SourceFilter { all, bank, wallet }

/// What Home shows for the chosen source in the current calendar month.
class MonthlySpending {
  const MonthlySpending._({
    required this.total,
    required this.toReview,
    required this.recent,
  });

  /// [transactions] must be newest first, as the repository returns them.
  factory MonthlySpending.from(
    List<Transaction> transactions, {
    required DateTime now,
    SourceFilter filter = SourceFilter.all,
  }) {
    final shown = transactions.where((t) => _matches(t, filter)).toList();
    final counted = shown.where(
      (t) =>
          isSpending(t) && t.date.year == now.year && t.date.month == now.month,
    );
    // Added in paisa, so decimals do not drift.
    var paisa = 0;
    var toReview = 0;
    for (final t in counted) {
      paisa += (t.amount.abs() * 100).round();
      if (t.needsReview) toReview++;
    }
    return MonthlySpending._(
      total: paisa / 100,
      toReview: toReview,
      recent: shown.take(3).toList(),
    );
  }

  /// Money that left an account but was not spent (DEC-20, DEC-33).
  static const _notSpending = {'Wallet Load', 'Savings & Investment'};

  static const _wallets = {'eSewa', 'Khalti'};

  static bool isSpending(Transaction t) =>
      t.amount < 0 && !_notSpending.contains(t.category);

  /// An unknown source counts in "All" only.
  static bool _matches(Transaction t, SourceFilter filter) => switch (filter) {
    SourceFilter.all => true,
    SourceFilter.wallet => _wallets.contains(t.bank),
    SourceFilter.bank => t.bank != null && !_wallets.contains(t.bank),
  };

  final double total;

  /// How many of the payments in [total] still need a look.
  final int toReview;

  /// The three newest, including ones that are not spending.
  final List<Transaction> recent;
}
