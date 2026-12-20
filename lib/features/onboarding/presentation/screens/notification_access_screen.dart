import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../capture/presentation/providers/capture_providers.dart';

/// Onboarding screen 3: explains why notification access is needed.
/// "Allow access" opens the phone's Notification Access settings; when the
/// user comes back, [next] is showing.
class NotificationAccessScreen extends ConsumerWidget {
  const NotificationAccessScreen({super.key, required this.next});

  /// The screen to open after "Allow access" or "Not now".
  final Widget next;

  void _goNext(BuildContext context) {
    // Replace, not push: the back button must not return here.
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => next));
  }

  Future<void> _allow(BuildContext context, WidgetRef ref) async {
    final opened = await ref.read(notificationAccessProvider).openSettings();
    if (!context.mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open settings. Search your phone settings for '
            '"Notification access".',
          ),
        ),
      );
    }
    _goNext(context);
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
                    Text(
                      'Allow notification access',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandWordmark,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'This is how PaisaPatri records your money '
                      'without you typing it in.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    SizedBox(height: 24),
                    _InfoCard(
                      heading: 'Why it is needed',
                      body:
                          'Your bank and eSewa send a notification for '
                          'each payment. Reading these lets the app '
                          'record transactions for you.',
                    ),
                    _InfoCard(
                      heading: 'Only money messages',
                      body:
                          'The app only looks for payments. '
                          'Every other notification is ignored.',
                    ),
                    _InfoCard(
                      heading: 'You stay in control',
                      body:
                          'You can turn this off any time '
                          "in your phone's settings.",
                    ),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () => _allow(context, ref),
                child: const Text('Allow access'),
              ),
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.brandPrimary,
                ),
                onPressed: () => _goNext(context),
                child: const Text('Not now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One white card with a heading and a short sentence.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.heading, required this.body});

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
