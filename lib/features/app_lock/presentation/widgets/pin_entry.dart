import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';

/// The shared layout of the PIN screens: a title, a hint, a hidden
/// 4-digit field and an optional error line.
/// [onComplete] runs as soon as the fourth digit is typed.
class PinEntry extends StatelessWidget {
  const PinEntry({
    super.key,
    required this.title,
    required this.hint,
    required this.controller,
    required this.onComplete,
    this.error,
  });

  static const length = 4;

  final String title;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onComplete;
  final String? error;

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
              const SizedBox(height: 48),
              const Icon(
                Icons.lock_outline,
                size: 48,
                color: AppColors.brandPrimary,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandWordmark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: controller,
                autofocus: true,
                obscureText: true,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: length,
                style: const TextStyle(fontSize: 28, letterSpacing: 16),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  if (value.length == length) onComplete(value);
                },
              ),
              const SizedBox(height: 12),
              if (error != null)
                Text(
                  error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.expense),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
