import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../shared/widgets/transaction_tile.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../domain/monthly_spending.dart';
import '../widgets/summary_card.dart';

/// The first screen: this month's spending and the newest transactions.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    this.budget,
    this.now,
  });

  final TransactionRepository repository;

  /// The monthly budget, or null if the user has not set one.
  final double? budget;

  /// Tests set the date; the app uses the phone's clock.
  final DateTime Function()? now;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Transaction>> _transactions;
  late final StreamSubscription<void> _changes;
  SourceFilter _filter = SourceFilter.all;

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
        title: const Text('PaisaPatri'),
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: FutureBuilder<List<Transaction>>(
        future: _transactions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load your transactions.'),
            );
          }
          final transactions = snapshot.data;
          if (transactions == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (transactions.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No transactions yet. Your payments will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }
          return _content(transactions);
        },
      ),
    );
  }

  Widget _content(List<Transaction> transactions) {
    final now = (widget.now ?? DateTime.now)();
    final spending = MonthlySpending.from(
      transactions,
      now: now,
      filter: _filter,
    );
    // The budget covers all spending, whichever source is shown.
    final allSpent = MonthlySpending.from(transactions, now: now).total;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<SourceFilter>(
          segments: const [
            ButtonSegment(value: SourceFilter.all, label: Text('All')),
            ButtonSegment(value: SourceFilter.bank, label: Text('Bank')),
            ButtonSegment(value: SourceFilter.wallet, label: Text('Wallet')),
          ],
          selected: {_filter},
          onSelectionChanged: (chosen) =>
              setState(() => _filter = chosen.single),
        ),
        const SizedBox(height: 12),
        SummaryCard(
          total: spending.total,
          toReview: spending.toReview,
          budget: widget.budget,
          budgetSpent: allSpent,
        ),
        const SizedBox(height: 16),
        const Text(
          'Recent transactions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (spending.recent.isEmpty)
          const Text(
            'Nothing from this source yet.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        for (final item in spending.recent)
          TransactionTile(
            title: item.title,
            category: item.category,
            amount: item.amount,
            bank: item.bank,
          ),
      ],
    );
  }
}
