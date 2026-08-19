import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../medicines/controllers/medicines_controller.dart';
import '../../expiry/views/expiry_screen.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicines = ref.watch(medicinesProvider);
    final expiry = ref.watch(expiryProvider);
    final lowStock = medicines.where((m) => (m.stock ?? 0) <= 20 && (m.stock ?? 0) > 0).toList();
    final outOfStock = medicines.where((m) => (m.stock ?? 0) <= 0).toList();

    final notifications = <_NotifItem>[
      ...outOfStock.map((m) => _NotifItem('Out of Stock', '${m.name} is out of stock. Reorder now!', Icons.error_rounded, AppColors.error, DateTime.now())),
      ...expiry.where((e) => e.isExpired).map((e) => _NotifItem('Expired', '${e.medicineName} (Batch: ${e.batchNo}) has expired', Icons.dangerous_rounded, AppColors.error, e.expiryDate)),
      ...lowStock.map((m) => _NotifItem('Low Stock', '${m.name} has only ${m.stock} units left', Icons.warning_rounded, AppColors.warning, DateTime.now())),
      ...expiry.where((e) => !e.isExpired && e.isCritical).map((e) => _NotifItem('Expiring Soon', '${e.medicineName} expires in ${e.daysUntilExpiry} days', Icons.schedule_rounded, AppColors.warning, e.expiryDate)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
      ),
      body: notifications.isEmpty
          ? const EmptyStateWidget(icon: Icons.notifications_off_outlined, title: 'No notifications', message: 'Everything looks good!')
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: notifications.length,
              itemBuilder: (context, i) {
                final n = notifications[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: n.color.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: n.color.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: n.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                        child: Icon(n.icon, color: n.color, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(n.title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: n.color)),
                        const SizedBox(height: 2),
                        Text(n.message, style: const TextStyle(fontSize: 13)),
                      ])),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _NotifItem {
  final String title, message;
  final IconData icon;
  final Color color;
  final DateTime time;
  _NotifItem(this.title, this.message, this.icon, this.color, this.time);
}
