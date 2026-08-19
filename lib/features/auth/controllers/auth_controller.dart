import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../models/user_model.dart';

/// Authentication state
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final AppUser? user;
  final String? error;

  const AuthState({
    this.isAuthenticated = false, this.isLoading = false,
    this.user, this.error,
  });

  AuthState copyWith({bool? isAuthenticated, bool? isLoading, AppUser? user, String? error}) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error,
    );
  }
}

/// Auth notifier using Riverpod
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(AppConstants.prefKeyIsLoggedIn) ?? false;
    if (isLoggedIn) {
      final name = prefs.getString(AppConstants.prefKeyUserName) ?? 'User';
      final role = prefs.getString(AppConstants.prefKeyUserRole) ?? 'OWNER';
      final userId = prefs.getInt(AppConstants.prefKeyUserId) ?? 1;
      state = AuthState(
        isAuthenticated: true,
        user: AppUser(userId: userId, name: name, role: role, createdAt: DateTime.now()),
      );
    }
  }

  Future<bool> login(String email, String password, String role) async {
    state = state.copyWith(isLoading: true, error: null);

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock login - accept any credentials for demo
    if (email.isNotEmpty && password.length >= 4) {
      final prefs = await SharedPreferences.getInstance();
      final user = AppUser(
        userId: 1,
        name: role == 'OWNER' ? 'Dr. Ramesh Patel' : 'Vikram Singh',
        email: email,
        role: role,
        createdAt: DateTime.now(),
      );
      await prefs.setBool(AppConstants.prefKeyIsLoggedIn, true);
      await prefs.setString(AppConstants.prefKeyUserName, user.name);
      await prefs.setString(AppConstants.prefKeyUserRole, user.role);
      await prefs.setInt(AppConstants.prefKeyUserId, user.userId);
      await prefs.setString(AppConstants.prefKeyShopName, 'MediCare Pharmacy');

      state = AuthState(isAuthenticated: true, user: user);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Invalid email or password');
      return false;
    }
  }

  Future<bool> registerOwner({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? shopName,
    String? shopAddress,
    String? licenseNumber,
    String? gstNumber,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock registration - accept any valid input for demo
    if (email.isNotEmpty && password.length >= 4 && name.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final user = AppUser(
        userId: 1,
        name: name,
        email: email,
        role: AppConstants.roleOwner,
        createdAt: DateTime.now(),
      );
      await prefs.setBool(AppConstants.prefKeyIsLoggedIn, true);
      await prefs.setString(AppConstants.prefKeyUserName, user.name);
      await prefs.setString(AppConstants.prefKeyUserRole, user.role);
      await prefs.setInt(AppConstants.prefKeyUserId, user.userId);
      await prefs.setString(AppConstants.prefKeyShopName, shopName ?? 'MediCare Pharmacy');

      state = AuthState(isAuthenticated: true, user: user);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Registration failed. Check inputs.');
      return false;
    }
  }

  Future<bool> registerStaff({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
    String? shopCode,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock registration
    if (email.isNotEmpty && password.length >= 4 && name.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final user = AppUser(
        userId: 2,
        name: name,
        email: email,
        role: role,
        createdAt: DateTime.now(),
      );
      await prefs.setBool(AppConstants.prefKeyIsLoggedIn, true);
      await prefs.setString(AppConstants.prefKeyUserName, user.name);
      await prefs.setString(AppConstants.prefKeyUserRole, user.role);
      await prefs.setInt(AppConstants.prefKeyUserId, user.userId);
      await prefs.setString(AppConstants.prefKeyShopName, 'MediCare Pharmacy (Staff)');

      state = AuthState(isAuthenticated: true, user: user);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Registration failed. Check inputs.');
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    state = const AuthState();
  }
}

/// Providers
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

/// Theme mode provider
final darkModeProvider = StateProvider<bool>((ref) => false);

/// Shop name provider
final shopNameProvider = FutureProvider<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(AppConstants.prefKeyShopName) ?? 'MediStock';
});
