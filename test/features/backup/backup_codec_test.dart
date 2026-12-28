import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/backup/data/backup_codec.dart';

void main() {
  // Few rounds, to keep the tests quick.
  const codec = BackupCodec(iterations: 2);
  const contents = {'note': 'made-up payment'};

  Matcher refuses(String words) => throwsA(
    isA<BackupException>().having((e) => e.message, 'message', contains(words)),
  );

  test('the right password gives the contents back', () async {
    final file = await codec.encode(contents, 'long-password');

    expect(utf8.decode(file), isNot(contains('made-up payment')));
    expect(await codec.decode(file, 'long-password'), contents);
  });

  test('a wrong password is refused', () async {
    final file = await codec.encode(contents, 'long-password');

    await expectLater(codec.decode(file, 'another-one'), refuses('Wrong'));
  });

  test('a changed file is refused', () async {
    final file = await codec.encode(contents, 'long-password');
    final outer = jsonDecode(utf8.decode(file)) as Map<String, Object?>;
    final data = base64Decode(outer['data'] as String);
    data[0] ^= 1;
    outer['data'] = base64Encode(data);

    await expectLater(
      codec.decode(utf8.encode(jsonEncode(outer)), 'long-password'),
      refuses('damaged'),
    );
  });

  test('another kind of file is refused', () async {
    await expectLater(
      codec.decode(utf8.encode('hello'), 'long-password'),
      refuses('not a PaisaPatri'),
    );
  });
}
