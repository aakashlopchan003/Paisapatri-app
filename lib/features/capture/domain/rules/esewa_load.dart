/// Whether an "eSewa Load" from the bank went to the user's own wallet or to
/// someone else's (DEC-33).
library;

/// The bank cuts the number short, so only its start is compared.
final _load = RegExp(r'esewa\s*load\s+(9\d{6,9})(?!\d)', caseSensitive: false);

/// 'Wallet Load' for the user's own number, 'Transfer' for anyone else's.
/// Null when it cannot be told: no number saved, or none in the remark.
String? esewaLoadCategory(String? remark, String? ownNumber) {
  final loaded = _load.firstMatch(remark ?? '')?[1];
  if (loaded == null || ownNumber == null) return null;
  return ownNumber.startsWith(loaded) ? 'Wallet Load' : 'Transfer';
}
