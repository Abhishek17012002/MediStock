import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category_model.dart';
import '../models/medicine_model.dart';
import '../models/batch_model.dart';
import '../../../core/services/supabase_service.dart';

final medicinesRepositoryProvider = Provider<MedicinesRepository>((ref) {
  return MedicinesRepository(ref.watch(supabaseClientProvider));
});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.watch(medicinesRepositoryProvider).getCategories();
});

final medicinesStockViewProvider = FutureProvider<List<Medicine>>((ref) async {
  return ref.watch(medicinesRepositoryProvider).getMedicinesStockView();
});

final expiringBatchesProvider = FutureProvider<List<MedicineBatch>>((ref) async {
  return ref.watch(medicinesRepositoryProvider).getExpiringBatches();
});

class MedicinesRepository {
  final SupabaseClient _client;

  MedicinesRepository(this._client);

  // --------------------------------------------------------------------------
  // CATEGORIES
  // --------------------------------------------------------------------------
  Future<List<Category>> getCategories() async {
    final response = await _client
        .from('categories')
        .select()
        .order('name', ascending: true);
    return (response as List).map((e) => Category.fromJson(e)).toList();
  }

  Future<Category> addCategory(String name, String? description) async {
    final response = await _client
        .from('categories')
        .insert({'name': name, 'description': description})
        .select()
        .single();
    return Category.fromJson(response);
  }

  // --------------------------------------------------------------------------
  // MEDICINES & STOCK VIEWS
  // --------------------------------------------------------------------------

  /// Get medicines from total stock view `vw_total_medicine_stock`
  Future<List<Medicine>> getMedicinesStockView() async {
    final response = await _client
        .from('vw_total_medicine_stock')
        .select()
        .order('medicine_name', ascending: true);
    return (response as List).map((e) => Medicine.fromJson(e)).toList();
  }

  /// Get medicine details by ID with batches
  Future<Medicine> getMedicineById(String id) async {
    final response = await _client
        .from('medicines')
        .select('*, categories(name)')
        .eq('id', id)
        .single();
    return Medicine.fromJson(response);
  }

  /// Add new medicine catalog entry
  Future<Medicine> createMedicine(Medicine medicine) async {
    final payload = medicine.toJson()..remove('id');
    final response = await _client
        .from('medicines')
        .insert(payload)
        .select()
        .single();
    return Medicine.fromJson(response);
  }

  /// Update existing medicine
  Future<Medicine> updateMedicine(Medicine medicine) async {
    final response = await _client
        .from('medicines')
        .update(medicine.toJson())
        .eq('id', medicine.id)
        .select()
        .single();
    return Medicine.fromJson(response);
  }

  /// Delete medicine (Admin / Pharmacist only as per RLS)
  Future<void> deleteMedicine(String id) async {
    await _client.from('medicines').delete().eq('id', id);
  }

  // --------------------------------------------------------------------------
  // BATCHES & EXPIRY TRACKING
  // --------------------------------------------------------------------------

  /// Get all batches for a specific medicine
  Future<List<MedicineBatch>> getBatchesForMedicine(String medicineId) async {
    final response = await _client
        .from('medicine_batches')
        .select()
        .eq('medicine_id', medicineId)
        .order('expiry_date', ascending: true);
    return (response as List).map((e) => MedicineBatch.fromJson(e)).toList();
  }

  /// Get batches expiring soon from database view `vw_expiring_batches`
  Future<List<MedicineBatch>> getExpiringBatches() async {
    final response = await _client
        .from('vw_expiring_batches')
        .select()
        .order('expiry_date', ascending: true);
    return (response as List).map((e) => MedicineBatch.fromJson(e)).toList();
  }

  /// Create new batch for a medicine
  Future<MedicineBatch> createBatch(MedicineBatch batch) async {
    final payload = batch.toJson()..remove('id');
    final response = await _client
        .from('medicine_batches')
        .insert(payload)
        .select()
        .single();
    return MedicineBatch.fromJson(response);
  }

  /// Update batch stock quantity or expiry
  Future<MedicineBatch> updateBatch(MedicineBatch batch) async {
    final response = await _client
        .from('medicine_batches')
        .update(batch.toJson())
        .eq('id', batch.id)
        .select()
        .single();
    return MedicineBatch.fromJson(response);
  }
}
