import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/mock/mock_data.dart';
import '../models/purchase_model.dart';

final purchasesProvider = StateNotifierProvider<PurchasesNotifier, List<Purchase>>((ref) {
  return PurchasesNotifier();
});

class PurchasesNotifier extends StateNotifier<List<Purchase>> {
  PurchasesNotifier() : super(MockData.recentPurchases);

  void addPurchase(Purchase purchase) {
    state = [purchase, ...state];
  }
}
