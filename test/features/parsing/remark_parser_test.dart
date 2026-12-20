import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/parsing/domain/parser/remark_parser.dart';

import 'sample_messages.dart';

void main() {
  test('reads the remark and drops what follows it', () {
    const expected = {
      laxmiReward: 'FT/...0002/reward',
      laxmiLoad: 'ESEWA LOAD/...0002/x',
      nabilLoad: 'eSewa Load 1234567',
      citizens: 'MB/XXXX/CLW/CTZW0801/111/222/124',
      narrOut: 'BHATBHATENI S',
      nmbEsewa: 'DLA_ESEWA_ABC12345',
      ftTopup: 'Fund Trf to TOP UP PAYABLE-XX Prepaid Topup',
    };
    for (final MapEntry(key: text, value: remark) in expected.entries) {
      expect(extractRemark(text), remark, reason: text);
    }
  });

  test('gives null when there is no useful remark', () {
    expect(extractRemark(narrIn), isNull); // "Nar:credit" says nothing
    expect(extractRemark(esewaBank), isNull);
  });

  test('notices a remark that was cut short', () {
    expect(looksCutShort(extractRemark(narrOut)!), isTrue);
    expect(looksCutShort(extractRemark(ftIbft)!), isTrue);
    expect(looksCutShort(extractRemark(nabilLoad)!), isFalse);
    expect(looksCutShort(extractRemark(ftTopup)!), isFalse);
  });
}
