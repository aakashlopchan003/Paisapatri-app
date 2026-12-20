import 'bank_result.dart';
import 'direction_result.dart';

enum MessageChannel { sms, notification }

enum DateSource { text, postTime }

/// The fields read from one message. The message itself is never kept.
class ParsedMessage {
  const ParsedMessage({
    required this.isTransaction,
    required this.channel,
    required this.amount,
    required this.direction,
    required this.date,
    required this.dateSource,
    required this.account,
    required this.bank,
    required this.remark,
    required this.remarkMaybeTruncated,
    required this.category,
    required this.categoryRule,
    required this.needsReview,
    required this.reviewReasons,
  });

  /// False for OTPs, login alerts and balance-only messages.
  final bool isTransaction;
  final MessageChannel channel;

  /// In rupees, always positive. [direction] says which way it went.
  final double? amount;
  final DirectionResult direction;
  final DateTime? date;
  final DateSource? dateSource;
  final String? account;
  final BankResult? bank;
  final String? remark;
  final bool remarkMaybeTruncated;
  final String category;
  final String categoryRule;
  final bool needsReview;
  final List<String> reviewReasons;
}
