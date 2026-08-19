import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../controllers/medicines_controller.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/widgets/common_widgets.dart';

class MedicinesListScreen extends ConsumerStatefulWidget {
  const MedicinesListScreen({super.key});
  @override
  ConsumerState<MedicinesListScreen> createState() => _MedicinesListScreenState();
}

class _MedicinesListScreenState extends ConsumerState<MedicinesListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final selectedCat = ref.watch(selectedCategoryProvider);
    final medicines = ref.watch(filteredMedicinesProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  const Text('Medicines', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('${medicines.length} items', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
            ),

            // Search
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: AppSearchBar(
                hint: 'Search medicines, brands...',
                onChanged: (q) {
                  setState(() => _searchQuery = q);
                  ref.read(medicineSearchProvider.notifier).state = q;
                },
              ),
            ),

            // Category Filters
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                itemCount: categories.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('All'),
                        selected: selectedCat == null,
                        onSelected: (_) => ref.read(selectedCategoryProvider.notifier).state = null,
                        selectedColor: AppColors.primarySurface,
                        checkmarkColor: AppColors.primary,
                      ),
                    );
                  }
                  final cat = categories[i - 1];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat.categoryName),
                      selected: selectedCat == cat.categoryId,
                      onSelected: (_) => ref.read(selectedCategoryProvider.notifier).state =
                          selectedCat == cat.categoryId ? null : cat.categoryId,
                      selectedColor: AppColors.primarySurface,
                      checkmarkColor: AppColors.primary,
                    ),
                  );
                },
              ),
            ),

            // Medicine List
            Expanded(
              child: medicines.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.medication_outlined,
                      title: _searchQuery.isNotEmpty ? 'No medicines found' : 'No medicines yet',
                      message: _searchQuery.isNotEmpty ? 'Try a different search term' : 'Add your first medicine to get started',
                      actionText: 'Add Medicine',
                      onAction: () => context.push('/medicines/add'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
                      itemCount: medicines.length,
                      itemBuilder: (context, i) => _buildMedicineCard(context, medicines[i]),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/medicines/add'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Medicine'),
      ),
    );
  }

  Widget _buildMedicineCard(BuildContext context, dynamic medicine) {
    final stockColor = medicine.isOutOfStock
        ? AppColors.stockOut
        : medicine.isCriticalStock
            ? AppColors.stockCritical
            : medicine.isLowStock
                ? AppColors.stockLow
                : AppColors.stockGood;

    return GestureDetector(
      onTap: () => context.push('/medicines/edit', extra: medicine.medicineId),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.medication_rounded, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(medicine.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    '${medicine.brand ?? ''} • ${medicine.categoryName ?? ''}',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(CurrencyUtils.format(medicine.sellingPrice), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      const SizedBox(width: 8),
                      if (medicine.mrp > medicine.sellingPrice)
                        Text(CurrencyUtils.format(medicine.mrp), style: TextStyle(fontSize: 11, color: AppColors.textHint, decoration: TextDecoration.lineThrough)),
                    ],
                  ),
                ],
              ),
            ),
            // Stock
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusChip(
                  label: medicine.isOutOfStock ? 'Out of Stock' : '${medicine.stock} in stock',
                  color: stockColor,
                  icon: medicine.isOutOfStock ? Icons.cancel_rounded : medicine.isLowStock ? Icons.warning_rounded : Icons.check_circle_rounded,
                ),
                const SizedBox(height: 6),
                Text('GST ${medicine.gstPercentage.toStringAsFixed(0)}%', style: TextStyle(fontSize: 10, color: AppColors.textHint)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
