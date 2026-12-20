import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../shared/widgets/transaction_tile.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

/// Lists every transaction the repository returns.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key, required this.repository});

  final TransactionRepository repository;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  /// Loaded when the tab opens and again when something is saved, not on
  /// every rebuild.
  late Future<List<Transaction>> _transactions;
  late final StreamSubscription<void> _changes;

  @override
  void initState() {
    super.initState();
    _transactions = widget.repository.loadAll();
    _changes = widget.repository.changes.listen((_) {
      setState(() {
        _transactions = widget.repository.loadAll();
      });
    });
  }

  @override
  void dispose() {
    _changes.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: FutureBuilder<List<Transaction>>(
        future: _transactions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _Message('Could not load your transactions.');
          }
          final transactions = snapshot.data;
          if (transactions == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (transactions.isEmpty) {
            return const _Message('Your transactions will appear here.');
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final item in transactions)
                TransactionTile(
                  title: item.title,
                  category: item.category,
                  amount: item.amount,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(text, style: const TextStyle(color: AppColors.textSecondary)),
    );
  }
}
