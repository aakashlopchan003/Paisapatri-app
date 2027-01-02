/// Decides whether money came in or went out.
/// Ported from `_head` and `extract_type` in parser_v3.py (DEC-26).
library;

import '../entities/direction_result.dart';
import 'remark_parser.dart';

final _debit = RegExp(
  r'\b(?:debited|withdrawn|withdrawal|paid|sent|deducted|purchase|purchased)\b',
  caseSensitive: false,
);
final _credit = RegExp(
  r'\b(?:credited|deposited|deposit|received)\b',
  caseSensitive: false,
);
final _transfer = RegExp(
  r'\b(?:fund transfer|transfer of|transferred)\b',
  caseSensitive: false,
);
final _fromAccount = RegExp(r'\bfrom\s+(?:A/C|account)', caseSensitive: false);

/// The text before the remark. Words inside a remark (such as "deposited")
/// must not decide the direction.
String _beforeRemark(String text) {
  var end = text.length;

  void cutAt(int position) {
    if (position >= 0 && position < end) end = position;
  }

  cutAt(remarkMarker.firstMatch(text)?.start ?? -1);
  final purpose = forRemark.firstMatch(text);
  // The purpose runs to the end of the text, apart from trailing spaces.
  if (purpose != null) cutAt(text.trimRight().length - purpose[1]!.length);
  cutAt(text.indexOf('('));

  return text.substring(0, end);
}

/// The earliest debit or credit word wins. If both appear, confidence is low.
DirectionResult extractDirection(String text) {
  // Checked first, so a word in the service name cannot change the answer.
  if (esewaPayment.hasMatch(text)) {
    return const DirectionResult(
      type: TransactionType.debit,
      direction: MoneyDirection.moneyOut,
      confidence: DirectionConfidence.high,
    );
  }

  if (khaltiLoad.hasMatch(text)) {
    return const DirectionResult(
      type: TransactionType.credit,
      direction: MoneyDirection.moneyIn,
      confidence: DirectionConfidence.high,
    );
  }

  final head = _beforeRemark(text);
  final debit = _debit.firstMatch(head);
  final credit = _credit.firstMatch(head);

  if (debit != null || credit != null) {
    final isDebit =
        credit == null || (debit != null && debit.start < credit.start);
    return DirectionResult(
      type: isDebit ? TransactionType.debit : TransactionType.credit,
      direction: isDebit ? MoneyDirection.moneyOut : MoneyDirection.moneyIn,
      confidence: debit != null && credit != null
          ? DirectionConfidence.low
          : DirectionConfidence.high,
    );
  }

  if (_transfer.hasMatch(head)) {
    return DirectionResult(
      type: TransactionType.transfer,
      direction: _fromAccount.hasMatch(head)
          ? MoneyDirection.moneyIn
          : MoneyDirection.moneyOut,
      confidence: DirectionConfidence.high,
    );
  }

  return const DirectionResult.unknown();
}
