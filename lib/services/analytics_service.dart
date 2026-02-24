import '../models/expense.dart';
import '../models/product.dart';
import '../models/sale.dart';

class AnalyticsService {
  double todaysSales(List<Sale> sales) {
    final now = DateTime.now();
    return sales
        .where((sale) =>
            sale.createdAt.year == now.year &&
            sale.createdAt.month == now.month &&
            sale.createdAt.day == now.day)
        .fold(0.0, (sum, sale) => sum + sale.totalAmount);
  }

  double weeklySales(List<Sale> sales) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return sales
        .where((sale) => sale.createdAt.isAfter(weekAgo))
        .fold(0.0, (sum, sale) => sum + sale.totalAmount);
  }

  double dailyProfit({
    required List<Sale> sales,
    required List<Expense> expenses,
  }) {
    return todaysSales(sales) -
        expenses
            .where((expense) {
              final now = DateTime.now();
              return expense.createdAt.year == now.year &&
                  expense.createdAt.month == now.month &&
                  expense.createdAt.day == now.day;
            })
            .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  Map<String, double> movingAverageStockPrediction({
    required List<Product> products,
    required List<Sale> sales,
    int windowDays = 7,
  }) {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: windowDays));

    final result = <String, double>{};
    for (final product in products) {
      final soldQty = sales
          .where((sale) =>
              sale.productId == product.id && sale.createdAt.isAfter(start))
          .fold<int>(0, (sum, sale) => sum + sale.quantity);

      final avgDailyUsage = soldQty / windowDays;
      final daysRemaining = avgDailyUsage == 0 ? 999 : product.stock / avgDailyUsage;
      result[product.name] = daysRemaining;
    }
    return result;
  }
}
