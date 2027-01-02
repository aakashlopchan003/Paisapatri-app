import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../shared/format/rupees.dart';
import '../../../../shared/widgets/transaction_tile.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/month_view.dart';
import '../../domain/repositories/transaction_repository.dart';

/// One month of transactions, grouped by day.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key, required this.repository, this.now});

  final TransactionRepository repository;

  /// Tests set the date; the app uses the phone's clock.
  final DateTime Function()? now;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  /// Loaded when the tab opens and again when something is saved, not on
  /// every rebuild.
  late Future<List<Transaction>> _transactions;
  late final StreamSubscription<void> _changes;

  FlowFilter _filter = FlowFilter.all;

  /// The month picked with the arrows. Null shows the newest month that has
  /// transactions.
  DateTime? _month;

  static const _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];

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
          return _content(transactions);
        },
      ),
    );
  }

  Widget _content(List<Transaction> transactions) {
    final now = (widget.now ?? DateTime.now)();
    final months = [
      for (final t in transactions) DateTime(t.date.year, t.date.month),
    ]..sort();
    final month = _month ?? months.last;
    final current = DateTime(now.year, now.month);
    final last = months.last.isAfter(current) ? months.last : current;
    final view = MonthView.from(transactions, month: month, filter: _filter);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              icon: const Icon(Icons.chevron_left),
              onPressed: month.isAfter(months.first)
                  ? () => setState(
                      () => _month = DateTime(month.year, month.month - 1),
                    )
                  : null,
            ),
            Expanded(
              child: Text(
                '${_monthNames[month.month - 1]} ${month.year}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              icon: const Icon(Icons.chevron_right),
              onPressed: month.isBefore(last)
                  ? () => setState(
                      () => _month = DateTime(month.year, month.month + 1),
                    )
                  : null,
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _total('Spent', view.spent, AppColors.expense),
              _total('Received', view.received, AppColors.income),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<FlowFilter>(
          segments: const [
            ButtonSegment(value: FlowFilter.all, label: Text('All')),
            ButtonSegment(value: FlowFilter.moneyOut, label: Text('Money out')),
            ButtonSegment(value: FlowFilter.moneyIn, label: Text('Money in')),
          ],
          selected: {_filter},
          onSelectionChanged: (chosen) =>
              setState(() => _filter = chosen.single),
        ),
        if (view.days.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: _Message('Nothing to show in this month.'),
          ),
        for (final group in view.days) ...[
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _dayName(group.day, now),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (group.total > 0)
                  Text(
                    '${_filter == FlowFilter.moneyIn ? 'Received' : 'Spent'} '
                    '${rupees(group.total)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          for (final item in group.items)
            TransactionTile(
              title: item.title,
              category: item.category,
              amount: item.amount,
              bank: item.bank,
            ),
        ],
      ],
    );
  }

  Widget _total(String label, double amount, Color color) => Expanded(
    child: Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        FittedBox(
          child: Text(
            rupees(amount),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );

  String _dayName(DateTime day, DateTime now) {
    if (day == DateTime(now.year, now.month, now.day)) return 'Today';
    if (day == DateTime(now.year, now.month, now.day - 1)) return 'Yesterday';
    return '${day.day} ${_monthNames[day.month - 1]}';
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
