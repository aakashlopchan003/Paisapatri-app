import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../capture/presentation/providers/capture_providers.dart';

/// The Settings tab. More rows are added as settings are built.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _openNotificationAccess(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final opened = await ref.read(notificationAccessProvider).openSettings();
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Could not open settings. Search your phone settings for '
          '"Notification access".',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(
              Icons.notifications_outlined,
              color: AppColors.brandPrimary,
            ),
            title: const Text('Notification access'),
            subtitle: const Text(
              'Turn payment capture on or off',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openNotificationAccess(context, ref),
          ),
        ],
      ),
    );
  }
}
