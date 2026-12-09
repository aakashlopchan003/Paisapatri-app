import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/pin_providers.dart';
import '../widgets/pin_entry.dart';

/// Shown each time the app opens once a PIN exists. The right PIN opens
/// [next]; a wrong one shows a message and clears the field.
class EnterPinScreen extends ConsumerStatefulWidget {
  const EnterPinScreen({super.key, required this.next});

  final Widget next;

  @override
  ConsumerState<EnterPinScreen> createState() => _EnterPinScreenState();
}

class _EnterPinScreenState extends ConsumerState<EnterPinScreen> {
  final _controller = TextEditingController();
  String? _error;

  Future<void> _onComplete(String pin) async {
    final ok = await ref.read(pinRepositoryProvider).checkPin(pin);
    if (!mounted) return;

    if (!ok) {
      _controller.clear();
      setState(() => _error = 'Wrong PIN, try again.');
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => widget.next),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PinEntry(
      title: 'Enter your PIN',
      hint: 'Type your 4-digit PIN to open PaisaPatri.',
      controller: _controller,
      onComplete: _onComplete,
      error: _error,
    );
  }
}
