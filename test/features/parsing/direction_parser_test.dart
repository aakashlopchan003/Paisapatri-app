import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/parsing/domain/entities/direction_result.dart';
import 'package:paisa_patri/features/parsing/domain/parser/direction_parser.dart';

import 'sample_messages.dart';

void main() {
  test('reads the type from the words banks use', () {
    const expected = {
      nabilLoad: TransactionType.debit,
      nabilIbftIn: TransactionType.credit,
      citizens: TransactionType.debit,
      laxmiReward: TransactionType.credit,
      nmbIbftIn: TransactionType.credit,
      nmbEsewa: TransactionType.debit,
      fundTransfer: TransactionType.transfer,
      esewaBank: TransactionType.credit,
      narrIn: TransactionType.credit,
      narrOut: TransactionType.debit,
    };
    for (final MapEntry(key: text, value: type) in expected.entries) {
      expect(extractDirection(text).type, type, reason: text);
    }
  });

  test('received means money in', () {
    expect(extractDirection(esewaPerson).direction, MoneyDirection.moneyIn);
  });

  test('a transfer goes out unless it says from an account', () {
    expect(extractDirection(fundTransfer).direction, MoneyDirection.moneyOut);
    expect(
      extractDirection('Fund transfer of NPR 10 from A/C 1#1').direction,
      MoneyDirection.moneyIn,
    );
  });

  test('words in the remark do not change the direction', () {
    final result = extractDirection(
      'Dear Customer, Your 080##11111 has been withdrawn by NPR 100.00 on '
      '05/10/2026 10:11:12, Remarks: credit card bill deposited',
    );
    expect(result.type, TransactionType.debit);
    expect(result.confidence, DirectionConfidence.high);
  });

  test('words after "for" do not change the direction', () {
    final result = extractDirection(
      'Dear [name], AC ###...1234, NPR 75.00 withdrawn on 02/11/2026 '
      '10:00:00 for refund received from shop',
    );
    expect(result.type, TransactionType.debit);
    expect(result.confidence, DirectionConfidence.high);
  });

  test('both debit and credit words give low confidence', () {
    final result = extractDirection('NPR 10 debited and credited');
    expect(result.type, TransactionType.debit);
    expect(result.confidence, DirectionConfidence.low);
  });

  test('gives nothing when no word matches', () {
    final result = extractDirection('A payment of NPR 300.00 was processed');
    expect(result.type, isNull);
    expect(result.confidence, DirectionConfidence.none);
  });
}
