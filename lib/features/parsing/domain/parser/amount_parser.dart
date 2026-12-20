/// Finds the money amount in a bank SMS or wallet notification.
/// Ported from `extract_amount` in parser_v3.py (DEC-26).
library;

final _amount = RegExp(
  r'\b(?:NPR|Rs|INR)\.?\s*([\d,]+(?:\.\d+)?)',
  caseSensitive: false,
);

/// Words that mark the number right after them as a balance or a limit.
final _balanceBefore = RegExp(
  r'(?:avl|avbl|available|bal|balance|limit)(?:\s+(?:is|of))?\W{0,12}$',
  caseSensitive: false,
);

/// The first amount that is not labelled as a balance or limit, or null.
double? extractAmount(String text) {
  for (final match in _amount.allMatches(text)) {
    final start = match.start < 22 ? 0 : match.start - 22;
    if (_balanceBefore.hasMatch(text.substring(start, match.start))) continue;

    final value = double.tryParse(match[1]!.replaceAll(',', ''));
    return value != null && value > 0 ? value : null;
  }
  return null;
}
