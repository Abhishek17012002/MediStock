import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/color_constants.dart';
import '../controllers/sales_controller.dart';
import '../../customers/controllers/customers_controller.dart';
import '../../../../data/models/people_models.dart';

class CustomerSelectionCard extends ConsumerStatefulWidget {
  const CustomerSelectionCard({super.key});

  @override
  ConsumerState<CustomerSelectionCard> createState() => _CustomerSelectionCardState();
}

class _CustomerSelectionCardState extends ConsumerState<CustomerSelectionCard> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _isExpanded = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _onCustomerSelected(Customer customer) {
    ref.read(selectedCustomerProvider.notifier).state = customer;
    _phoneController.text = customer.phone ?? '';
    _nameController.text = customer.name;
    setState(() => _isExpanded = false);
  }

  void _clearSelection() {
    ref.read(selectedCustomerProvider.notifier).state = null;
    _phoneController.clear();
    _nameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCustomer = ref.watch(selectedCustomerProvider);
    final allCustomers = ref.watch(customersProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: selectedCustomer == null,
          maintainState: true,
          onExpansionChanged: (val) => setState(() => _isExpanded = val),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              selectedCustomer != null ? Icons.person_rounded : Icons.person_add_rounded,
              color: AppColors.secondary,
            ),
          ),
          title: Text(
            selectedCustomer?.name ?? 'Walk-in Customer',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Text(
            selectedCustomer?.phone ?? 'Tap to add customer details',
            style: TextStyle(
              fontSize: 13,
              color: selectedCustomer != null ? AppColors.textSecondary : AppColors.textHint,
            ),
          ),
          trailing: selectedCustomer != null
              ? IconButton(
                  icon: const Icon(Icons.close, size: 20, color: AppColors.error),
                  onPressed: _clearSelection,
                )
              : Icon(
                  _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textHint,
                ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          icon: Icons.phone_android_rounded,
                          keyboardType: TextInputType.phone,
                          onChanged: (val) {
                            if (val.length >= 3) {
                              final match = allCustomers.where((c) => c.phone?.contains(val) ?? false).toList();
                              if (match.isNotEmpty && selectedCustomer == null) {
                                // Simple suggestion logic could be added here
                              }
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _nameController,
                          label: 'Customer Name',
                          icon: Icons.person_outline_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          if (_nameController.text.isNotEmpty) {
                            final newCustomer = Customer(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              name: _nameController.text,
                              phone: _phoneController.text,
                              email: null,
                              address: null,
                              outstandingBalance: 0.0,
                              createdAt: DateTime.now(),
                              updatedAt: DateTime.now(),
                            );
                            ref.read(customersProvider.notifier).addCustomer(newCustomer);
                            _onCustomerSelected(newCustomer);
                          }
                        },
                        icon: const Icon(Icons.save_rounded, size: 18),
                        label: const Text('Save Customer'),
                        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          // Search logic
                          if (_phoneController.text.isNotEmpty) {
                            final match = allCustomers.where((c) => c.phone == _phoneController.text).firstOrNull;
                            if (match != null) {
                              _onCustomerSelected(match);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('No customer found with this number')),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Lookup'),
                      ),
                    ],
                  ),
                  if (allCustomers.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Recent Customers',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: allCustomers.length.clamp(0, 5),
                        itemBuilder: (context, index) {
                          final customer = allCustomers[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ActionChip(
                              label: Text(customer.name),
                              avatar: const Icon(Icons.history_rounded, size: 14),
                              onPressed: () => _onCustomerSelected(customer),
                              backgroundColor: AppColors.surfaceVariant,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              side: BorderSide.none,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: AppColors.textHint),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}
