import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/owner_registration_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/medicines/medicines_list_screen.dart';
import '../../features/medicines/add_edit_medicine_screen.dart';
import '../../features/sales/sales_list_screen.dart';
import '../../features/sales/new_sale_screen.dart';
import '../../features/purchases/purchases_list_screen.dart';
import '../../features/purchases/new_purchase_screen.dart';
import '../../features/inventory/inventory_screen.dart';
import '../../features/customers/customers_screen.dart';
import '../../features/suppliers/suppliers_screen.dart';
import '../../features/staff/staff_screen.dart';
import '../../features/expiry/expiry_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/more/more_screen.dart';

/// GoRouter configuration with role-based guards
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: authState.isAuthenticated ? '/dashboard' : '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const OwnerRegistrationScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const DashboardScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: '/medicines',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const MedicinesListScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: '/sales',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const SalesListScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: '/inventory',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const InventoryScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: '/more',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const MoreScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
        ],
      ),
      // Full-screen routes (no bottom nav)
      GoRoute(
        path: '/medicines/add',
        builder: (context, state) => const AddEditMedicineScreen(),
      ),
      GoRoute(
        path: '/medicines/edit',
        builder: (context, state) {
          final medicineId = state.extra as int?;
          return AddEditMedicineScreen(medicineId: medicineId);
        },
      ),
      GoRoute(
        path: '/sales/new',
        builder: (context, state) => const NewSaleScreen(),
      ),
      GoRoute(
        path: '/purchases',
        builder: (context, state) => const PurchasesListScreen(),
      ),
      GoRoute(
        path: '/purchases/new',
        builder: (context, state) => const NewPurchaseScreen(),
      ),
      GoRoute(
        path: '/customers',
        builder: (context, state) => const CustomersScreen(),
      ),
      GoRoute(
        path: '/suppliers',
        builder: (context, state) => const SuppliersScreen(),
      ),
      GoRoute(
        path: '/staff',
        builder: (context, state) => const StaffScreen(),
      ),
      GoRoute(
        path: '/expiry',
        builder: (context, state) => const ExpiryScreen(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
