/// Purchase model mapped from MySQL purchases table
class Purchase {
  final int purchaseId;
  final int? supplierId;
  final String? supplierName; // Joined
  final DateTime purchaseDate;
  final double totalAmount;
  final List<PurchaseItem>? items;

  const Purchase({
    required this.purchaseId,
    this.supplierId,
    this.supplierName,
    required this.purchaseDate,
    required this.totalAmount,
    this.items,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      purchaseId: json['purchase_id'] as int,
      supplierId: json['supplier_id'] as int?,
      supplierName: json['supplier_name'] as String?,
      purchaseDate: DateTime.parse(json['purchase_date'] as String),
      totalAmount: (json['total_amount'] as num).toDouble(),
      items: json['items'] != null
          ? (json['items'] as List).map((e) => PurchaseItem.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'purchase_id': purchaseId,
      'supplier_id': supplierId,
      'supplier_name': supplierName,
      'purchase_date': purchaseDate.toIso8601String(),
      'total_amount': totalAmount,
      if (items != null) 'items': items!.map((e) => e.toJson()).toList(),
    };
  }

  int get itemCount => items?.length ?? 0;
  int get totalQuantity => items?.fold(0, (sum, item) => sum! + item.quantity) ?? 0;

  Purchase copyWith({
    int? purchaseId,
    int? supplierId,
    String? supplierName,
    DateTime? purchaseDate,
    double? totalAmount,
    List<PurchaseItem>? items,
  }) {
    return Purchase(
      purchaseId: purchaseId ?? this.purchaseId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      totalAmount: totalAmount ?? this.totalAmount,
      items: items ?? this.items,
    );
  }
}

/// PurchaseItem model mapped from MySQL purchase_items table
class PurchaseItem {
  final int? id;
  final int? purchaseId;
  final int medicineId;
  final String? medicineName; // Joined
  final String batchNo;
  final DateTime expiryDate;
  final int quantity;
  final double costPrice;

  const PurchaseItem({
    this.id,
    this.purchaseId,
    required this.medicineId,
    this.medicineName,
    required this.batchNo,
    required this.expiryDate,
    required this.quantity,
    required this.costPrice,
  });

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      id: json['id'] as int?,
      purchaseId: json['purchase_id'] as int?,
      medicineId: json['medicine_id'] as int,
      medicineName: json['medicine_name'] as String?,
      batchNo: json['batch_no'] as String,
      expiryDate: DateTime.parse(json['expiry_date'] as String),
      quantity: json['quantity'] as int,
      costPrice: (json['cost_price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (purchaseId != null) 'purchase_id': purchaseId,
      'medicine_id': medicineId,
      'medicine_name': medicineName,
      'batch_no': batchNo,
      'expiry_date': expiryDate.toIso8601String(),
      'quantity': quantity,
      'cost_price': costPrice,
    };
  }

  double get lineTotal => costPrice * quantity;

  PurchaseItem copyWith({
    int? id,
    int? purchaseId,
    int? medicineId,
    String? medicineName,
    String? batchNo,
    DateTime? expiryDate,
    int? quantity,
    double? costPrice,
  }) {
    return PurchaseItem(
      id: id ?? this.id,
      purchaseId: purchaseId ?? this.purchaseId,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      batchNo: batchNo ?? this.batchNo,
      expiryDate: expiryDate ?? this.expiryDate,
      quantity: quantity ?? this.quantity,
      costPrice: costPrice ?? this.costPrice,
    );
  }
}
