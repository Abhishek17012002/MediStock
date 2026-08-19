import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/purchase_model.dart';
import '../../../core/services/supabase_service.dart';

final purchasesRepositoryProvider = Provider<PurchasesRepository>((ref) {
  return PurchasesRepository(ref.watch(supabaseClientProvider));
});

final purchasesListProvider = FutureProvider<List<Purchase>>((ref) async {
  return ref.watch(purchasesRepositoryProvider).getPurchases();
});

class PurchasesRepository {
  final SupabaseClient _client;

  PurchasesRepository(this._client);

  /// Create purchase order with line items & create/update medicine batches
  Future<Purchase> createPurchase({
    required String poNumber,
    required String supplierId,
    required String createdBy,
    required double totalAmount,
    double discountAmount = 0.0,
    double taxAmount = 0.0,
    required double netAmount,
    required List<Map<String, dynamic>> items, // [{medicine_id, batch_number, expiry_date, quantity, unit_price}]
  }) async {
    // 1. Insert Purchase Header
    final purchaseData = {
      'po_number': poNumber,
      'supplier_id': supplierId,
      'created_by': createdBy,
      'total_amount': totalAmount,
      'discount_amount': discountAmount,
      'tax_amount': taxAmount,
      'net_amount': netAmount,
      'status': 'received',
    };

    final insertedPurchase = await _client
        .from('purchases')
        .insert(purchaseData)
        .select()
        .single();

    final purchaseId = insertedPurchase['id'] as String;

    // 2. Insert Purchase Line Items
    final purchaseItemsPayload = items.map((item) {
      return {
        'purchase_id': purchaseId,
        'medicine_id': item['medicine_id'],
        'batch_number': item['batch_number'],
        'expiry_date': item['expiry_date'],
        'quantity': item['quantity'],
        'unit_price': item['unit_price'],
      };
    }).toList();

    await _client.from('purchase_items').insert(purchaseItemsPayload);

    // 3. Upsert Medicine Batches for stock entry
    for (final item in items) {
      final medicineId = item['medicine_id'] as String;
      final batchNumber = item['batch_number'] as String;
      final expiryDate = item['expiry_date'] as String;
      final qty = item['quantity'] as int;
      final costPrice = (item['unit_price'] as num).toDouble();

      final existing = await _client
          .from('medicine_batches')
          .select()
          .eq('medicine_id', medicineId)
          .eq('batch_number', batchNumber)
          .maybeSingle();

      if (existing != null) {
        final currentQty = existing['quantity_in_stock'] as int? ?? 0;
        await _client.from('medicine_batches').update({
          'quantity_in_stock': currentQty + qty,
          'purchase_price': costPrice,
          'expiry_date': expiryDate,
        }).eq('id', existing['id']);
      } else {
        // Create new batch
        final med = await _client.from('medicines').select('selling_price').eq('id', medicineId).single();
        final sellingPrice = (med['selling_price'] as num? ?? (costPrice * 1.2)).toDouble();

        await _client.from('medicine_batches').insert({
          'medicine_id': medicineId,
          'batch_number': batchNumber,
          'expiry_date': expiryDate,
          'quantity_in_stock': qty,
          'purchase_price': costPrice,
          'selling_price': sellingPrice,
        });
      }
    }

    return getPurchaseById(purchaseId);
  }

  /// Get single purchase details by ID with items
  Future<Purchase> getPurchaseById(String purchaseId) async {
    final response = await _client
        .from('purchases')
        .select('''
          *,
          suppliers(name),
          profiles(full_name),
          purchase_items(
            *,
            medicines(name)
          )
        ''')
        .eq('id', purchaseId)
        .single();

    return Purchase.fromJson(response);
  }

  /// Get list of purchase orders
  Future<List<Purchase>> getPurchases({int limit = 50}) async {
    final response = await _client
        .from('purchases')
        .select('''
          *,
          suppliers(name),
          profiles(full_name),
          purchase_items(
            *,
            medicines(name)
          )
        ''')
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List).map((e) => Purchase.fromJson(e)).toList();
  }
}
