/// One transaction stored by the app.
/// The raw SMS or notification text is never kept on this object.
class Transaction {
  const Transaction({
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.id,
    this.bank,
    this.remark,
    this.myNote,
    this.needsReview = false,
    this.accountMask,
    this.reviewReason,
  });

  /// Empty until the transaction is saved for the first time.
  final String? id;

  final String title;

  /// One of the 27 exact names in docs/data-schema.md.
  final String category;

  /// Positive means money in. Negative means money out.
  final double amount;

  final DateTime date;

  final String? bank;
  final String? remark;
  final String? myNote;
  final bool needsReview;

  /// The account as the bank masked it.
  final String? accountMask;
  final String? reviewReason;
}
