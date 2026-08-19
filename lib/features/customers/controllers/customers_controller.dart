import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/mock/mock_data.dart';
import '../models/customer_model.dart';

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
