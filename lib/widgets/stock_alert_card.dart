import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StockAlertCard extends StatelessWidget {
  const StockAlertCard({
    super.key,
    required this.productName,
    required this.stockLeft,
    this.onRestock,
  });

  final String productName;
  final int stockLeft;
  final VoidCallback? onRestock;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warningRed.withOpacity( 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.warningRed,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.warning_rounded, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Low Stock: $productName - Only $stockLeft left in stock.',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onRestock,
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: AppColors.indigoGlow.withOpacity( 0.7),
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              shadowColor: AppColors.indigoGlow.withOpacity( 0.35),
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: const Text('Restock Now'),
          ),
        ],
      ),
    );
  }
}
