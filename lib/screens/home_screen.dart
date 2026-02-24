import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dukaan_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_chat_card.dart';
import '../widgets/glow_mic_button.dart';
import '../widgets/sales_summary_card.dart';
import '../widgets/stock_alert_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DukaanProvider>(
      builder: (context, provider, _) {
        final messages = provider.chatMessages.take(2).toList().reversed.toList();
        final lowStock = provider.lowestStockItem;

        return Scaffold(
          extendBody: true,
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: GlowMicButton(
            isListening: provider.isListening,
            onPressed: provider.toggleListening,
          ),
          appBar: AppBar(
            title: const Text(
              'Dukaan Saathi',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1A1C28), Color(0x001A1C28)],
                ),
              ),
            ),
          ),
          body: Container(
            decoration: const BoxDecoration(gradient: AppTheme.pageBackground),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final msg in messages) ...[
                      GlassChatCard(message: msg),
                      const SizedBox(height: 12),
                    ],
                    SalesSummaryCard(
                      todaySales: provider.todaysSales,
                      weeklySales: provider.weeklySales,
                      growthPercent: 15.8,
                    ),
                    const SizedBox(height: 14),
                    StockAlertCard(
                      productName: lowStock?.name ?? 'Chips',
                      stockLeft: lowStock?.stock ?? 5,
                      onRestock: () {
                        provider.processVoiceCommand(
                          'add 20 packets of ${lowStock?.name ?? 'Chips'} to stock',
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    _insightsGrid(provider),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _insightsGrid(DukaanProvider provider) {
    final totalUdhar = provider.credits
        .where((entry) => !entry.isSettled)
        .fold<double>(0.0, (sum, entry) => sum + entry.amount);

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _miniInsight(
          title: 'Daily Profit',
          value: '₹${provider.dailyProfit.toStringAsFixed(0)}',
          color: AppColors.successGreen,
        ),
        _miniInsight(
          title: 'Open Udhar',
          value: '₹${totalUdhar.toStringAsFixed(0)}',
          color: AppColors.indigoGlow,
        ),
        _miniInsight(
          title: 'Expenses',
          value: '₹${provider.expenses.fold<double>(0, (s, e) => s + e.amount).toStringAsFixed(0)}',
          color: AppColors.warningRed,
        ),
        _miniInsight(
          title: 'Stock Risk',
          value: provider.stockPrediction.entries.isEmpty
              ? 'No data'
              : '${provider.stockPrediction.values.reduce((a, b) => a < b ? a : b).toStringAsFixed(1)} days',
          color: AppColors.textSecondary,
        ),
      ],
    );
  }

  Widget _miniInsight({
    required String title,
    required String value,
    required Color color,
  }) {
    return SizedBox(
      width: 170,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity( 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
