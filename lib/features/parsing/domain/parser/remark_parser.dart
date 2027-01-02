/// Finds the note the bank put inside a message.
/// Ported from `extract_remark` in parser_v3.py (DEC-26).
library;

/// The words that start a remark.
final remarkMarker = RegExp(
  r'\b(?:Remarks?|Rem|Narration|Nar)\s*:',
  caseSensitive: false,
);

/// `withdrawn on <date> <time> for <purpose>`. Group 1 is the purpose.
final forRemark = RegExp(
  r'\b(?:withdrawn|deposited|debited|credited)\s+on\s+[\d/.\-]+'
  r'(?:\s+\d{1,2}:\d{2}(?::\d{2})?)?\s+for\s+(.+?)\s*$',
  caseSensitive: false,
  dotAll: true,
);

/// eSewa's payment alert. It has no "paid" word. Group 1 is the service.
final esewaPayment = RegExp(
  r'\bYour transaction of\s+(?:NPR|Rs)\.?\s*[\d,]+(?:\.\d+)?\s+for\s+(.+?)\s+'
  r'has been successfully completed\b',
  caseSensitive: false,
  dotAll: true,
);

/// Khalti's alert for money added from a bank. It has no "received" word.
final khaltiLoad = RegExp(
  r'(?:NPR|Rs)\.?\s*[\d,]+(?:\.\d+)?\s+has been loaded successfully from\s+'
  r'[^.]*?\b(?:bank|bikas|finance)\b',
  caseSensitive: false,
);

final _nar = RegExp(
  r'\bNar(?:ration)?\s*:\s*(.*?)(?=\s+Bal\b|\s*$)',
  caseSensitive: false,
  dotAll: true,
);
final _remarks = RegExp(
  r'\bRemarks?\s*:\s*(.*)',
  caseSensitive: false,
  dotAll: true,
);

/// A code in brackets, such as `(DLA_ESEWA_ABC123)`.
final _bracketCode = RegExp(r'\(([A-Z_]+:[^)]*|DLA_[^)]*)\)');

/// Advertising and help text that follows the remark.
final _footer = RegExp(
  r'\s*(?:Download App|For Support|Support Center|Support|Thank you)\b',
  caseSensitive: false,
);
final _signatureTail = RegExp(r'\s+-\s*[A-Za-z][A-Za-z ]*$');
final _spaces = RegExp(r'\s+');
final _edgePunctuation = RegExp(r'^[ .,;]+|[ .,;]+$');
final _singleLetter = RegExp(r'^[A-Za-z]$');

/// Words that say nothing about the payment.
const _generic = {'credit', 'debit', 'nil', 'na', 'n/a', 'none', '-'};

/// The remark, or null. `Nar:` wins over `Rem:`, which is a header there.
String? extractRemark(String text) {
  var value = _nar.firstMatch(text)?[1];
  if (value == null) {
    final remarks = _remarks.firstMatch(text)?[1];
    value = remarks?.split(_footer).first.replaceFirst(_signatureTail, '');
  }
  value ??= forRemark.firstMatch(text)?[1];
  value ??= esewaPayment.firstMatch(text)?[1];
  value ??= _bracketCode.firstMatch(text)?[1];
  if (value == null) return null;

  final clean = value.replaceAll(_spaces, ' ').replaceAll(_edgePunctuation, '');
  if (clean.isEmpty || _generic.contains(clean.toLowerCase())) return null;
  return clean;
}

/// True when the bank seems to have cut the remark short: it ends in a single
/// letter or has a bracket that never closes.
bool looksCutShort(String remark) {
  final lastWord = remark.split(' ').last;
  return _singleLetter.hasMatch(lastWord) ||
      '('.allMatches(remark).length > ')'.allMatches(remark).length;
}
