import 'dart:io';

/// Moves an unencrypted database into an encrypted one (DEC-34).
/// The old file is removed only after the copy has been checked, so a failure
/// or a closed app part way through loses nothing: it runs again next time.
///
/// [export] writes an encrypted copy of the first path to the second.
/// [count] gives the rows in a database, read with or without the key.
Future<void> moveToEncrypted({
  required String plain,
  required String encrypted,
  required Future<void> Function(String from, String to) export,
  required Future<int> Function(String path, {required bool isEncrypted}) count,
}) async {
  final old = File(plain);
  if (!await old.exists()) return;

  // The encrypted file appears only by the rename below, after the check.
  if (!await File(encrypted).exists()) {
    final copy = File('$encrypted.tmp');
    if (await copy.exists()) await copy.delete();

    await export(plain, copy.path);
    final before = await count(plain, isEncrypted: false);
    final after = await count(copy.path, isEncrypted: true);
    if (before != after) {
      await copy.delete();
      throw StateError(
        'The encrypted copy is incomplete; keeping the old one.',
      );
    }
    await copy.rename(encrypted);
  }

  for (final suffix in ['', '-journal', '-wal', '-shm']) {
    final file = File('$plain$suffix');
    if (await file.exists()) await file.delete();
  }
}
