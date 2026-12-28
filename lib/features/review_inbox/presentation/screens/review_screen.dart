import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../parsing/domain/categoriser/categoriser.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../widgets/review_item_card.dart';

/// The review inbox: unclear items wait here in a list (batched review).
/// Nothing pops up after a payment.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.repository});

  final TransactionRepository repository;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late Future<List<Transaction>> _transactions;
  late final StreamSubscription<void> _changes;

  /// Ids moved to the bottom, in the order they were skipped.
  final _skipped = <String?>[];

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

  Future<void> _pickCategory(Transaction item) async {
    final category = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => ListView(
        children: [
          for (final name in categories)
            if (name != 'Uncategorised')
              ListTile(
                title: Text(name),
                onTap: () => Navigator.of(context).pop(name),
              ),
        ],
      ),
    );
    if (category == null) return;

    await widget.repository.save(
      Transaction(
        id: item.id,
        title: item.title,
        category: category,
        amount: item.amount,
        date: item.date,
        bank: item.bank,
        remark: item.remark,
        myNote: item.myNote,
        accountMask: item.accountMask,
      ),
    );
  }

  void _skip(Transaction item) {
    setState(() {
      _skipped
        ..remove(item.id)
        ..add(item.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review'),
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
          final all = snapshot.data;
          if (all == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final waiting = all.where((t) => t.needsReview).toList();
          if (waiting.isEmpty) {
            return const Center(
              child: Text(
                'Nothing to review.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }
          final items = [
            ...waiting.where((t) => !_skipped.contains(t.id)),
            for (final id in _skipped) ...waiting.where((t) => t.id == id),
          ];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final item in items)
                ReviewItemCard(
                  key: ValueKey(item.id),
                  title: item.title,
                  amount: item.amount,
                  reason: item.reviewReason ?? 'Needs a look',
                  onPickCategory: () => _pickCategory(item),
                  onSkip: () => _skip(item),
                ),
            ],
          );
        },
      ),
    );
  }
}
