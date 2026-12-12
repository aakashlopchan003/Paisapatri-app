import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_patri/features/onboarding/data/pay_day_repository.dart';

import '../../../helpers/in_memory_settings_store.dart';

void main() {
  test('nothing is saved until the user saves a salary day', () async {
    final repo = PayDayRepository(InMemorySettingsStore());

    expect(await repo.hasPayDay(), isFalse);
    expect(await repo.salaryDay(), isNull);
    expect(await repo.expectedSalary(), isNull);
  });

  test('saves the salary day and the optional amounts', () async {
    final repo = PayDayRepository(InMemorySettingsStore());

    await repo.save(salaryDay: 25, expectedSalary: 45000, monthlyBudget: 30000);

    expect(await repo.hasPayDay(), isTrue);
    expect(await repo.salaryDay(), 25);
    expect(await repo.expectedSalary(), 45000);
    expect(await repo.monthlyBudget(), 30000);
  });

  test('missing amounts are read back as null', () async {
    final repo = PayDayRepository(InMemorySettingsStore());

    await repo.save(salaryDay: 1);

    expect(await repo.salaryDay(), 1);
    expect(await repo.expectedSalary(), isNull);
    expect(await repo.monthlyBudget(), isNull);
  });

  test('skipping is remembered without saving a day', () async {
    final repo = PayDayRepository(InMemorySettingsStore());

    expect(await repo.hasAnswered(), isFalse);
    await repo.markSkipped();

    expect(await repo.hasAnswered(), isTrue);
    expect(await repo.hasPayDay(), isFalse);
  });

  test('rejects a day outside 0 to 31', () async {
    final repo = PayDayRepository(InMemorySettingsStore());

    expect(() => repo.save(salaryDay: -1), throwsArgumentError);
    expect(() => repo.save(salaryDay: 32), throwsArgumentError);
  });

  test('last day of the month is stored as 0', () async {
    final repo = PayDayRepository(InMemorySettingsStore());

    await repo.save(salaryDay: PayDayRepository.lastDayOfMonth);

    expect(await repo.hasPayDay(), isTrue);
    expect(await repo.salaryDay(), 0);
  });
}
