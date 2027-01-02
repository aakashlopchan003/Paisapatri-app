import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../backup/presentation/screens/backup_actions.dart';
import '../../../capture/presentation/providers/capture_providers.dart';
import '../../../capture/presentation/providers/own_wallet_providers.dart';
import '../../../dashboard/presentation/widgets/summary_card.dart';
import '../../../onboarding/presentation/providers/pay_day_providers.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../widgets/esewa_number_dialog.dart';
import '../widgets/monthly_budget_dialog.dart';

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

  Future<void> _editEsewaNumber(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) async {
    final number = await showDialog<String>(
      context: context,
      builder: (_) => EsewaNumberDialog(current: current),
    );
    if (number == null || !context.mounted) return;

    final wallet = ref.read(ownWalletRepositoryProvider);
    final transactions = ref.read(transactionRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    await wallet.saveEsewaNumber(number);
    if (context.mounted) ref.invalidate(esewaNumberProvider);
    final changed = await wallet.relabelLoads(transactions);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          changed == 0
              ? 'Number saved.'
              : 'Number saved. Saved payments corrected: $changed.',
        ),
      ),
    );
  }

  Future<void> _editBudget(
    BuildContext context,
    WidgetRef ref,
    double? current,
  ) async {
    final entered = await showDialog<String>(
      context: context,
      builder: (_) => MonthlyBudgetDialog(current: current),
    );
    if (entered == null || !context.mounted) return;

    await ref
        .read(payDayRepositoryProvider)
        .saveMonthlyBudget(MonthlyBudgetDialog.parse(entered));
    if (context.mounted) ref.invalidate(monthlyBudgetProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esewaNumber = ref.watch(esewaNumberProvider).value;
    final budget = ref.watch(monthlyBudgetProvider).value;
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
          ListTile(
            leading: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppColors.brandPrimary,
            ),
            title: const Text('My wallet number'),
            subtitle: Text(
              esewaNumber ??
                  'Add it, so money sent to others counts as spending',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editEsewaNumber(context, ref, esewaNumber),
          ),
          ListTile(
            leading: const Icon(
              Icons.savings_outlined,
              color: AppColors.brandPrimary,
            ),
            title: const Text('Monthly budget'),
            subtitle: Text(
              budget == null
                  ? 'Set a limit to see what is left on Home'
                  : SummaryCard.rupees(budget),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editBudget(context, ref, budget),
          ),
          ListTile(
            leading: const Icon(
              Icons.save_alt_outlined,
              color: AppColors.brandPrimary,
            ),
            title: const Text('Create backup'),
            subtitle: const Text(
              'Save a copy locked with a password',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => createBackup(context, ref),
          ),
          ListTile(
            leading: const Icon(
              Icons.restore_outlined,
              color: AppColors.brandPrimary,
            ),
            title: const Text('Restore backup'),
            subtitle: const Text(
              'Add the payments from a backup file',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => restoreBackup(context, ref),
          ),
        ],
      ),
    );
  }
}
