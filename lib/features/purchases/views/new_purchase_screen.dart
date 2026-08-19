import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../controllers/purchases_controller.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/purchase_model.dart';
import '../../medicines/controllers/medicines_controller.dart';
import '../../suppliers/controllers/suppliers_controller.dart';

class NewPurchaseScreen extends ConsumerStatefulWidget {
  const NewPurchaseScreen({super.key});
  @override
  ConsumerState<NewPurchaseScreen> createState() => _NewPurchaseScreenState();
}

class _NewPurchaseScreenState extends ConsumerState<NewPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedSupplierId;
  final List<PurchaseItem> _items = [];
  bool _saving = false;

  // Temp fields for adding item
  String? _selectedMedicineId;
  final _batchCtl = TextEditingController();
  final _qtyCtl = TextEditingController();
  final _costCtl = TextEditingController();
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 365));

  @override
  void dispose() { _batchCtl.dispose(); _qtyCtl.dispose(); _costCtl.dispose(); super.dispose(); }

  void _addItem() {
    if (_selectedMedicineId == null || _batchCtl.text.isEmpty || _qtyCtl.text.isEmpty || _costCtl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill all item fields')));
      return;
    }
    final medicines = ref.read(medicinesProvider);
    final med = medicines.where((m) => m.medicineId == _selectedMedicineId).firstOrNull;
    setState(() {
      _items.add(PurchaseItem(medicineId: _selectedMedicineId!, medicineName: med?.name, batchNo: _batchCtl.text, expiryDate: _expiryDate, quantity: int.parse(_qtyCtl.text), costPrice: double.parse(_costCtl.text)));
      _batchCtl.clear(); _qtyCtl.clear(); _costCtl.clear(); _selectedMedicineId = null;
    });
  }

  void _savePurchase() async {
    if (_selectedSupplierId == null || _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select supplier and add items')));
      return;
    }
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 500));

    final suppliers = ref.read(suppliersProvider);
    final supplier = suppliers.where((s) => s.supplierId == _selectedSupplierId).firstOrNull;
    final total = _items.fold(0.0, (sum, item) => sum + item.lineTotal);

    ref.read(purchasesProvider.notifier).addPurchase(Purchase(
      purchaseId: DateTime.now().millisecondsSinceEpoch,
      supplierId: _selectedSupplierId,
      supplierName: supplier?.name,
      purchaseDate: DateTime.now(),
      totalAmount: total,
      items: _items,
    ));

    // Update stock
    for (final item in _items) {
      final meds = ref.read(medicinesProvider);
      final med = meds.where((m) => m.medicineId == item.medicineId).firstOrNull;
      if (med != null) ref.read(medicinesProvider.notifier).updateStock(item.medicineId, (med.stock ?? 0) + item.quantity);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Purchase saved! Stock updated.'), backgroundColor: Colors.green));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = ref.watch(suppliersProvider);
    final medicines = ref.watch(medicinesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('New Purchase'), leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String?>(
                value: _selectedSupplierId,
                decoration: const InputDecoration(labelText: 'Supplier *', prefixIcon: Icon(Icons.business_rounded, size: 20)),
                items: suppliers.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                onChanged: (v) => setState(() => _selectedSupplierId = v),
              ),
              const SizedBox(height: 24),
              const Text('Add Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                value: _selectedMedicineId,
                decoration: const InputDecoration(labelText: 'Medicine', prefixIcon: Icon(Icons.medication_rounded, size: 20)),
                items: medicines.map((m) => DropdownMenuItem(value: m.id, child: Text(m.name))).toList(),
                onChanged: (v) => setState(() => _selectedMedicineId = v),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: AppTextField(controller: _batchCtl, label: 'Batch No', hint: 'B2024XX')),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Expiry Date',
                    hint: '${_expiryDate.day}/${_expiryDate.month}/${_expiryDate.year}',
                    prefixIcon: Icons.calendar_month_rounded,
                    readOnly: true,
                    onTap: () async {
                      final picked = await showDatePicker(context: context, initialDate: _expiryDate, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 3650)));
                      if (picked != null) setState(() => _expiryDate = picked);
                    },
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: AppTextField(controller: _qtyCtl, label: 'Quantity', keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: AppTextField(controller: _costCtl, label: 'Cost Price (₹)', keyboardType: TextInputType.number)),
              ]),
              const SizedBox(height: 12),
              AppButton(text: 'Add to List', onPressed: _addItem, isOutlined: true, icon: Icons.add_rounded, width: double.infinity),
              const SizedBox(height: 20),

              if (_items.isNotEmpty) ...[
                const Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ..._items.asMap().entries.map((entry) {
                  final item = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item.medicineName ?? 'Medicine', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text('Batch: ${item.batchNo} • Qty: ${item.quantity}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ])),
                      Text(CurrencyUtils.format(item.lineTotal), style: const TextStyle(fontWeight: FontWeight.w600)),
                      IconButton(icon: const Icon(Icons.close, size: 16, color: AppColors.error), onPressed: () => setState(() => _items.removeAt(entry.key))),
                    ]),
                  );
                }),
                const SizedBox(height: 8),
                Row(children: [
                  const Text('Total:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text(CurrencyUtils.format(_items.fold(0.0, (s, i) => s + i.lineTotal)), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ]),
                const SizedBox(height: 24),
                AppButton(text: 'Save Purchase', onPressed: _savePurchase, isLoading: _saving, width: double.infinity, icon: Icons.save_rounded),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
