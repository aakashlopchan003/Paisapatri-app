import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// Last onboarding screen: a check mark and "You're all set".
/// The button opens [next], the Home tabs.
class DoneScreen extends StatelessWidget {
  const DoneScreen({super.key, required this.next});

  /// The screen to open when the user taps "Go to Home".
  final Widget next;

  void _goHome(BuildContext context) {
    // Replace, not push: the back button must not return here.
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => next));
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
              const Spacer(),
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 72,
                    color: AppColors.brandWordmark,
                    semanticLabel: 'Done',
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                "You're all set",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandWordmark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'PaisaPatri is ready. You can change your banks, '
                'salary day and PIN later in Settings.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () => _goHome(context),
                child: const Text('Go to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
