import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../shared/widgets/paisapatri_logo.dart';
import '../providers/consent_providers.dart';

/// Onboarding screen 2: a welcome and plain-language consent (F-54).
/// It says what is read, what is kept and what is never kept.
/// "I agree" saves the consent time, so this screen is shown only once.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key, required this.next});

  /// The screen to open after the user agrees.
  final Widget next;

  Future<void> _agree(BuildContext context, WidgetRef ref) async {
    await ref.read(consentRepositoryProvider).saveConsent(DateTime.now());
    if (!context.mounted) return;
    // Replace, not push: the back button must not return here.
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  children: const [
                    SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: PaisaPatriSymbol(),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Welcome to PaisaPatri',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandWordmark,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Before we start, here is how your information is used.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    SizedBox(height: 24),
                    _ConsentPoint(
                      heading: 'What the app reads',
                      body:
                          'Notifications from your bank and eSewa, '
                          'to find money coming in and going out.',
                    ),
                    _ConsentPoint(
                      heading: 'What the app keeps',
                      body:
                          'Only the amount, date, category and name. '
                          'It stays on your phone.',
                    ),
                    _ConsentPoint(
                      heading: 'What it never keeps',
                      body:
                          'The full message text, OTP codes '
                          'or account numbers.',
                    ),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () => _agree(context, ref),
                child: const Text('I agree, continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One white card with a heading and a short sentence.
class _ConsentPoint extends StatelessWidget {
  const _ConsentPoint({required this.heading, required this.body});

  final String heading;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
