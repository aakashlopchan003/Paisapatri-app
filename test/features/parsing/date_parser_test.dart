import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/parsing/domain/parser/date_parser.dart';

void main() {
  test('reads each date format banks use', () {
    expect(
      extractDate('on 05/10/2026 10:11:12,'),
      DateTime(2026, 10, 5, 10, 11, 12),
    );
    expect(extractDate('on 12/10/2026 11:14.'), DateTime(2026, 10, 12, 11, 14));
    expect(
      extractDate('on 18-Aug-2026 21:10:03 If'),
      DateTime(2026, 8, 18, 21, 10, 3),
    );
    expect(extractDate('on 2026-10-08,'), DateTime(2026, 10, 8));
    expect(extractDate('on 21/08/2026 ('), DateTime(2026, 8, 21));
    expect(extractDate('on 08/10/26.'), DateTime(2026, 10, 8));
  });

  test('rejects dates that do not exist', () {
    expect(extractDate('on 45/13/2026'), isNull);
    expect(extractDate('on 31/02/2026'), isNull);
  });

  test('gives null when there is no date', () {
    expect(extractDate('You have received NPR 500.0'), isNull);
  });
}
