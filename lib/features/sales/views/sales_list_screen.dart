import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../controllers/sales_controller.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/common_widgets.dart';

class SalesListScreen extends ConsumerWidget {
  const SalesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sales = ref.watch(salesProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const Text('Sales', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('${sales.length} records', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
            ),
            Expanded(
              child: sales.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.receipt_long_outlined,
                      title: 'No sales yet',
                      message: 'Create your first sale to get started',
                      actionText: 'New Sale',
                      onAction: () => context.push('/sales/new'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                      itemCount: sales.length,
                      itemBuilder: (context, i) {
                        final sale = sales[i];
                        final paymentColor = sale.paymentMethod.toValue() == 'Cash'
                            ? AppColors.cashColor
                            : sale.paymentMethod.toValue() == 'UPI'
                                ? AppColors.upiColor
                                : AppColors.cardColor;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(color: AppColors.secondarySurface, borderRadius: BorderRadius.circular(12)),
                                    child: const Icon(Icons.receipt_long_rounded, color: AppColors.secondary, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(sale.customerName ?? 'Walk-in', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                        const SizedBox(height: 2),
                                        Text(AppDateUtils.relativeTime(sale.saleDate), style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(CurrencyUtils.format(sale.totalAmount), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.secondary)),
                                      const SizedBox(height: 4),
                                      StatusChip(label: sale.paymentMethod.toValue(), color: paymentColor, icon: Icons.payment_rounded),
                                    ],
                                  ),
                                ],
                              ),
                              if (sale.items != null && sale.items!.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Container(height: 0.5, color: AppColors.divider),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Text('${sale.itemCount} items', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                    const Spacer(),
                                    Text('GST: ${CurrencyUtils.format(sale.gstAmount)}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/sales/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Sale'),
        backgroundColor: AppColors.secondary,
      ),
    );
  }
}
