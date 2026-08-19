import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/mock/mock_data.dart';
import '../models/sale_model.dart';
import '../../customers/models/customer_model.dart';

final salesProvider = StateNotifierProvider<SalesNotifier, List<Sale>>((ref) {
  return SalesNotifier();
});

class SalesNotifier extends StateNotifier<List<Sale>> {
  SalesNotifier() : super(MockData.recentSales);

  void addSale(Sale sale) {
    state = [sale, ...state];
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<SaleItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<SaleItem>> {
  CartNotifier() : super([]);

  void addItem(SaleItem item) {
    final existingIndex = state.indexWhere((i) => i.medicineId == item.medicineId);
    if (existingIndex >= 0) {
      final existing = state[existingIndex];
      state = [...state]..[existingIndex] = existing.copyWith(quantity: existing.quantity + item.quantity);
    } else {
      state = [...state, item];
    }
  }

  void updateQuantity(String medicineId, int quantity) {
    if (quantity <= 0) {
      removeItem(medicineId);
      return;
    }
    state = state.map((i) => i.medicineId == medicineId ? i.copyWith(quantity: quantity) : i).toList();
  }

  void removeItem(String medicineId) {
    state = state.where((i) => i.medicineId != medicineId).toList();
  }

  void clearCart() { state = []; }

  double get subtotal => state.fold(0, (sum, i) => sum + i.lineTotal);
  double get totalGst => state.fold(0, (sum, i) => sum + i.lineGst);
  double get grandTotal => subtotal + totalGst;
}

final selectedPaymentProvider = StateProvider<String>((ref) => 'Cash');

final selectedCustomerProvider = StateProvider<Customer?>((ref) => null);
