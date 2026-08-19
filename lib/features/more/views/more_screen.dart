import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';

/// "More" tab with links to all secondary features
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('More', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),

            _sectionTitle('Management'),
            _menuTile(context, Icons.local_shipping_rounded, 'Purchases', 'Track supplier orders', AppColors.primary, () => context.push('/purchases')),
            _menuTile(context, Icons.people_rounded, 'Customers', 'Manage customer records', AppColors.secondary, () => context.push('/customers')),
            _menuTile(context, Icons.business_rounded, 'Suppliers', 'Manage supplier details', AppColors.accent, () => context.push('/suppliers')),
            _menuTile(context, Icons.badge_rounded, 'Staff', 'Manage staff members', AppColors.info, () => context.push('/staff')),

            const SizedBox(height: 16),
            _sectionTitle('Monitoring'),
            _menuTile(context, Icons.schedule_rounded, 'Expiry Tracking', 'Monitor expiring medicines', AppColors.warning, () => context.push('/expiry')),
            _menuTile(context, Icons.analytics_rounded, 'Reports', 'Sales & analytics reports', AppColors.primary, () => context.push('/reports')),
            _menuTile(context, Icons.notifications_rounded, 'Notifications', 'Alerts & reminders', AppColors.error, () => context.push('/notifications')),

            const SizedBox(height: 16),
            _sectionTitle('App'),
            _menuTile(context, Icons.settings_rounded, 'Settings', 'App preferences & account', AppColors.textSecondary, () => context.push('/settings')),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        tileColor: Theme.of(context).cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}
