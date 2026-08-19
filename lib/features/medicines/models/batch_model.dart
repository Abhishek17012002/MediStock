/// MedicineBatch model mapped from PostgreSQL public.medicine_batches table
class MedicineBatch {
  final String id;
  final String medicineId;
  final String? medicineName; // Joined from medicines table
  final String batchNumber;
  final DateTime expiryDate;
  final int quantityInStock;
  final double purchasePrice;
  final double sellingPrice;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MedicineBatch({
    required this.id,
    required this.medicineId,
    this.medicineName,
    required this.batchNumber,
    required this.expiryDate,
    required this.quantityInStock,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MedicineBatch.fromJson(Map<String, dynamic> json) {
    return MedicineBatch(
      id: json['id'] as String? ?? json['batch_id'] as String? ?? '',
      medicineId: json['medicine_id'] as String? ?? '',
      medicineName: json['medicine_name'] as String?,
      batchNumber: json['batch_number'] as String? ?? '',
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'] as String)
          : DateTime.now(),
      quantityInStock: json['quantity_in_stock'] as int? ?? 0,
      purchasePrice: (json['purchase_price'] as num? ?? 0.0).toDouble(),
      sellingPrice: (json['selling_price'] as num? ?? 0.0).toDouble(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicine_id': medicineId,
      'batch_number': batchNumber,
      'expiry_date': expiryDate.toIso8601String().split('T')[0],
      'quantity_in_stock': quantityInStock,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isExpired => expiryDate.isBefore(DateTime.now());
  
  bool isExpiringWithin(int days) {
    final threshold = DateTime.now().add(Duration(days: days));
    return expiryDate.isBefore(threshold) && !isExpired;
  }

  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;

  MedicineBatch copyWith({
    String? id,
    String? medicineId,
    String? medicineName,
    String? batchNumber,
    DateTime? expiryDate,
    int? quantityInStock,
    double? purchasePrice,
    double? sellingPrice,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicineBatch(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      batchNumber: batchNumber ?? this.batchNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      quantityInStock: quantityInStock ?? this.quantityInStock,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
