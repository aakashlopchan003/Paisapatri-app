import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/pay_day_repository.dart';
import '../providers/pay_day_providers.dart';

/// Onboarding screen 5: the salary day, plus an optional expected salary
/// and monthly budget. "Skip for now" saves nothing and can be done later
/// in Settings.
class PayDayScreen extends ConsumerStatefulWidget {
  const PayDayScreen({super.key, required this.next});

  /// The screen to open after "Save" or "Skip for now".
  final Widget next;

  @override
  ConsumerState<PayDayScreen> createState() => _PayDayScreenState();
}

class _PayDayScreenState extends ConsumerState<PayDayScreen> {
  /// 1 to 31, or [PayDayRepository.lastDayOfMonth] for "last day".
  int? _day;
  final _salaryController = TextEditingController();
  final _budgetController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _salaryController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _showError(String message) => setState(() => _error = message);

  Future<void> _save() async {
    final day = _day;
    if (day == null) return;

    final salaryText = _salaryController.text.trim();
    final budgetText = _budgetController.text.trim();
    final salary = _parse(salaryText);
    final budget = _parse(budgetText);
    if ((salaryText.isNotEmpty && salary == null) ||
        (budgetText.isNotEmpty && budget == null)) {
      _showError('Type the amounts as numbers, like 45000.');
      return;
    }

    await ref.read(payDayRepositoryProvider).save(
          salaryDay: day,
          expectedSalary: salary,
          monthlyBudget: budget,
        );
    if (!mounted) return;
    _goNext();
  }

  Future<void> _skip() async {
    await ref.read(payDayRepositoryProvider).markSkipped();
    if (!mounted) return;
    _goNext();
  }

  void _goNext() {
    // Replace, not push: the back button must not return here.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => widget.next),
    );
  }

  /// A positive number, or null if the text is not one.
  double? _parse(String text) {
    if (text.isEmpty) return null;
    final value = double.tryParse(text.replaceAll(',', ''));
    if (value == null || value <= 0) return null;
    return value;
  }

  InputDecoration _decoration(String label, {String? prefix}) {
    return InputDecoration(
      labelText: label,
      prefixText: prefix,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  /// A box that turns dark green when it is the chosen day.
  Widget _choice({
    required int value,
    required String label,
    required double height,
  }) {
    final selected = _day == value;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _day = value),
        child: Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.brandPrimary : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.brandPrimary : AppColors.divider,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.surface : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mint,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const SizedBox(height: 24),
                    const Text(
                      'When do you get paid?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandWordmark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'PaisaPatri uses this to show how much is left until '
                      'your next salary. The amounts are optional.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Tap the day of the month',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Seven columns, like one month of a calendar.
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      children: [
                        for (var d = 1; d <= 31; d++)
                          _choice(value: d, label: '$d', height: 40),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _choice(
                      value: PayDayRepository.lastDayOfMonth,
                      label: 'Last day of the month',
                      height: 48,
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _salaryController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _decoration(
                        'Expected salary (optional)',
                        prefix: 'Rs ',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _budgetController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _decoration(
                        'Monthly budget (optional)',
                        prefix: 'Rs ',
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.expense),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _day == null ? null : _save,
                child: const Text('Save'),
              ),
              TextButton(
                onPressed: _skip,
                child: const Text(
                  'Skip for now',
                  style: TextStyle(color: AppColors.brandPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
