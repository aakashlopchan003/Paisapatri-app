/// A bank or wallet the app can watch for transaction notifications.
class SupportedBank {
  const SupportedBank({required this.id, required this.name});

  /// Short stable key saved on the phone, for example `esewa`.
  final String id;

  /// The name shown to the user, for example "eSewa".
  final String name;
}

/// Every bank and wallet the user can choose on the "Choose banks" screen.
/// Names only: the real sender IDs and package names are not verified yet
/// (DEC-25), so they are not stored here.
const supportedBanks = <SupportedBank>[
  SupportedBank(id: 'esewa', name: 'eSewa'),
  SupportedBank(id: 'khalti', name: 'Khalti'),
  SupportedBank(id: 'nabil', name: 'Nabil Bank'),
  SupportedBank(id: 'siddhartha', name: 'Siddhartha Bank'),
  SupportedBank(id: 'laxmi_sunrise', name: 'Laxmi Sunrise Bank'),
  SupportedBank(id: 'adbl', name: 'Agricultural Development Bank'),
];
