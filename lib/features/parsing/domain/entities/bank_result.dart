/// How the bank was recognised, strongest first.
enum BankSource { sender, senderLabel, signature, code, link, text, format }

class BankResult {
  const BankResult(this.name, this.source);

  final String name;
  final BankSource source;
}
