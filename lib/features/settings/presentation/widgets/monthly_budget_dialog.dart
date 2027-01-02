import 'package:flutter/material.dart';

/// Asks for the monthly budget. Closes with the typed text (empty removes
/// the budget), or null when cancelled.
class MonthlyBudgetDialog extends StatefulWidget {
  const MonthlyBudgetDialog({super.key, this.current});

  final double? current;

  /// A positive amount, or null if the text is not one.
  static double? parse(String text) {
    final value = double.tryParse(text.replaceAll(',', '').trim());
    return value == null || !value.isFinite || value <= 0 ? null : value;
  }

  @override
  State<MonthlyBudgetDialog> createState() => _MonthlyBudgetDialogState();
}

class _MonthlyBudgetDialogState extends State<MonthlyBudgetDialog> {
  late final _amount = TextEditingController(
    text: widget.current?.toString().replaceFirst(RegExp(r'\.0$'), ''),
  );
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final text = _amount.text.trim();
    if (text.isNotEmpty && MonthlyBudgetDialog.parse(text) == null) {
      setState(() => _error = 'Type a number, like 30000');
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Monthly budget'),
      content: TextField(
        controller: _amount,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          prefixText: 'Rs ',
          helperText: 'Leave empty to remove it',
          errorText: _error,
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
