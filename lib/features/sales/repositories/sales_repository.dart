import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/sale_model.dart';
import '../../../core/services/supabase_service.dart';

final salesRepositoryProvider = Provider<SalesRepository>((ref) {
  return SalesRepository(ref.watch(supabaseClientProvider));
});

final recentSalesProvider = FutureProvider<List<Sale>>((ref) async {
  return ref.watch(salesRepositoryProvider).getRecentSales();
});

class SalesRepository {
  final SupabaseClient _client;

  SalesRepository(this._client);

  /// Create a new sale with line items
  /// Stock quantity is automatically deducted via PostgreSQL database trigger trg_sale_item_stock_deduct
  Future<Sale> createSale({
    required String invoiceNumber,
    String? customerId,
    required String cashierId,
    required double totalAmount,
    double discountAmount = 0.0,
    double taxAmount = 0.0,
    required double netAmount,
    required PaymentMethod paymentMethod,
    required List<Map<String, dynamic>> items, // [{medicine_id, batch_id, quantity, unit_price, discount}]
  }) async {
    // 1. Insert Sales Header
    final saleData = {
      'invoice_number': invoiceNumber,
      'customer_id': customerId,
      'cashier_id': cashierId,
      'total_amount': totalAmount,
      'discount_amount': discountAmount,
      'tax_amount': taxAmount,
      'net_amount': netAmount,
      'payment_method': paymentMethod.toValue(),
      'status': 'completed',
    };

    final insertedSale = await _client
        .from('sales')
        .insert(saleData)
        .select()
        .single();

    final saleId = insertedSale['id'] as String;

    // 2. Insert Sale Items
    final saleItemsPayload = items.map((item) {
      return {
        'sale_id': saleId,
        'medicine_id': item['medicine_id'],
        'batch_id': item['batch_id'],
        'quantity': item['quantity'],
        'unit_price': item['unit_price'],
        'discount': item['discount'] ?? 0.0,
      };
    }).toList();

    await _client.from('sale_items').insert(saleItemsPayload);

    // 3. Update Customer Outstanding Balance if payment_method is credit
    if (paymentMethod == PaymentMethod.credit && customerId != null) {
      await _client.rpc('increment_customer_balance', params: {
        'c_id': customerId,
        'amount': netAmount,
      }).catchError((_) async {
        // Fallback standard update if RPC not present
        final cust = await _client.from('customers').select('outstanding_balance').eq('id', customerId).single();
        final currentBal = (cust['outstanding_balance'] as num? ?? 0.0).toDouble();
        await _client.from('customers').update({'outstanding_balance': currentBal + netAmount}).eq('id', customerId);
      });
    }

    return getSaleById(saleId);
  }

  /// Get sale details by ID including joined customer, cashier, and items
  Future<Sale> getSaleById(String saleId) async {
    final response = await _client
        .from('sales')
        .select('''
          *,
          customers(name),
          profiles(full_name),
          sale_items(
            *,
            medicines(name),
            medicine_batches(batch_number)
          )
        ''')
        .eq('id', saleId)
        .single();

    return Sale.fromJson(response);
  }

  /// Get recent sales list for POS or history screen
  Future<List<Sale>> getRecentSales({int limit = 50}) async {
    final response = await _client
        .from('sales')
        .select('''
          *,
          customers(name),
          profiles(full_name),
          sale_items(
            *,
            medicines(name)
          )
        ''')
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List).map((e) => Sale.fromJson(e)).toList();
  }
}
