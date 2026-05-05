import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/sale_model.dart';

class NewSaleScreen extends ConsumerStatefulWidget {
  const NewSaleScreen({super.key});
  @override
  ConsumerState<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends ConsumerState<NewSaleScreen> {
  String _searchQuery = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartProvider.notifier).clearCart();
      ref.read(selectedPaymentProvider.notifier).state = 'Cash';
      ref.read(selectedCustomerProvider.notifier).state = null;
    });
  }

  void _completeSale() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add items to cart first')));
      return;
    }
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 800));

    final cartNotifier = ref.read(cartProvider.notifier);
    final payment = ref.read(selectedPaymentProvider);
    final customer = ref.read(selectedCustomerProvider);

    final sale = Sale(
      saleId: DateTime.now().millisecondsSinceEpoch,
      customerId: customer?.customerId,
      customerName: customer?.name ?? 'Walk-in Customer',
      saleDate: DateTime.now(),
      totalAmount: cartNotifier.grandTotal,
      gstAmount: cartNotifier.totalGst,
      paymentMethod: payment,
      items: cart,
    );

    ref.read(salesProvider.notifier).addSale(sale);

    // Update stock
    for (final item in cart) {
      final medicines = ref.read(medicinesProvider);
      final med = medicines.where((m) => m.medicineId == item.medicineId).firstOrNull;
      if (med != null) {
        ref.read(medicinesProvider.notifier).updateStock(
          item.medicineId, (med.stock ?? 0) - item.quantity,
        );
      }
    }

    ref.read(cartProvider.notifier).clearCart();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sale completed successfully! 🎉'), backgroundColor: Colors.green),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final medicines = ref.watch(medicinesProvider);
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final payment = ref.watch(selectedPaymentProvider);
    final customers = ref.watch(customersProvider);
    final selectedCustomer = ref.watch(selectedCustomerProvider);

    final filtered = _searchQuery.isEmpty
        ? <dynamic>[]
        : medicines.where((m) =>
            m.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (m.brand?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
          ).take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Sale'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Selection
                  DropdownButtonFormField<int>(
                    initialValue: selectedCustomer?.customerId,
                    decoration: const InputDecoration(labelText: 'Customer (Optional)', prefixIcon: Icon(Icons.person_outline_rounded, size: 20)),
                    items: customers.map((c) => DropdownMenuItem(value: c.customerId, child: Text(c.name))).toList(),
                    onChanged: (id) {
                      final cust = customers.where((c) => c.customerId == id).firstOrNull;
                      ref.read(selectedCustomerProvider.notifier).state = cust;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Medicine Search
                  const Text('Add Medicines', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  AppSearchBar(
                    hint: 'Search medicines to add...',
                    onChanged: (q) => setState(() => _searchQuery = q),
                  ),

                  // Search Results
                  if (filtered.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Column(
                        children: filtered.map((m) => ListTile(
                          dense: true,
                          leading: const Icon(Icons.medication_rounded, size: 20, color: AppColors.primary),
                          title: Text(m.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          subtitle: Text('${m.brand ?? ''} • Stock: ${m.stock ?? 0}', style: const TextStyle(fontSize: 11)),
                          trailing: Text(CurrencyUtils.format(m.sellingPrice), style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                          onTap: () {
                            if ((m.stock ?? 0) <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Out of stock!')));
                              return;
                            }
                            ref.read(cartProvider.notifier).addItem(SaleItem(
                              medicineId: m.medicineId,
                              medicineName: m.name,
                              quantity: 1,
                              price: m.sellingPrice,
                              gstPercentage: m.gstPercentage,
                            ));
                            setState(() => _searchQuery = '');
                          },
                        )).toList(),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Cart Items
                  if (cart.isNotEmpty) ...[
                    const Text('Cart', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    ...cart.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.medicineName ?? 'Medicine', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                Text('${CurrencyUtils.format(item.price)} × ${item.quantity}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          // Quantity controls
                          Container(
                            decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(icon: const Icon(Icons.remove, size: 16), constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                  onPressed: () => cartNotifier.updateQuantity(item.medicineId, item.quantity - 1)),
                                Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                IconButton(icon: const Icon(Icons.add, size: 16), constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                  onPressed: () => cartNotifier.updateQuantity(item.medicineId, item.quantity + 1)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(CurrencyUtils.format(item.lineTotal), style: const TextStyle(fontWeight: FontWeight.w700)),
                          IconButton(icon: const Icon(Icons.close, size: 16, color: AppColors.error), onPressed: () => cartNotifier.removeItem(item.medicineId)),
                        ],
                      ),
                    )),

                    const SizedBox(height: 16),
                    // Payment Method
                    const Text('Payment Method', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: AppConstants.paymentMethods.map((method) {
                        final isSelected = payment == method;
                        final color = method == 'Cash' ? AppColors.cashColor : method == 'UPI' ? AppColors.upiColor : AppColors.cardColor;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => ref.read(selectedPaymentProvider.notifier).state = method,
                            child: Container(
                              margin: EdgeInsets.only(right: method != 'Card' ? 8 : 0),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? color.withValues(alpha: 0.12) : AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: isSelected ? color : AppColors.divider, width: isSelected ? 1.5 : 0.5),
                              ),
                              child: Center(child: Text(method, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isSelected ? color : AppColors.textSecondary))),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Summary
          if (cart.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))],
              ),
              child: Column(
                children: [
                  Row(children: [
                    const Text('Subtotal', style: TextStyle(color: AppColors.textSecondary)),
                    const Spacer(),
                    Text(CurrencyUtils.format(cartNotifier.subtotal)),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Text('GST', style: TextStyle(color: AppColors.textSecondary)),
                    const Spacer(),
                    Text(CurrencyUtils.format(cartNotifier.totalGst)),
                  ]),
                  const Divider(height: 16),
                  Row(children: [
                    const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text(CurrencyUtils.format(cartNotifier.grandTotal), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.secondary)),
                  ]),
                  const SizedBox(height: 16),
                  AppButton(text: 'Complete Sale', onPressed: _completeSale, isLoading: _saving, width: double.infinity, icon: Icons.check_circle_rounded),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
