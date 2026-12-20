/// Reads one SMS or wallet notification.
/// Ported from `parse_message` in parser_v3.py (DEC-26).
library;

import '../categoriser/categoriser.dart';
import '../entities/direction_result.dart';
import '../entities/parsed_message.dart';
import 'account_parser.dart';
import 'amount_parser.dart';
import 'bank_parser.dart';
import 'date_parser.dart';
import 'direction_parser.dart';
import 'remark_parser.dart';

final _notTransaction = RegExp(
  r"\b(?:otp|verification code|one[- ]time (?:password|code)|login alert|do not share|don't share)\b",
  caseSensitive: false,
);

/// [postTime] is when the notification arrived. It is used only when the text
/// has no date (eSewa, Khalti). [sender] is the SMS sender or its label.
ParsedMessage parseMessage(String text, {DateTime? postTime, String? sender}) {
  final amount = extractAmount(text);
  final direction = extractDirection(text);
  final textDate = extractDate(text);
  final date = textDate ?? postTime;
  final dateSource = textDate != null
      ? DateSource.text
      : (postTime != null ? DateSource.postTime : null);
  final account = extractAccount(text);
  final bank = extractBank(text, sender: sender);
  final remark = extractRemark(text);
  final channel = bank?.name == 'eSewa'
      ? MessageChannel.notification
      : MessageChannel.sms;

  ParsedMessage result({
    required bool isTransaction,
    required String category,
    required String rule,
    List<String> reasons = const [],
  }) => ParsedMessage(
    isTransaction: isTransaction,
    channel: channel,
    amount: amount,
    direction: direction,
    date: date,
    dateSource: dateSource,
    account: account,
    bank: bank,
    remark: remark,
    remarkMaybeTruncated: remark != null && looksCutShort(remark),
    category: category,
    categoryRule: rule,
    needsReview: reasons.isNotEmpty,
    reviewReasons: reasons,
  );

  // A message with a credit or debit word is never dropped here.
  if (direction.type == null &&
      (_notTransaction.hasMatch(text) || amount == null)) {
    return result(
      isTransaction: false,
      category: 'Uncategorised',
      rule: 'not-a-transaction',
    );
  }

  final category = categorise(
    text,
    bank: bank?.name,
    remark: remark,
    type: direction.type,
    direction: direction.direction,
  );

  return result(
    isTransaction: true,
    category: category.category,
    rule: category.rule,
    reasons: [
      if (amount == null) 'amount missing',
      if (direction.type == null) 'cannot tell credit from debit',
      if (direction.confidence == DirectionConfidence.low)
        'both credit and debit words',
      if (date == null)
        channel == MessageChannel.notification
            ? 'no date: use the notification post time'
            : 'date missing',
      ?category.reviewReason,
    ],
  );
}
