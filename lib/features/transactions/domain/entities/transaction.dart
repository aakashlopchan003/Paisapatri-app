/// One transaction stored by the app.
/// The raw SMS or notification text is never kept on this object.
class Transaction {
  const Transaction({
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });

  final String title;

  /// One of the 27 exact names in docs/data-schema.md.
  final String category;

  /// Positive means money in. Negative means money out.
  final double amount;

  final DateTime date;
}
