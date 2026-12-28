import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/core/storage/encryption_migration.dart';

/// Plain text files stand in for databases: SQLCipher runs only on a phone.
void main() {
  late Directory folder;
  late File plain;
  late File encrypted;
  var exports = 0;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('paisapatri_move');
    plain = File('${folder.path}/old.db');
    encrypted = File('${folder.path}/new.db');
    exports = 0;
  });

  tearDown(() => folder.delete(recursive: true));

  Future<void> move({int copiedRows = 3}) => moveToEncrypted(
    plain: plain.path,
    encrypted: encrypted.path,
    export: (from, to) async {
      exports++;
      await File(to).writeAsString('copy');
    },
    count: (path, {required isEncrypted}) async => isEncrypted ? copiedRows : 3,
  );

  test('copies the data and then removes the old file', () async {
    await plain.writeAsString('old');
    await File('${plain.path}-journal').writeAsString('old');

    await move();

    expect(await encrypted.readAsString(), 'copy');
    expect(await plain.exists(), isFalse);
    expect(await File('${plain.path}-journal').exists(), isFalse);
  });

  test('keeps the old file when the copy is incomplete', () async {
    await plain.writeAsString('old');

    await expectLater(move(copiedRows: 2), throwsStateError);

    expect(await plain.exists(), isTrue);
    expect(await encrypted.exists(), isFalse);
  });

  test('replaces a copy left half done', () async {
    await plain.writeAsString('old');
    await File('${encrypted.path}.tmp').writeAsString('half');

    await move();

    expect(await encrypted.readAsString(), 'copy');
  });

  test('never overwrites an encrypted database', () async {
    await plain.writeAsString('old');
    await encrypted.writeAsString('current');

    await move();

    expect(exports, 0);
    expect(await encrypted.readAsString(), 'current');
    expect(await plain.exists(), isFalse);
  });

  test('does nothing on a new phone', () async {
    await move();

    expect(exports, 0);
    expect(await encrypted.exists(), isFalse);
  });
}
