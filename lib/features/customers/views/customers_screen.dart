import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../controllers/customers_controller.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/utils/validators.dart';
import '../../../../data/models/people_models.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});
  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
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
            const Text('Add Customer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            AppTextField(controller: nameCtl, label: 'Name *', prefixIcon: Icons.person_outlined, validator: (v) => Validators.required(v, 'Name')),
            const SizedBox(height: 12),
            AppTextField(controller: phoneCtl, label: 'Phone', prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone, validator: Validators.phone),
            const SizedBox(height: 12),
            AppTextField(controller: addressCtl, label: 'Address', prefixIcon: Icons.location_on_outlined, maxLines: 2),
            const SizedBox(height: 20),
            AppButton(text: 'Add Customer', icon: Icons.add, width: double.infinity, onPressed: () {
              if (!formKey.currentState!.validate()) return;
              ref.read(customersProvider.notifier).addCustomer(Customer(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtl.text.trim(),
                phone: phoneCtl.text.trim().isNotEmpty ? phoneCtl.text.trim() : null,
                email: null,
                address: addressCtl.text.trim().isNotEmpty ? addressCtl.text.trim() : null,
                outstandingBalance: 0.0,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Customer added!'), backgroundColor: Colors.green));
            }),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Customers'), leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop())),
      body: customers.isEmpty
          ? EmptyStateWidget(icon: Icons.people_outlined, title: 'No customers yet', actionText: 'Add Customer', onAction: _showAddDialog)
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: customers.length,
              itemBuilder: (context, i) {
                final c = customers[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
                  child: Row(children: [
                    CircleAvatar(backgroundColor: AppColors.primarySurface, child: Text(c.name[0].toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (c.phone != null) Text(c.phone!, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ])),
                    if (c.address != null) Icon(Icons.location_on_outlined, size: 16, color: AppColors.textHint),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(onPressed: _showAddDialog, child: const Icon(Icons.add)),
    );
  }
}
