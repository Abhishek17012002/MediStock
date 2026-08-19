import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/mock/mock_data.dart';
import '../models/supplier_model.dart';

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
