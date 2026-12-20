import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/parsing/domain/entities/bank_result.dart';
import 'package:paisa_patri/features/parsing/domain/parser/bank_parser.dart';

import 'sample_messages.dart';

void main() {
  test('recognises the bank from the message', () {
    const expected = {
      nabilLoad: 'Nabil Bank',
      citizens: 'Citizens Bank',
      laxmiReward: 'Laxmi Sunrise',
      nmbIbftIn: 'NMB Bank',
      narrOut: 'Agricultural Development Bank',
      esewaPerson: 'eSewa',
    };
    for (final MapEntry(key: text, value: name) in expected.entries) {
      expect(extractBank(text)?.name, name, reason: text);
    }
  });

  test('unknown stays unknown', () {
    expect(extractBank(fundTransfer), isNull);
    expect(extractBank(ftTopup), isNull);
  });

  test('uses a sender label that names a bank', () {
    final result = extractBank(ftTopup, sender: 'Siddhartha Bank');
    expect(result?.name, 'Siddhartha Bank');
    expect(result?.source, BankSource.senderLabel);
  });

  test('ignores a sender label that is not a bank', () {
    expect(extractBank(ftTopup, sender: 'Some Shop'), isNull);
    expect(extractBank(ftTopup, sender: '9800000000'), isNull);
  });

  test('a known sender ID wins over the text', () {
    final result = extractBank(
      nabilLoad,
      sender: 'TEST-ID',
      senderBanks: {'testid': 'Test Bank'},
    );
    expect(result?.name, 'Test Bank');
    expect(result?.source, BankSource.sender);
  });
}
