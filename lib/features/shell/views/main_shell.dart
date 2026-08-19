import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../../auth/controllers/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Main shell with bottom navigation bar
class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _currentIndex(BuildContext context, bool isStaff) {
    final location = GoRouterState.of(context).matchedLocation;
    if (isStaff) {
      if (location.startsWith('/dashboard')) return 0;
      if (location.startsWith('/medicines')) return 1;
      if (location.startsWith('/sales')) return 2;
      if (location.startsWith('/inventory')) return 3;
      return 0;
    }
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/medicines')) return 1;
    if (location.startsWith('/sales')) return 2;
    if (location.startsWith('/inventory')) return 3;
    if (location.startsWith('/more')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final isStaff = authState.user?.isStaff ?? false;
    final index = _currentIndex(context, isStaff);
    
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) {
            if (isStaff) {
              switch (i) {
                case 0: context.go('/dashboard');
                case 1: context.go('/medicines');
                case 2: context.go('/sales');
                case 3: context.go('/inventory');
              }
            } else {
              switch (i) {
                case 0: context.go('/dashboard');
                case 1: context.go('/medicines');
                case 2: context.go('/sales');
                case 3: context.go('/inventory');
                case 4: context.go('/more');
              }
            }
          },
          destinations: isStaff 
          ? [
              const NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primary),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.medication_outlined),
                selectedIcon: Icon(Icons.medication_rounded, color: AppColors.primary),
                label: 'Medicines',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded, color: AppColors.primary),
                label: 'Sales',
              ),
              const NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2_rounded, color: AppColors.primary),
                label: 'Inventory',
              ),
            ]
          : [
              const NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primary),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.medication_outlined),
                selectedIcon: Icon(Icons.medication_rounded, color: AppColors.primary),
                label: 'Medicines',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded, color: AppColors.primary),
                label: 'Sales',
              ),
              const NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2_rounded, color: AppColors.primary),
                label: 'Inventory',
              ),
              const NavigationDestination(
                icon: Icon(Icons.more_horiz_outlined),
                selectedIcon: Icon(Icons.more_horiz_rounded, color: AppColors.primary),
                label: 'More',
              ),
            ],
        ),
      ),
    );
  }
}
