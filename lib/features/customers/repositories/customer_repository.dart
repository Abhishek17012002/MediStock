import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/customer_model.dart';
import '../../../core/services/supabase_service.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(ref.watch(supabaseClientProvider));
});

final customersListProvider = FutureProvider<List<Customer>>((ref) async {
  return ref.watch(customerRepositoryProvider).getCustomers();
});

class CustomerRepository {
  final SupabaseClient _client;

  CustomerRepository(this._client);

  /// Get list of customers
  Future<List<Customer>> getCustomers() async {
    final response = await _client
        .from('customers')
        .select()
        .order('name', ascending: true);
    return (response as List).map((e) => Customer.fromJson(e)).toList();
  }

  /// Create new customer
  Future<Customer> createCustomer(Customer customer) async {
    final payload = customer.toJson()..remove('id');
    final response = await _client
        .from('customers')
        .insert(payload)
        .select()
        .single();
    return Customer.fromJson(response);
  }

  /// Update customer details
  Future<Customer> updateCustomer(Customer customer) async {
    final response = await _client
        .from('customers')
        .update(customer.toJson())
        .eq('id', customer.id)
        .select()
        .single();
    return Customer.fromJson(response);
  }

  /// Search customers by name or phone number
  Future<List<Customer>> searchCustomers(String query) async {
    final response = await _client
        .from('customers')
        .select()
        .or('name.ilike.%$query%,phone.ilike.%$query%')
        .limit(20);
    return (response as List).map((e) => Customer.fromJson(e)).toList();
  }
}
