import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../format/rupees.dart';

/// One row in a transaction list, used by Home, Transactions and Review.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.title,
    required this.category,
    required this.amount,
    this.bank,
  });

  final String title;
  final String category;
  final String? bank;

  /// Positive means money in. Negative means money out.
  final double amount;

  static const _icons = {
    'Food & Dining': Icons.restaurant,
    'Groceries': Icons.local_grocery_store,
    'Transport': Icons.directions_bus,
    'Travel & Tickets': Icons.flight,
    'Entertainment & Leisure': Icons.movie,
    'Shopping': Icons.shopping_bag,
    'Utilities & Bills': Icons.lightbulb,
    'Mobile & Internet': Icons.smartphone,
    'Rent/Housing': Icons.home,
    'Insurance': Icons.shield,
    'Loan/EMI/Credit Card': Icons.credit_card,
    'Education': Icons.school,
    'Healthcare': Icons.local_hospital,
    'Government & Taxes': Icons.account_balance,
    'Bank Charges & Fees': Icons.receipt,
    'Cash Withdrawal': Icons.atm,
    'Savings & Investment': Icons.savings,
    'Salary': Icons.work,
    'Bonus': Icons.card_giftcard,
    'Reward/Cashback': Icons.redeem,
    'Interest': Icons.percent,
    'Other Income': Icons.payments,
    'Transfer': Icons.swap_horiz,
    'Wallet Load': Icons.account_balance_wallet,
    'Refund/Reversal': Icons.undo,
    'Uncategorised': Icons.help_outline,
  };

  @override
  Widget build(BuildContext context) {
    // A wallet load only moves the user's own money, so it has no sign or
    // colour and does not look like spending or income.
    final isLoad = category == 'Wallet Load';
    final isIncome = amount > 0;
    final sign = isLoad ? '' : (isIncome ? '+ ' : '- ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.mint,
        foregroundColor: AppColors.brandPrimary,
        child: Icon(_icons[category] ?? Icons.payments, size: 20),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        bank == null ? category : '$category · $bank',
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: Text(
        // The sign is shown as well as the colour, so the row is readable
        // without relying on colour alone.
        '$sign${rupees(amount.abs())}',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isLoad
              ? AppColors.textSecondary
              : (isIncome ? AppColors.income : AppColors.expense),
        ),
      ),
    );
  }
}
