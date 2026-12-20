/// Works out which bank or wallet sent a message.
/// Ported from `extract_bank` in parser_v3.py (DEC-25, DEC-26).
library;

import '../entities/bank_result.dart';

/// Sender ID to bank name. Fill from a real phone; do not invent sender IDs.
/// Keys are lowercase letters and digits only.
const Map<String, String> knownSenderBanks = {
  'nabilalert': 'Nabil Bank', // Seen on a real phone.
};

/// A bank signature at the end, such as `... -Laxmi Sunrise`.
final _signature = RegExp(r'(?:^|\s)-\s*([A-Za-z][A-Za-z ]+)$');
final _bankLabel = RegExp(
  r'\b(?:bank|bikas|finance|laghubitta|sahakari)\b',
  caseSensitive: false,
);
final _plainLabel = RegExp(r"^[A-Za-z0-9 .&'-]{3,40}$");
final _nabilAccount = RegExp(r'\b080#{1,3}\d');
final _email = RegExp(r'@([a-z]+)\.com', caseSensitive: false);
final _esewaAccount = RegExp(r'in your eSewa account', caseSensitive: false);
final _nmbFormat = RegExp(
  r'^\s*A/C\s+[\d#]+\s+(?:deposited|withdrawn)\s+NPR',
  caseSensitive: false,
);

/// Agricultural Development Bank layout. A guess from the layout only.
final _adblFormat = RegExp(r'\bRem:\s*Chg:[\d.]+\s+Chq:', caseSensitive: false);

/// The sender is the best evidence; the text is the fallback.
/// Null when nothing identifies the bank.
BankResult? extractBank(
  String text, {
  String? sender,
  Map<String, String> senderBanks = knownSenderBanks,
}) {
  if (sender != null) {
    final key = sender.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final known = senderBanks[key];
    if (known != null) return BankResult(known, BankSource.sender);

    // The sender name shown by the phone, only if it names a bank itself.
    final label = sender.trim();
    if (_bankLabel.hasMatch(sender) && _plainLabel.hasMatch(label)) {
      return BankResult(label, BankSource.senderLabel);
    }
  }

  final signature = _signature.firstMatch(text.trim())?[1]?.trim();
  if (signature != null && signature.split(RegExp(r'\s+')).length <= 4) {
    return BankResult(signature, BankSource.signature);
  }
  if (text.contains('CTZW')) {
    return const BankResult('Citizens Bank', BankSource.code);
  }
  if (text.contains('rebrand.ly/nBank') || _nabilAccount.hasMatch(text)) {
    return const BankResult('Nabil Bank', BankSource.link);
  }
  final email = _email.firstMatch(text);
  if (email != null) {
    return BankResult(email[1]!.toUpperCase(), BankSource.text);
  }
  if (_nmbFormat.hasMatch(text)) {
    return const BankResult('NMB Bank', BankSource.format);
  }
  if (_adblFormat.hasMatch(text)) {
    return const BankResult('Agricultural Development Bank', BankSource.format);
  }
  if (_esewaAccount.hasMatch(text)) {
    return const BankResult('eSewa', BankSource.text);
  }
  return null;
}
