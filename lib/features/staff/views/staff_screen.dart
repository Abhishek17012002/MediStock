import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../controllers/staff_controller.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/utils/validators.dart';
import '../models/staff_model.dart';

class StaffScreen extends ConsumerStatefulWidget {
  const StaffScreen({super.key});
  @override
  ConsumerState<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends ConsumerState<StaffScreen> {
  void _showAddDialog() {
    final nameCtl = TextEditingController();
    final phoneCtl = TextEditingController();
    String role = 'Cashier';
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheetState) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('Add Staff', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            AppTextField(controller: nameCtl, label: 'Name *', prefixIcon: Icons.person_outlined, validator: (v) => Validators.required(v, 'Name')),
            const SizedBox(height: 12),
            AppTextField(controller: phoneCtl, label: 'Phone', prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: role,
              decoration: const InputDecoration(labelText: 'Role', prefixIcon: Icon(Icons.badge_outlined, size: 20)),
              items: AppConstants.staffRoles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
              onChanged: (v) => setSheetState(() => role = v ?? 'Cashier'),
            ),
            const SizedBox(height: 20),
            AppButton(text: 'Add Staff', icon: Icons.add, width: double.infinity, onPressed: () {
              if (!formKey.currentState!.validate()) return;
              ref.read(staffProvider.notifier).addStaff(Staff(
                staffId: DateTime.now().millisecondsSinceEpoch,
                ownerId: 1,
                name: nameCtl.text.trim(),
                role: role,
                phone: phoneCtl.text.trim().isNotEmpty ? phoneCtl.text.trim() : null,
              ));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Staff added!'), backgroundColor: Colors.green));
            }),
          ]),
        ),
      )),
    );
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'Admin': return AppColors.error;
      case 'Manager': return AppColors.primary;
      case 'Cashier': return AppColors.secondary;
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final staff = ref.watch(staffProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Staff'), leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop())),
      body: staff.isEmpty
          ? EmptyStateWidget(icon: Icons.people_alt_outlined, title: 'No staff members', actionText: 'Add Staff', onAction: _showAddDialog)
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: staff.length,
              itemBuilder: (context, i) {
                final s = staff[i];
                return Dismissible(
                  key: Key('staff_${s.staffId}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => ref.read(staffProvider.notifier).deleteStaff(s.staffId),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
                    child: Row(children: [
                      CircleAvatar(backgroundColor: _roleColor(s.role).withValues(alpha: 0.12), child: Text(s.name[0], style: TextStyle(color: _roleColor(s.role), fontWeight: FontWeight.w600))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        if (s.phone != null) Text(s.phone!, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ])),
                      StatusChip(label: s.role, color: _roleColor(s.role)),
                    ]),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(onPressed: _showAddDialog, child: const Icon(Icons.add)),
    );
  }
}
