import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/inventory_model.dart';
import '../../medicines/controllers/medicines_controller.dart';

final inventoryProvider = Provider<List<Inventory>>((ref) {
  final medicines = ref.watch(medicinesProvider);
  return medicines.map((m) => Inventory(
    medicineId: int.tryParse(m.id) ?? m.id.hashCode,
    medicineName: m.name,
    brand: m.brand,
    categoryName: m.categoryName,
    totalStock: m.stock ?? 0,
    mrp: m.mrp,
    sellingPrice: m.sellingPrice,
  )).toList();
});

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});
  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String _filter = 'All'; // All, Low Stock, Out of Stock

  @override
  Widget build(BuildContext context) {
    final inventory = ref.watch(inventoryProvider);
    final filtered = _filter == 'All'
        ? inventory
        : _filter == 'Low Stock'
            ? inventory.where((i) => i.isLowStock || i.isCriticalStock).toList()
            : inventory.where((i) => i.isOutOfStock).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Inventory', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  if (ref.watch(authProvider).user?.isOwner == true)
                    Text('Total value: ${CurrencyUtils.format(inventory.fold(0.0, (s, i) => s + i.stockValue))}', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
            ),
            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: ['All', 'Low Stock', 'Out of Stock'].map((f) {
                  final isSelected = _filter == f;
                  final count = f == 'All' ? inventory.length : f == 'Low Stock'
                      ? inventory.where((i) => i.isLowStock || i.isCriticalStock).length
                      : inventory.where((i) => i.isOutOfStock).length;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text('$f ($count)'),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _filter = f),
                      selectedColor: f == 'Out of Stock' ? AppColors.errorLight : f == 'Low Stock' ? AppColors.warningLight : AppColors.primarySurface,
                      checkmarkColor: f == 'Out of Stock' ? AppColors.error : f == 'Low Stock' ? AppColors.warning : AppColors.primary,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyStateWidget(icon: Icons.inventory_2_outlined, title: 'No items in this filter')
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final inv = filtered[i];
                        final stockColor = inv.isOutOfStock ? AppColors.stockOut : inv.isCriticalStock ? AppColors.stockCritical : inv.isLowStock ? AppColors.stockLow : AppColors.stockGood;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 4, height: 40,
                                decoration: BoxDecoration(color: stockColor, borderRadius: BorderRadius.circular(2)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(inv.medicineName ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  Text('${inv.brand ?? ''} • ${inv.categoryName ?? ''}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                                ],
                              )),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('${inv.totalStock}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: stockColor)),
                                  Text('units', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
