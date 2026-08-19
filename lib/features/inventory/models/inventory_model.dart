/// Inventory model mapped from MySQL inventory table
class Inventory {
  final int medicineId;
  final String? medicineName;
  final String? brand;
  final String? categoryName;
  final int totalStock;
  final double? mrp;
  final double? sellingPrice;
  final List<InventoryBatch>? batches;

  const Inventory({
    required this.medicineId, this.medicineName, this.brand,
    this.categoryName, required this.totalStock, this.mrp,
    this.sellingPrice, this.batches,
  });

  factory Inventory.fromJson(Map<String, dynamic> json) => Inventory(
    medicineId: json['medicine_id'] as int,
    medicineName: json['medicine_name'] as String?,
    brand: json['brand'] as String?,
    categoryName: json['category_name'] as String?,
    totalStock: json['total_stock'] as int? ?? 0,
    mrp: (json['mrp'] as num?)?.toDouble(),
    sellingPrice: (json['selling_price'] as num?)?.toDouble(),
    batches: json['batches'] != null
        ? (json['batches'] as List).map((e) => InventoryBatch.fromJson(e)).toList()
        : null,
  );

  Map<String, dynamic> toJson() => {
    'medicine_id': medicineId, 'medicine_name': medicineName,
    'total_stock': totalStock, 'mrp': mrp, 'selling_price': sellingPrice,
  };

  bool get isOutOfStock => totalStock <= 0;
  bool get isLowStock => totalStock > 0 && totalStock <= 20;
  bool get isCriticalStock => totalStock > 0 && totalStock <= 5;
  double get stockValue => (sellingPrice ?? 0) * totalStock;
}

class InventoryBatch {
  final String batchNo;
  final DateTime expiryDate;
  final int quantity;
  final double costPrice;

  const InventoryBatch({
    required this.batchNo, required this.expiryDate,
    required this.quantity, required this.costPrice,
  });

  factory InventoryBatch.fromJson(Map<String, dynamic> json) => InventoryBatch(
    batchNo: json['batch_no'] as String,
    expiryDate: DateTime.parse(json['expiry_date'] as String),
    quantity: json['quantity'] as int,
    costPrice: (json['cost_price'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'batch_no': batchNo, 'expiry_date': expiryDate.toIso8601String(),
    'quantity': quantity, 'cost_price': costPrice,
  };

  bool get isExpired => expiryDate.isBefore(DateTime.now());
  bool get isExpiringSoon => expiryDate.difference(DateTime.now()).inDays <= 90 && !isExpired;
}
