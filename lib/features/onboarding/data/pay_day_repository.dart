import '../../../core/storage/settings_store.dart';

/// Remembers the salary day and the optional salary and budget amounts.
/// Nothing is saved if the user skips the Pay day screen.
class PayDayRepository {
  PayDayRepository(this._store);

  /// Stored in place of a day number when the user is paid on the last
  /// day of the month.
  static const lastDayOfMonth = 0;

  static const _dayKey = 'salary_day';
  static const _salaryKey = 'expected_salary';
  static const _budgetKey = 'monthly_budget';
  static const _answeredKey = 'pay_day_answered';

  final SettingsStore _store;

  /// Saves the salary day: 1 to 31, or [lastDayOfMonth]. The amounts are
  /// optional: null means the user did not enter one.
  Future<void> save({
    required int salaryDay,
    double? expectedSalary,
    double? monthlyBudget,
  }) async {
    if (salaryDay < lastDayOfMonth || salaryDay > 31) {
      throw ArgumentError.value(
        salaryDay,
        'salaryDay',
        'must be 0 (last day) or 1 to 31',
      );
    }
    await _store.write(_dayKey, '$salaryDay');
    await _store.write(_salaryKey, expectedSalary?.toString() ?? '');
    await _store.write(_budgetKey, monthlyBudget?.toString() ?? '');
    await _store.write(_answeredKey, '1');
  }

  /// Changes only the budget, from Settings. Null removes it.
  Future<void> saveMonthlyBudget(double? budget) =>
      _store.write(_budgetKey, budget?.toString() ?? '');

  /// Called when the user taps "Skip for now". Nothing is stored except
  /// the fact that the screen was passed, so it is not shown again.
  Future<void> markSkipped() => _store.write(_answeredKey, '1');

  /// True once the user has saved or skipped the Pay day screen.
  Future<bool> hasAnswered() async => await _store.read(_answeredKey) != null;

  /// The salary day, or null if the user has not set one.
  Future<int?> salaryDay() async {
    final saved = await _store.read(_dayKey);
    if (saved == null || saved.isEmpty) return null;
    return int.tryParse(saved);
  }

  Future<double?> expectedSalary() => _readAmount(_salaryKey);

  Future<double?> monthlyBudget() => _readAmount(_budgetKey);

  /// True once a salary day has been saved.
  Future<bool> hasPayDay() async => await salaryDay() != null;

  Future<double?> _readAmount(String key) async {
    final saved = await _store.read(key);
    if (saved == null || saved.isEmpty) return null;
    return double.tryParse(saved);
  }
}
