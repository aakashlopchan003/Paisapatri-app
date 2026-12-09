import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../shared/widgets/transaction_tile.dart';
import '../../domain/repositories/transaction_repository.dart';

/// Lists every transaction the repository returns.
class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key, required this.repository});

  final TransactionRepository repository;

  @override
  Widget build(BuildContext context) {
    final transactions = repository.loadAll();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: transactions.isEmpty
          ? const Center(
              child: Text(
                'Your transactions will appear here.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final item in transactions)
                  TransactionTile(
                    title: item.title,
                    category: item.category,
                    amount: item.amount,
                  ),
              ],
            ),
    );
  }
}
