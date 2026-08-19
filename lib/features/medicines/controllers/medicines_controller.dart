import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/mock/mock_data.dart';
import '../models/medicine_model.dart';
import '../models/category_model.dart';

final categoriesProvider = StateProvider<List<Category>>((ref) => MockData.categories);

final medicinesProvider = StateNotifierProvider<MedicinesNotifier, List<Medicine>>((ref) {
  return MedicinesNotifier();
});

final medicineSearchProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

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

  void updateStock(String medicineId, int newStock) {
    state = state.map((m) => m.medicineId == medicineId ? m.copyWith(totalStock: newStock) : m).toList();
  }
}
