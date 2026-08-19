import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../controllers/purchases_controller.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/common_widgets.dart';

class PurchasesListScreen extends ConsumerWidget {
  const PurchasesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchases = ref.watch(purchasesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchases'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
      ),
      body: purchases.isEmpty
          ? EmptyStateWidget(icon: Icons.local_shipping_outlined, title: 'No purchases yet', actionText: 'Add Purchase', onAction: () => context.push('/purchases/new'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: purchases.length,
              itemBuilder: (context, i) {
                final p = purchases[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
                  child: Row(
                    children: [
                      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.local_shipping_rounded, color: AppColors.primary, size: 20)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.supplierName ?? 'Supplier', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text('${AppDateUtils.formatDisplay(p.purchaseDate)} • ${p.itemCount} items', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ])),
                      Text(CurrencyUtils.format(p.totalAmount), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.primary)),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/purchases/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Purchase'),
      ),
    );
  }
}
