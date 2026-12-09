import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/pin_providers.dart';
import '../widgets/pin_entry.dart';

/// Onboarding: the user types a new 4-digit PIN twice. When both match it
/// is saved (as a hash) and [next] opens.
class CreatePinScreen extends ConsumerStatefulWidget {
  const CreatePinScreen({super.key, required this.next});

  final Widget next;

  @override
  ConsumerState<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends ConsumerState<CreatePinScreen> {
  final _controller = TextEditingController();

  /// The first PIN typed, waiting to be confirmed. Null on the first step.
  String? _firstPin;
  String? _error;

  Future<void> _onComplete(String pin) async {
    _controller.clear();

    if (_firstPin == null) {
      setState(() {
        _firstPin = pin;
        _error = null;
      });
      return;
    }

    if (pin != _firstPin) {
      setState(() {
        _firstPin = null;
        _error = 'The PINs did not match. Start again.';
      });
      return;
    }

    await ref.read(pinRepositoryProvider).savePin(pin);
    if (!mounted) return;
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
    final confirming = _firstPin != null;
    return PinEntry(
      title: confirming ? 'Enter it again' : 'Create a 4-digit PIN',
      hint: confirming
          ? 'Type the same PIN to confirm.'
          : 'You will enter this PIN each time you open PaisaPatri.',
      controller: _controller,
      onComplete: _onComplete,
      error: _error,
    );
  }
}
