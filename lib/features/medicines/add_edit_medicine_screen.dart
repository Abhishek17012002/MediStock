import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/utils/validators.dart';
import '../../data/models/medicine_model.dart';

class AddEditMedicineScreen extends ConsumerStatefulWidget {
  final int? medicineId;
  const AddEditMedicineScreen({super.key, this.medicineId});

  @override
  ConsumerState<AddEditMedicineScreen> createState() => _AddEditMedicineScreenState();
}

class _AddEditMedicineScreenState extends ConsumerState<AddEditMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtl, _brandCtl, _compositionCtl, _mrpCtl, _sellingPriceCtl;
  int? _selectedCategoryId;
  double _gstPercentage = AppConstants.defaultGstRate;
  bool _isEdit = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtl = TextEditingController();
    _brandCtl = TextEditingController();
    _compositionCtl = TextEditingController();
    _mrpCtl = TextEditingController();
    _sellingPriceCtl = TextEditingController();

    if (widget.medicineId != null) {
      _isEdit = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadMedicine());
    }
  }

  void _loadMedicine() {
    final medicines = ref.read(medicinesProvider);
    final med = medicines.where((m) => m.medicineId == widget.medicineId).firstOrNull;
    if (med != null) {
      _nameCtl.text = med.name;
      _brandCtl.text = med.brand ?? '';
      _compositionCtl.text = med.composition ?? '';
      _mrpCtl.text = med.mrp.toStringAsFixed(2);
      _sellingPriceCtl.text = med.sellingPrice.toStringAsFixed(2);
      _selectedCategoryId = med.categoryId;
      _gstPercentage = med.gstPercentage;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameCtl.dispose(); _brandCtl.dispose(); _compositionCtl.dispose();
    _mrpCtl.dispose(); _sellingPriceCtl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 500));

    final categories = ref.read(categoriesProvider);
    final catName = categories.where((c) => c.categoryId == _selectedCategoryId).firstOrNull?.categoryName;

    final medicine = Medicine(
      medicineId: widget.medicineId ?? DateTime.now().millisecondsSinceEpoch,
      name: _nameCtl.text.trim(),
      categoryId: _selectedCategoryId,
      categoryName: catName,
      brand: _brandCtl.text.trim().isNotEmpty ? _brandCtl.text.trim() : null,
      composition: _compositionCtl.text.trim().isNotEmpty ? _compositionCtl.text.trim() : null,
      mrp: double.parse(_mrpCtl.text.trim()),
      sellingPrice: double.parse(_sellingPriceCtl.text.trim()),
      gstPercentage: _gstPercentage,
      stock: _isEdit ? ref.read(medicinesProvider).where((m) => m.medicineId == widget.medicineId).firstOrNull?.stock : 0,
    );

    if (_isEdit) {
      ref.read(medicinesProvider.notifier).updateMedicine(medicine);
    } else {
      ref.read(medicinesProvider.notifier).addMedicine(medicine);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Medicine ${_isEdit ? 'updated' : 'added'} successfully!'), backgroundColor: Colors.green),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Medicine' : 'Add Medicine'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(controller: _nameCtl, label: 'Medicine Name *', hint: 'e.g. Paracetamol 500mg', prefixIcon: Icons.medication_rounded, validator: (v) => Validators.required(v, 'Medicine name')),
              const SizedBox(height: 16),
              AppTextField(controller: _brandCtl, label: 'Brand', hint: 'e.g. Crocin', prefixIcon: Icons.business_rounded),
              const SizedBox(height: 16),
              AppTextField(controller: _compositionCtl, label: 'Composition', hint: 'e.g. Paracetamol', prefixIcon: Icons.science_rounded),
              const SizedBox(height: 16),

              // Category Dropdown
              DropdownButtonFormField<int>(
                initialValue: _selectedCategoryId,
                decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category_rounded, size: 20)),
                items: categories.map((c) => DropdownMenuItem(value: c.categoryId, child: Text(c.categoryName))).toList(),
                onChanged: (v) => setState(() => _selectedCategoryId = v),
              ),
              const SizedBox(height: 16),

              // MRP & Selling Price
              Row(
                children: [
                  Expanded(child: AppTextField(controller: _mrpCtl, label: 'MRP (₹) *', hint: '0.00', prefixIcon: Icons.currency_rupee_rounded, keyboardType: TextInputType.number, validator: (v) => Validators.positiveNumber(v, 'MRP'))),
                  const SizedBox(width: 12),
                  Expanded(child: AppTextField(controller: _sellingPriceCtl, label: 'Selling Price (₹) *', hint: '0.00', prefixIcon: Icons.sell_rounded, keyboardType: TextInputType.number, validator: (v) => Validators.positiveNumber(v, 'Selling Price'))),
                ],
              ),
              const SizedBox(height: 16),

              // GST Rate
              DropdownButtonFormField<double>(
                initialValue: _gstPercentage,
                decoration: const InputDecoration(labelText: 'GST Rate', prefixIcon: Icon(Icons.percent_rounded, size: 20)),
                items: AppConstants.gstRates.map((r) => DropdownMenuItem(value: r, child: Text('${r.toStringAsFixed(0)}%'))).toList(),
                onChanged: (v) => setState(() => _gstPercentage = v ?? 12),
              ),

              const SizedBox(height: 32),
              AppButton(text: _isEdit ? 'Update Medicine' : 'Add Medicine', onPressed: _save, isLoading: _saving, width: double.infinity, icon: _isEdit ? Icons.save_rounded : Icons.add_rounded),

              if (_isEdit) ...[
                const SizedBox(height: 12),
                AppButton(
                  text: 'Delete Medicine',
                  isOutlined: true,
                  color: Colors.red,
                  width: double.infinity,
                  icon: Icons.delete_rounded,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Medicine?'),
                        content: const Text('This action cannot be undone.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () {
                              ref.read(medicinesProvider.notifier).deleteMedicine(widget.medicineId!);
                              Navigator.pop(ctx);
                              context.pop();
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Medicine deleted'), backgroundColor: Colors.red));
                            },
                            child: const Text('Delete', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
