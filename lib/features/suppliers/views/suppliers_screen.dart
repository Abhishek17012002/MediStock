import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../controllers/suppliers_controller.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/people_models.dart';

class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});
  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
  void _showAddDialog() {
    final nameCtl = TextEditingController();
    final phoneCtl = TextEditingController();
    final addressCtl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('Add Supplier', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            AppTextField(controller: nameCtl, label: 'Name *', prefixIcon: Icons.business_outlined, validator: (v) => Validators.required(v, 'Name')),
            const SizedBox(height: 12),
            AppTextField(controller: phoneCtl, label: 'Phone', prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone, validator: Validators.phone),
            const SizedBox(height: 12),
            AppTextField(controller: addressCtl, label: 'Address', prefixIcon: Icons.location_on_outlined, maxLines: 2),
            const SizedBox(height: 20),
            AppButton(text: 'Add Supplier', icon: Icons.add, width: double.infinity, onPressed: () {
              if (!formKey.currentState!.validate()) return;
              ref.read(suppliersProvider.notifier).addSupplier(Supplier(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtl.text.trim(),
                contactPerson: null,
                phone: phoneCtl.text.trim().isNotEmpty ? phoneCtl.text.trim() : null,
                email: null,
                address: addressCtl.text.trim().isNotEmpty ? addressCtl.text.trim() : null,
                outstandingBalance: 0.0,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Supplier added!'), backgroundColor: Colors.green));
            }),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = ref.watch(suppliersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Suppliers'), leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop())),
      body: suppliers.isEmpty
          ? EmptyStateWidget(icon: Icons.local_shipping_outlined, title: 'No suppliers yet', actionText: 'Add Supplier', onAction: _showAddDialog)
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: suppliers.length,
              itemBuilder: (context, i) {
                final s = suppliers[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
                  child: Row(children: [
                    CircleAvatar(backgroundColor: AppColors.accentSurface, child: Text(s.name[0].toUpperCase(), style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (s.phone != null) Text(s.phone!, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      if (s.address != null) Text(s.address!, style: TextStyle(fontSize: 12, color: AppColors.textHint), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ])),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(onPressed: _showAddDialog, child: const Icon(Icons.add)),
    );
  }
}
