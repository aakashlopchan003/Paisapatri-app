import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// The mint card at the top of Home.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.total, this.toReview = 0});

  final double total;
  final int toReview;

  /// Lakh style, such as Rs. 1,23,456.00.
  static String rupees(double amount) {
    final parts = amount.toStringAsFixed(2).split('.');
    var whole = parts[0];
    if (whole.length > 3) {
      final head = whole
          .substring(0, whole.length - 3)
          .replaceAll(RegExp(r'\B(?=(\d{2})+$)'), ',');
      whole = '$head,${whole.substring(whole.length - 3)}';
    }
    return 'Rs. $whole.${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spent this month',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            rupees(total),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          if (toReview > 0) ...[
            const SizedBox(height: 8),
            Text(
              '$toReview to review',
              style: const TextStyle(color: AppColors.review),
            ),
          ],
        ],
      ),
    );
  }
}
