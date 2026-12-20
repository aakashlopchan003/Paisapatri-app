import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/parsing/domain/parser/account_parser.dart';

import 'sample_messages.dart';

void main() {
  test('reads the masked account number', () {
    expect(extractAccount(nabilLoad), '080##11111');
    expect(extractAccount(nmbIbftIn), '1#15');
    expect(extractAccount(narrOut), '000##000');
    expect(extractAccount(ftTopup), '###...1234');
  });

  test('gives null when there is no account', () {
    expect(extractAccount(esewaBank), isNull);
  });
}
