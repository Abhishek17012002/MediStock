import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/medicine_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/sale_model.dart';
import '../../data/models/purchase_model.dart';
import '../../data/models/people_models.dart';
import '../../data/models/inventory_model.dart';
import '../../data/models/expiry_model.dart';
import '../../data/models/staff_model.dart';

// ─── Dashboard Provider ───
final dashboardProvider = FutureProvider<DashboardSummary>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  return MockData.dashboardSummary;
});

// ─── Categories Provider ───
final categoriesProvider = StateProvider<List<Category>>((ref) => MockData.categories);

// ─── Medicine Providers ───
final medicinesProvider = StateNotifierProvider<MedicinesNotifier, List<Medicine>>((ref) {
  return MedicinesNotifier();
});

final medicineSearchProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<int?>((ref) => null);

final filteredMedicinesProvider = Provider<List<Medicine>>((ref) {
  final medicines = ref.watch(medicinesProvider);
  final search = ref.watch(medicineSearchProvider).toLowerCase();
  final categoryId = ref.watch(selectedCategoryProvider);

  var filtered = medicines;
  if (search.isNotEmpty) {
    filtered = filtered.where((m) =>
      m.name.toLowerCase().contains(search) ||
      (m.brand?.toLowerCase().contains(search) ?? false) ||
      (m.composition?.toLowerCase().contains(search) ?? false)
    ).toList();
  }
  if (categoryId != null) {
    filtered = filtered.where((m) => m.categoryId == categoryId).toList();
  }
  return filtered;
});

class MedicinesNotifier extends StateNotifier<List<Medicine>> {
  MedicinesNotifier() : super(MockData.medicines);

  void addMedicine(Medicine medicine) {
    state = [...state, medicine];
  }

  void updateMedicine(Medicine medicine) {
    state = state.map((m) => m.medicineId == medicine.medicineId ? medicine : m).toList();
  }

  void deleteMedicine(int id) {
    state = state.where((m) => m.medicineId != id).toList();
  }

  void updateStock(int medicineId, int newStock) {
    state = state.map((m) => m.medicineId == medicineId ? m.copyWith(stock: newStock) : m).toList();
  }
}

// ─── Sales Providers ───
final salesProvider = StateNotifierProvider<SalesNotifier, List<Sale>>((ref) {
  return SalesNotifier();
});

class SalesNotifier extends StateNotifier<List<Sale>> {
  SalesNotifier() : super(MockData.recentSales);

  void addSale(Sale sale) {
    state = [sale, ...state];
  }
}

// ─── Cart Provider (for new sale) ───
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

  void updateQuantity(int medicineId, int quantity) {
    if (quantity <= 0) {
      removeItem(medicineId);
      return;
    }
    state = state.map((i) => i.medicineId == medicineId ? i.copyWith(quantity: quantity) : i).toList();
  }

  void removeItem(int medicineId) {
    state = state.where((i) => i.medicineId != medicineId).toList();
  }

  void clearCart() { state = []; }

  double get subtotal => state.fold(0, (sum, i) => sum + i.lineTotal);
  double get totalGst => state.fold(0, (sum, i) => sum + i.lineGst);
  double get grandTotal => subtotal + totalGst;
}

// ─── Purchase Providers ───
final purchasesProvider = StateNotifierProvider<PurchasesNotifier, List<Purchase>>((ref) {
  return PurchasesNotifier();
});

class PurchasesNotifier extends StateNotifier<List<Purchase>> {
  PurchasesNotifier() : super(MockData.recentPurchases);

  void addPurchase(Purchase purchase) {
    state = [purchase, ...state];
  }
}

// ─── Customer Providers ───
final customersProvider = StateNotifierProvider<CustomersNotifier, List<Customer>>((ref) {
  return CustomersNotifier();
});

class CustomersNotifier extends StateNotifier<List<Customer>> {
  CustomersNotifier() : super(MockData.customers);

  void addCustomer(Customer customer) { state = [...state, customer]; }
  void updateCustomer(Customer customer) {
    state = state.map((c) => c.customerId == customer.customerId ? customer : c).toList();
  }
}

// ─── Supplier Providers ───
final suppliersProvider = StateNotifierProvider<SuppliersNotifier, List<Supplier>>((ref) {
  return SuppliersNotifier();
});

class SuppliersNotifier extends StateNotifier<List<Supplier>> {
  SuppliersNotifier() : super(MockData.suppliers);

  void addSupplier(Supplier supplier) { state = [...state, supplier]; }
  void updateSupplier(Supplier supplier) {
    state = state.map((s) => s.supplierId == supplier.supplierId ? supplier : s).toList();
  }
}

// ─── Staff Providers ───
final staffProvider = StateNotifierProvider<StaffNotifier, List<Staff>>((ref) {
  return StaffNotifier();
});

class StaffNotifier extends StateNotifier<List<Staff>> {
  StaffNotifier() : super(MockData.staffMembers);

  void addStaff(Staff staff) { state = [...state, staff]; }
  void updateStaff(Staff staff) {
    state = state.map((s) => s.staffId == staff.staffId ? staff : s).toList();
  }
  void deleteStaff(int id) { state = state.where((s) => s.staffId != id).toList(); }
}

// ─── Inventory Provider ───
final inventoryProvider = Provider<List<Inventory>>((ref) {
  final medicines = ref.watch(medicinesProvider);
  return medicines.map((m) => Inventory(
    medicineId: m.medicineId,
    medicineName: m.name,
    brand: m.brand,
    categoryName: m.categoryName,
    totalStock: m.stock ?? 0,
    mrp: m.mrp,
    sellingPrice: m.sellingPrice,
  )).toList();
});

// ─── Expiry Provider ───
final expiryProvider = StateProvider<List<ExpiryTracking>>((ref) => MockData.expiryAlerts);

// ─── Selected payment method ───
final selectedPaymentProvider = StateProvider<String>((ref) => 'Cash');

// ─── Selected customer for sale ───
final selectedCustomerProvider = StateProvider<Customer?>((ref) => null);
