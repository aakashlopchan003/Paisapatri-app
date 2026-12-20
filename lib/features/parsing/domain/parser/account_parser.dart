/// Finds the masked account number.
/// Ported from `extract_account` in parser_v3.py (DEC-26).
library;

final _account = RegExp(
  r'(?<![A-Za-z])(?:A/C|AC|Account|Your)\s*([#\dxX*.]{2,20})',
);
final _digit = RegExp(r'\d');

/// The account as the bank masked it, for example `080##11111`, or null.
String? extractAccount(String text) {
  for (final match in _account.allMatches(text)) {
    if (_digit.hasMatch(match[1]!)) return match[1];
  }
  return null;
}
