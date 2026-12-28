import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../capture/data/repositories/own_wallet_repository.dart';

/// Asks for the user's eSewa number. Closes with the number, or null.
class EsewaNumberDialog extends StatefulWidget {
  const EsewaNumberDialog({super.key, this.current});

  final String? current;

  @override
  State<EsewaNumberDialog> createState() => _EsewaNumberDialogState();
}

class _EsewaNumberDialogState extends State<EsewaNumberDialog> {
  late final _number = TextEditingController(text: widget.current);
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _save() {
    final number = _number.text.trim();
    if (!OwnWalletRepository.isValid(number)) {
      setState(() => _error = 'Enter 10 digits starting with 9');
      return;
    }
    Navigator.of(context).pop(number);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('My wallet number'),
      content: TextField(
        controller: _number,
        autofocus: true,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(10),
        ],
        decoration: InputDecoration(
          helperText: 'Stays on this phone',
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
