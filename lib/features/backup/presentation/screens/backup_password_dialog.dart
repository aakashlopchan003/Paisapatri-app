import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/backup_codec.dart';

/// Asks for the backup password. Closes with it, or null.
/// [isNew] asks twice and warns that it cannot be recovered.
class BackupPasswordDialog extends StatefulWidget {
  const BackupPasswordDialog({super.key, required this.isNew});

  final bool isNew;

  @override
  State<BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<BackupPasswordDialog> {
  final _password = TextEditingController();
  final _again = TextEditingController();
  String? _error;
  bool _show = false;

  @override
  void dispose() {
    _password.dispose();
    _again.dispose();
    super.dispose();
  }

  void _done() {
    final password = _password.text;
    String? error;
    if (widget.isNew) {
      if (password.length < BackupCodec.minPasswordLength) {
        error = 'Use at least ${BackupCodec.minPasswordLength} characters';
      } else if (password != _again.text) {
        error = 'The two passwords are different';
      }
    } else if (password.isEmpty) {
      error = 'Enter the password';
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isNew ? 'Create backup' : 'Restore backup'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isNew)
            const Text(
              'If you forget this password, the backup cannot be opened. '
              'Nobody can recover it.',
              style: TextStyle(color: AppColors.review),
            ),
          TextField(
            controller: _password,
            obscureText: !_show,
            autocorrect: false,
            enableSuggestions: false,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Backup password',
              suffixIcon: IconButton(
                tooltip: _show ? 'Hide password' : 'Show password',
                icon: Icon(_show ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _show = !_show),
              ),
            ),
          ),
          if (widget.isNew)
            TextField(
              controller: _again,
              obscureText: !_show,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(labelText: 'Type it again'),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _done, child: const Text('Continue')),
      ],
    );
  }
}
