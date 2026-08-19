/// Purchase status enum matching PostgreSQL purchase_status enum
enum PurchaseStatus {
  ordered,
  received,
  cancelled,
  partial;

  static PurchaseStatus fromString(String val) {
    switch (val.toLowerCase()) {
      case 'ordered':
        return PurchaseStatus.ordered;
      case 'cancelled':
        return PurchaseStatus.cancelled;
      case 'partial':
        return PurchaseStatus.partial;
      case 'received':
      default:
        return PurchaseStatus.received;
    }
  }

  String toValue() => name;
}

/// PurchaseItem model mapped from PostgreSQL public.purchase_items table
class PurchaseItem {
  final String id;
  final String purchaseId;
  final String medicineId;
  final String? medicineName;
  final String batchNumber;
  final DateTime expiryDate;
  final int quantity;
  final double unitPrice;
  final double subtotal;
  final DateTime createdAt;

  PurchaseItem({
    String? id,
    dynamic purchaseItemId,
    String? purchaseId,
    dynamic medicineId,
    this.medicineName,
    String? batchNumber,
    String? batchNo,
    DateTime? expiryDate,
    int? quantity,
    double? unitPrice,
    double? costPrice,
    double? subtotal,
    double? lineTotal,
    DateTime? createdAt,
  })  : id = id ?? purchaseItemId?.toString() ?? '',
        purchaseId = purchaseId ?? '',
        medicineId = medicineId?.toString() ?? '',
        batchNumber = batchNumber ?? batchNo ?? '',
        expiryDate = expiryDate ?? DateTime.now(),
        quantity = quantity ?? 1,
        unitPrice = unitPrice ?? costPrice ?? 0.0,
        subtotal = subtotal ?? lineTotal ?? ((quantity ?? 1) * (unitPrice ?? costPrice ?? 0.0)),
        createdAt = createdAt ?? DateTime.now();

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    final qty = json['quantity'] as int? ?? 1;
    final price = (json['unit_price'] as num? ?? json['unitPrice'] as num? ?? 0.0).toDouble();

    return PurchaseItem(
      id: json['id'] as String? ?? json['purchase_item_id']?.toString() ?? '',
      purchaseId: json['purchase_id'] as String? ?? '',
      medicineId: json['medicine_id'] as String? ?? json['medicineId']?.toString() ?? '',
      medicineName: json['medicine_name'] as String? ?? json['medicines']?['name'] as String?,
      batchNumber: json['batch_number'] as String? ?? json['batchNo'] as String? ?? '',
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'] as String)
          : (json['expiryDate'] != null ? DateTime.parse(json['expiryDate'] as String) : DateTime.now()),
      quantity: qty,
      unitPrice: price,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? (json['lineTotal'] as num?)?.toDouble() ?? (qty * price),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'purchase_id': purchaseId,
      'medicine_id': medicineId,
      'batch_number': batchNumber,
      'expiry_date': expiryDate.toIso8601String().split('T')[0],
      'quantity': quantity,
      'unit_price': unitPrice,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Legacy UI getters
  String get batchNo => batchNumber;
  double get lineTotal => subtotal;
  dynamic get purchaseItemId => id;
}

/// Purchase model mapped from PostgreSQL public.purchases table
class Purchase {
  final String id;
  final String poNumber;
  final String supplierId;
  final String? supplierName;
  final String createdBy;
  final String? createdByName;
  final double totalAmount;
  final double discountAmount;
  final double taxAmount;
  final double netAmount;
  final PurchaseStatus status;
  final List<PurchaseItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  Purchase({
    String? id,
    dynamic purchaseId,
    String? poNumber,
    String? poNo,
    String? supplierId,
    this.supplierName,
    String? createdBy,
    this.createdByName,
    double? totalAmount,
    this.discountAmount = 0.0,
    this.taxAmount = 0.0,
    double? netAmount,
    dynamic status,
    this.items = const [],
    DateTime? createdAt,
    DateTime? purchaseDate,
    DateTime? updatedAt,
  })  : id = id ?? purchaseId?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        poNumber = poNumber ?? poNo ?? 'PO-${DateTime.now().millisecondsSinceEpoch}',
        supplierId = supplierId ?? '1',
        createdBy = createdBy ?? '1',
        totalAmount = totalAmount ?? 0.0,
        netAmount = netAmount ?? totalAmount ?? 0.0,
        status = status is PurchaseStatus
            ? status
            : PurchaseStatus.fromString(status?.toString() ?? 'received'),
        createdAt = createdAt ?? purchaseDate ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Purchase.fromJson(Map<String, dynamic> json) {
    final rawItems = json['purchase_items'] as List<dynamic>? ?? json['items'] as List<dynamic>? ?? [];
    return Purchase(
      id: json['id'] as String? ?? json['purchase_id']?.toString() ?? '',
      poNumber: json['po_number'] as String? ?? json['poNo'] as String? ?? '',
      supplierId: json['supplier_id'] as String? ?? json['supplierId']?.toString() ?? '',
      supplierName: json['supplier_name'] as String? ?? json['suppliers']?['name'] as String?,
      createdBy: json['created_by'] as String? ?? '',
      createdByName: json['profiles']?['full_name'] as String?,
      totalAmount: (json['total_amount'] as num? ?? json['totalAmount'] as num? ?? 0.0).toDouble(),
      discountAmount: (json['discount_amount'] as num? ?? 0.0).toDouble(),
      taxAmount: (json['tax_amount'] as num? ?? 0.0).toDouble(),
      netAmount: (json['net_amount'] as num? ?? 0.0).toDouble(),
      status: PurchaseStatus.fromString(json['status'] as String? ?? 'received'),
      items: rawItems.map((e) => PurchaseItem.fromJson(e as Map<String, dynamic>)).toList(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : (json['purchaseDate'] != null ? DateTime.parse(json['purchaseDate'] as String) : DateTime.now()),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'po_number': poNumber,
      'supplier_id': supplierId,
      'created_by': createdBy,
      'total_amount': totalAmount,
      'discount_amount': discountAmount,
      'tax_amount': taxAmount,
      'net_amount': netAmount,
      'status': status.toValue(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Legacy UI getters
  dynamic get purchaseId => id;
  DateTime get purchaseDate => createdAt;
  int get itemCount => items.length;
  String get poNo => poNumber;

  Purchase copyWith({
    String? id,
    String? poNumber,
    String? supplierId,
    String? supplierName,
    String? createdBy,
    String? createdByName,
    double? totalAmount,
    double? discountAmount,
    double? taxAmount,
    double? netAmount,
    PurchaseStatus? status,
    List<PurchaseItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Purchase(
      id: id ?? this.id,
      poNumber: poNumber ?? this.poNumber,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      totalAmount: totalAmount ?? this.totalAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      netAmount: netAmount ?? this.netAmount,
      status: status ?? this.status,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
