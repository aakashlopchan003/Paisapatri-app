import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/app_lock/data/pin_repository.dart';

import '../../../helpers/in_memory_settings_store.dart';

void main() {
  test('no PIN at first, and nothing passes the check', () async {
    final repo = PinRepository(InMemorySettingsStore());
    expect(await repo.hasPin(), isFalse);
    expect(await repo.checkPin('1234'), isFalse);
  });

  test('saved PIN passes, a wrong one fails', () async {
    final repo = PinRepository(InMemorySettingsStore());
    await repo.savePin('2468');

    expect(await repo.hasPin(), isTrue);
    expect(await repo.checkPin('2468'), isTrue);
    expect(await repo.checkPin('1357'), isFalse);
  });

  test('the PIN itself is never stored', () async {
    final store = InMemorySettingsStore();
    await PinRepository(store).savePin('2468');

    expect(store.values.values.join(), isNot(contains('2468')));
  });
}
