import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/auth/views/owner_registration_screen.dart';
import '../../features/auth/views/staff_registration_screen.dart';
import '../../features/shell/views/main_shell.dart';
import '../../features/dashboard/views/dashboard_screen.dart';
import '../../features/medicines/views/medicines_list_screen.dart';
import '../../features/medicines/views/add_edit_medicine_screen.dart';
import '../../features/sales/views/sales_list_screen.dart';
import '../../features/sales/views/new_sale_screen.dart';
import '../../features/purchases/views/purchases_list_screen.dart';
import '../../features/purchases/views/new_purchase_screen.dart';
import '../../features/inventory/views/inventory_screen.dart';
import '../../features/customers/views/customers_screen.dart';
import '../../features/suppliers/views/suppliers_screen.dart';
import '../../features/staff/views/staff_screen.dart';
import '../../features/expiry/views/expiry_screen.dart';
import '../../features/reports/views/reports_screen.dart';
import '../../features/notifications/views/notifications_screen.dart';
import '../../features/settings/views/settings_screen.dart';
import '../../features/more/views/more_screen.dart';
import '../../core/widgets/access_denied_screen.dart';

/// GoRouter configuration with role-based guards
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: authState.isAuthenticated ? '/dashboard' : '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == '/login' || 
                         state.matchedLocation == '/register' ||
                         state.matchedLocation == '/register-staff';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/dashboard';

      // 🔐 RBAC Guards for Staff
      if (isLoggedIn && authState.user?.isStaff == true) {
        final restrictedRoutes = [
          '/purchases',
          '/customers',
          '/suppliers',
          '/staff',
          '/reports',
          '/settings',
          '/more',
        ];

        final location = state.matchedLocation;
        if (restrictedRoutes.any((route) => location.startsWith(route))) {
          return '/access-denied';
        }
      }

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
      GoRoute(
        path: '/register-staff',
        builder: (context, state) => const StaffRegistrationScreen(),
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
      GoRoute(
        path: '/access-denied',
        builder: (context, state) => const AccessDeniedScreen(),
      ),
    ],
  );
});
