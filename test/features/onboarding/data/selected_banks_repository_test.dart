import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/onboarding/data/selected_banks_repository.dart';

import '../../../helpers/in_memory_settings_store.dart';

void main() {
  test('nothing chosen at first', () async {
    final repo = SelectedBanksRepository(InMemorySettingsStore());
    expect(await repo.loadSelected(), isEmpty);
    expect(await repo.hasChosen(), isFalse);
  });

  test('saved banks are loaded back in order', () async {
    final repo = SelectedBanksRepository(InMemorySettingsStore());
    await repo.saveSelected(['esewa', 'nabil']);

    expect(await repo.loadSelected(), ['esewa', 'nabil']);
    expect(await repo.hasChosen(), isTrue);
  });

  test('choosing nothing is remembered as a choice', () async {
    final repo = SelectedBanksRepository(InMemorySettingsStore());
    await repo.saveSelected([]);

    expect(await repo.loadSelected(), isEmpty);
    expect(await repo.hasChosen(), isTrue);
  });

  test('a new choice replaces the old one', () async {
    final repo = SelectedBanksRepository(InMemorySettingsStore());
    await repo.saveSelected(['esewa', 'khalti']);
    await repo.saveSelected(['nabil']);

    expect(await repo.loadSelected(), ['nabil']);
  });
}
