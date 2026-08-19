import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/color_constants.dart';
import '../../../core/utils/currency_utils.dart';
import '../../sales/controllers/sales_controller.dart';
import '../../medicines/controllers/medicines_controller.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sales = ref.watch(salesProvider);
    final medicines = ref.watch(medicinesProvider);

    final totalRevenue = sales.fold(0.0, (s, sale) => s + sale.totalAmount);
    final totalGst = sales.fold(0.0, (s, sale) => s + sale.gstAmount);
    final avgSale = sales.isNotEmpty ? totalRevenue / sales.length : 0.0;

    // Payment breakdown
    final cashSales = sales.where((s) => s.paymentMethod == 'Cash').fold(0.0, (sum, s) => sum + s.totalAmount);
    final upiSales = sales.where((s) => s.paymentMethod == 'UPI').fold(0.0, (sum, s) => sum + s.totalAmount);
    final cardSales = sales.where((s) => s.paymentMethod == 'Card').fold(0.0, (sum, s) => sum + s.totalAmount);

    // Top selling (by frequency in cart items)
    final topMeds = <int, int>{};
    for (final sale in sales) {
      for (final item in sale.items ?? []) {
        topMeds[item.medicineId] = (topMeds[item.medicineId] ?? 0) + item.quantity as int;
      }
    }
    final sorted = topMeds.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards
            Row(children: [
              _summaryCard('Total Revenue', CurrencyUtils.format(totalRevenue), AppColors.primary),
              const SizedBox(width: 12),
              _summaryCard('Total GST', CurrencyUtils.format(totalGst), AppColors.accent),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              _summaryCard('Avg. Sale', CurrencyUtils.format(avgSale), AppColors.secondary),
              const SizedBox(width: 12),
              _summaryCard('Transactions', '${sales.length}', AppColors.info),
            ]),

            const SizedBox(height: 24),
            // Payment Breakdown Pie Chart
            const Text('Payment Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            if (totalRevenue > 0)
              SizedBox(
                height: 200,
                child: Row(
                  children: [
                    Expanded(
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                          sections: [
                            if (cashSales > 0) PieChartSectionData(value: cashSales, title: '${(cashSales / totalRevenue * 100).toStringAsFixed(0)}%', color: AppColors.cashColor, radius: 50, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                            if (upiSales > 0) PieChartSectionData(value: upiSales, title: '${(upiSales / totalRevenue * 100).toStringAsFixed(0)}%', color: AppColors.upiColor, radius: 50, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                            if (cardSales > 0) PieChartSectionData(value: cardSales, title: '${(cardSales / totalRevenue * 100).toStringAsFixed(0)}%', color: AppColors.cardColor, radius: 50, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _legend('Cash', AppColors.cashColor, CurrencyUtils.format(cashSales)),
                        const SizedBox(height: 8),
                        _legend('UPI', AppColors.upiColor, CurrencyUtils.format(upiSales)),
                        const SizedBox(height: 8),
                        _legend('Card', AppColors.cardColor, CurrencyUtils.format(cardSales)),
                      ],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),
            // Top Selling
            const Text('Top Selling Medicines', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...sorted.take(5).map((entry) {
              final med = medicines.where((m) => m.medicineId == entry.key).firstOrNull;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.divider)),
                child: Row(children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text('${sorted.indexOf(entry) + 1}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(med?.name ?? 'Medicine #${entry.key}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                  Text('${entry.value} units', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                ]),
              );
            }),

            const SizedBox(height: 24),
            // Inventory Summary
            const Text('Inventory Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(children: [
              _summaryCard('Total Items', '${medicines.length}', AppColors.primary),
              const SizedBox(width: 12),
              _summaryCard('Out of Stock', '${medicines.where((m) => m.isOutOfStock).length}', AppColors.error),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
        ]),
      ),
    );
  }

  Widget _legend(String label, Color color, String value) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        Text(value, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ]),
    ]);
  }
}
