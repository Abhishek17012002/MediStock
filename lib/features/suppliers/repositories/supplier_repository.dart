import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/supplier_model.dart';
import '../../../core/services/supabase_service.dart';

final supplierRepositoryProvider = Provider<SupplierRepository>((ref) {
  return SupplierRepository(ref.watch(supabaseClientProvider));
});

final suppliersListProvider = FutureProvider<List<Supplier>>((ref) async {
  return ref.watch(supplierRepositoryProvider).getSuppliers();
});

class SupplierRepository {
  final SupabaseClient _client;

  SupplierRepository(this._client);

  /// Get list of suppliers
  Future<List<Supplier>> getSuppliers() async {
    final response = await _client
        .from('suppliers')
        .select()
        .order('name', ascending: true);
    return (response as List).map((e) => Supplier.fromJson(e)).toList();
  }

  /// Create new supplier
  Future<Supplier> createSupplier(Supplier supplier) async {
    final payload = supplier.toJson()..remove('id');
    final response = await _client
        .from('suppliers')
        .insert(payload)
        .select()
        .single();
    return Supplier.fromJson(response);
  }

  /// Update supplier
  Future<Supplier> updateSupplier(Supplier supplier) async {
    final response = await _client
        .from('suppliers')
        .update(supplier.toJson())
        .eq('id', supplier.id)
        .select()
        .single();
    return Supplier.fromJson(response);
  }
}
