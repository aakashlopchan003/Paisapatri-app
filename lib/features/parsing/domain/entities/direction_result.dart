enum TransactionType { credit, debit, transfer }

enum MoneyDirection { moneyIn, moneyOut }

enum DirectionConfidence { high, low, none }

/// What a message says about which way the money went.
class DirectionResult {
  const DirectionResult({
    required this.type,
    required this.direction,
    required this.confidence,
  });

  const DirectionResult.unknown()
    : type = null,
      direction = null,
      confidence = DirectionConfidence.none;

  final TransactionType? type;
  final MoneyDirection? direction;
  final DirectionConfidence confidence;
}
