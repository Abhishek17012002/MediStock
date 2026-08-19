import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../controllers/sales_controller.dart';
import '../../../core/utils/currency_utils.dart';
import '../models/sale_model.dart';
import '../../medicines/models/medicine_model.dart';
import '../../medicines/controllers/medicines_controller.dart';
import '../widgets/medicine_item_card.dart';
import '../widgets/customer_selection_card.dart';
import '../widgets/success_invoice_modal.dart';
import '../../../core/constants/app_constants.dart';

class NewSaleScreen extends ConsumerStatefulWidget {
  const NewSaleScreen({super.key});
  @override
  ConsumerState<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends ConsumerState<NewSaleScreen> with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  bool _saving = false;
  late AnimationController _cartAnimController;

  @override
  void initState() {
    super.initState();
    _cartAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartProvider.notifier).clearCart();
      ref.read(selectedPaymentProvider.notifier).state = 'Cash';
      ref.read(selectedCustomerProvider.notifier).state = null;
    });
  }

  @override
  void dispose() {
    _cartAnimController.dispose();
    super.dispose();
  }

  void _completeSale() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add items to cart first')),
      );
      return;
    }
    setState(() => _saving = true);
    
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    final cartNotifier = ref.read(cartProvider.notifier);
    final payment = ref.read(selectedPaymentProvider);
    final customer = ref.read(selectedCustomerProvider);

    final sale = Sale(
      saleId: DateTime.now().millisecondsSinceEpoch % 1000000,
      customerId: customer?.customerId,
      customerName: customer?.name ?? 'Walk-in Customer',
      customerPhone: customer?.phone,
      saleDate: DateTime.now(),
      totalAmount: cartNotifier.grandTotal,
      gstAmount: cartNotifier.totalGst,
      paymentMethod: payment,
      items: cart,
    );

    ref.read(salesProvider.notifier).addSale(sale);

    // Update stock in mock data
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
    setState(() => _saving = false);

    if (mounted) {
      // Show Success Modal
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => SuccessInvoiceModal(sale: sale),
      );
    }
  }

  void _showCartBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _buildCartBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredMedicines = ref.watch(filteredMedicinesProvider);
    final cart = ref.watch(cartProvider);
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildStickyAppBar(cart.length),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildSearchAndBarcodeSection()),
                  SliverToBoxAdapter(child: const CustomerSelectionCard()),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final medicine = filteredMedicines[index];
                          return MedicineItemCard(
                            medicine: medicine,
                            onAdd: () {
                              ref.read(cartProvider.notifier).addItem(SaleItem(
                                medicineId: medicine.medicineId,
                                medicineName: medicine.name,
                                quantity: 1,
                                price: medicine.sellingPrice,
                                gstPercentage: medicine.gstPercentage,
                                batchNo: 'B24${medicine.medicineId}K',
                              ));
                            },
                          );
                        },
                        childCount: filteredMedicines.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: cart.isNotEmpty ? _buildCollapsedCartPanel() : null,
    );
  }

  Widget _buildStickyAppBar(int cartCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
            onPressed: () => context.pop(),
          ),
          const SizedBox(width: 8),
          const Text(
            'MediStock',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          _buildAppBarAction(Icons.notifications_none_rounded),
          const SizedBox(width: 8),
          _buildCartBadge(cartCount),
        ],
      ),
    );
  }

  Widget _buildAppBarAction(IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.textPrimary),
        onPressed: () {},
      ),
    );
  }

  Widget _buildCartBadge(int count) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildAppBarAction(Icons.shopping_bag_outlined),
        if (count > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$count',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchAndBarcodeSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                onChanged: (val) {
                  ref.read(medicineSearchProvider.notifier).state = val;
                },
                decoration: const InputDecoration(
                  hintText: 'Search medicine by name or barcode',
                  hintStyle: TextStyle(color: AppColors.textHint, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary),
                  suffixIcon: Icon(Icons.mic_none_rounded, color: AppColors.textHint),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsedCartPanel() {
    final cartNotifier = ref.read(cartProvider.notifier);
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${ref.watch(cartProvider).length} Items added',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              Text(
                CurrencyUtils.format(cartNotifier.grandTotal),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.secondary),
              ),
            ],
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: _showCartBottomSheet,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Row(
              children: [
                Text('View Cart'),
                SizedBox(width: 8),
                Icon(Icons.keyboard_arrow_up_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartBottomSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.shopping_cart_rounded, color: AppColors.primary),
                    const SizedBox(width: 12),
                    const Text('Cart Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    final cart = ref.watch(cartProvider);
                    return ListView.builder(
                      controller: controller,
                      padding: const EdgeInsets.all(20),
                      itemCount: cart.length,
                      itemBuilder: (context, index) {
                        final item = cart[index];
                        return _buildCartItem(item);
                      },
                    );
                  },
                ),
              ),
              _buildBillingSummaryPanel(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCartItem(SaleItem item) {
    final cartNotifier = ref.read(cartProvider.notifier);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.medicineName ?? 'Medicine',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyUtils.format(item.price),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _buildQtyBtn(Icons.remove, () => cartNotifier.updateQuantity(item.medicineId, item.quantity - 1)),
              SizedBox(
                width: 32,
                child: Text('${item.quantity}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              _buildQtyBtn(Icons.add, () => cartNotifier.updateQuantity(item.medicineId, item.quantity + 1)),
            ],
          ),
          const SizedBox(width: 16),
          Text(
            CurrencyUtils.format(item.lineTotal),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            onPressed: () => cartNotifier.removeItem(item.medicineId),
          ),
        ],
      ),
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildBillingSummaryPanel() {
    final cartNotifier = ref.read(cartProvider.notifier);
    final payment = ref.watch(selectedPaymentProvider);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPaymentMethodSelector(payment),
            const SizedBox(height: 20),
            _summaryLine('Subtotal', cartNotifier.subtotal),
            _summaryLine('GST Amount', cartNotifier.totalGst),
            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Grand Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(
                  CurrencyUtils.format(cartNotifier.grandTotal),
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.secondary),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref.read(cartProvider.notifier).clearCart();
                      context.pop();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Clear Cart', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _saving ? null : () {
                      context.pop();
                      _completeSale();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: _saving
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Generate Bill', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector(String selected) {
    return Row(
      children: [
        const Text('Payment:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        const SizedBox(width: 12),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AppConstants.paymentMethods.map((method) {
                final isSelected = selected == method;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(method),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) ref.read(selectedPaymentProvider.notifier).state = method;
                    },
                    selectedColor: AppColors.primarySurface,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                    ),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryLine(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(CurrencyUtils.format(amount), style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
