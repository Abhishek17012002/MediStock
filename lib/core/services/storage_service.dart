import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

final storageRepositoryProvider = Provider<StorageRepository>((ref) {
  return StorageRepository(ref.watch(supabaseClientProvider));
});

class StorageRepository {
  final SupabaseClient _client;

  StorageRepository(this._client);

  /// Upload staff avatar image to 'avatars' bucket
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String fileExtension,
  }) async {
    final path = '$userId/avatar.$fileExtension';
    await _client.storage.from('avatars').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(upsert: true),
        );
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  /// Upload medicine product image to 'medicine_images' bucket
  Future<String> uploadMedicineImage({
    required String medicineId,
    required Uint8List bytes,
    required String fileExtension,
  }) async {
    final path = '$medicineId/product.$fileExtension';
    await _client.storage.from('medicine_images').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(upsert: true),
        );
    return _client.storage.from('medicine_images').getPublicUrl(path);
  }

  /// Upload generated PDF invoice to private 'invoices' bucket
  Future<String> uploadInvoicePdf({
    required String invoiceNumber,
    required Uint8List pdfBytes,
  }) async {
    final path = 'invoices/$invoiceNumber.pdf';
    await _client.storage.from('invoices').uploadBinary(
          path,
          pdfBytes,
          fileOptions: const FileOptions(
            contentType: 'application/pdf',
            upsert: true,
          ),
        );
    return _client.storage.from('invoices').getPublicUrl(path);
  }
}
