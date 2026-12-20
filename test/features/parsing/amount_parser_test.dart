import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/parsing/domain/parser/amount_parser.dart';

import 'sample_messages.dart';

void main() {
  test('reads NPR with a dot after it', () {
    expect(extractAmount('received NPR. 180.0 from X'), 180);
  });

  test('reads Rs and Rs.', () {
    expect(extractAmount('paid Rs. 500 to X'), 500);
    expect(extractAmount('paid Rs 1,250.50 to X'), 1250.5);
  });

  test('handles commas and a full stop at the end', () {
    expect(extractAmount('debited by NPR 4,000.00.'), 4000);
    expect(extractAmount(ftIbft), 100010);
  });

  test('skips a balance that comes first', () {
    expect(extractAmount('Avl bal NPR 9,000.00. Debited by NPR 200.00'), 200);
  });

  test('a balance is never the amount', () {
    expect(extractAmount('Your balance is NPR 9,000.00'), isNull);
    expect(extractAmount(narrOut), 1200.5);
  });

  test('gives null when there is no amount', () {
    expect(extractAmount('Your verification code is 123456'), isNull);
  });
}
