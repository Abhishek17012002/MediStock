/// Payment method enum matching PostgreSQL payment_method enum
enum PaymentMethod {
  cash,
  card,
  upi,
  credit,
  other;

  static PaymentMethod fromString(String val) {
    switch (val.toLowerCase()) {
      case 'card':
        return PaymentMethod.card;
      case 'upi':
        return PaymentMethod.upi;
      case 'credit':
        return PaymentMethod.credit;
      case 'other':
        return PaymentMethod.other;
      case 'cash':
      default:
        return PaymentMethod.cash;
    }
  }

  String toValue() => name;
}

/// Sale status enum matching PostgreSQL sale_status enum
enum SaleStatus {
  completed,
  pending,
  cancelled,
  refunded;

  static SaleStatus fromString(String val) {
    switch (val.toLowerCase()) {
      case 'pending':
        return SaleStatus.pending;
      case 'cancelled':
        return SaleStatus.cancelled;
      case 'refunded':
        return SaleStatus.refunded;
      case 'completed':
      default:
        return SaleStatus.completed;
    }
  }

  String toValue() => name;
}

/// SaleItem model mapped from PostgreSQL public.sale_items table
class SaleItem {
  final String id;
  final String saleId;
  final String medicineId;
  final String? medicineName;
  final String batchId;
  final String? batchNumber;
  final int quantity;
  final double unitPrice;
  final double discount;
  final double subtotal;
  final DateTime createdAt;

  SaleItem({
    String? id,
    String? saleId,
    required this.medicineId,
    this.medicineName,
    String? batchId,
    String? batchNumber,
    String? batchNo,
    required this.quantity,
    double? unitPrice,
    double? price,
    this.discount = 0.0,
    double? subtotal,
    DateTime? createdAt,
    double? gstPercentage,
  })  : id = id ?? '',
        saleId = saleId ?? '',
        batchId = batchId ?? '',
        batchNumber = batchNumber ?? batchNo,
        unitPrice = unitPrice ?? price ?? 0.0,
        subtotal = subtotal ?? (((quantity) * (unitPrice ?? price ?? 0.0)) - discount),
        createdAt = createdAt ?? DateTime.now();

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    final qty = json['quantity'] as int? ?? 1;
    final price = (json['unit_price'] as num? ?? json['price'] as num? ?? 0.0).toDouble();
    final disc = (json['discount'] as num? ?? 0.0).toDouble();
    final calcSubtotal = (json['subtotal'] as num?)?.toDouble() ?? ((qty * price) - disc);

    return SaleItem(
      id: json['id'] as String? ?? json['sale_item_id']?.toString() ?? '',
      saleId: json['sale_id'] as String? ?? '',
      medicineId: json['medicine_id'] as String? ?? json['medicineId']?.toString() ?? '',
      medicineName: json['medicine_name'] as String? ?? json['medicines']?['name'] as String?,
      batchId: json['batch_id'] as String? ?? '',
      batchNumber: json['batch_number'] as String? ?? json['batch_no'] as String? ?? json['medicine_batches']?['batch_number'] as String?,
      quantity: qty,
      unitPrice: price,
      discount: disc,
      subtotal: calcSubtotal,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sale_id': saleId,
      'medicine_id': medicineId,
      'batch_id': batchId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'discount': discount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Legacy UI compatibility getters
  dynamic get saleItemId => id;
  double get price => unitPrice;
  double get lineTotal => subtotal;
  double get lineGst => subtotal * (gstPercentage / 100);
  String get batchNo => batchNumber ?? '';
  double get gstPercentage => 0.0;

  SaleItem copyWith({
    String? id,
    String? saleId,
    String? medicineId,
    String? medicineName,
    String? batchId,
    String? batchNumber,
    int? quantity,
    double? unitPrice,
    double? discount,
    double? subtotal,
    DateTime? createdAt,
  }) {
    return SaleItem(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      batchId: batchId ?? this.batchId,
      batchNumber: batchNumber ?? this.batchNumber,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
      subtotal: subtotal ?? this.subtotal,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Sale model mapped from PostgreSQL public.sales table
class Sale {
  final String id;
  final String invoiceNumber;
  final String? customerId;
  final String? customerName;
  final String cashierId;
  final String? cashierName;
  final double totalAmount;
  final double discountAmount;
  final double taxAmount;
  final double netAmount;
  final PaymentMethod paymentMethod;
  final SaleStatus status;
  final String? invoicePdfUrl;
  final List<SaleItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  Sale({
    String? id,
    dynamic saleId,
    String? invoiceNumber,
    String? invoiceNo,
    this.customerId,
    this.customerName,
    String? customerPhone,
    String? cashierId,
    this.cashierName,
    double? totalAmount,
    this.discountAmount = 0.0,
    double? taxAmount,
    double? gstAmount,
    double? netAmount,
    dynamic paymentMethod,
    dynamic status,
    this.invoicePdfUrl,
    this.items = const [],
    DateTime? createdAt,
    DateTime? saleDate,
    DateTime? updatedAt,
  })  : id = id ?? saleId?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        invoiceNumber = invoiceNumber ?? invoiceNo ?? 'INV-${DateTime.now().millisecondsSinceEpoch}',
        cashierId = cashierId ?? '1',
        totalAmount = totalAmount ?? 0.0,
        taxAmount = taxAmount ?? gstAmount ?? 0.0,
        netAmount = netAmount ?? totalAmount ?? 0.0,
        paymentMethod = paymentMethod is PaymentMethod
            ? paymentMethod
            : PaymentMethod.fromString(paymentMethod?.toString() ?? 'cash'),
        status = status is SaleStatus
            ? status
            : SaleStatus.fromString(status?.toString() ?? 'completed'),
        createdAt = createdAt ?? saleDate ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Sale.fromJson(Map<String, dynamic> json) {
    final rawItems = json['sale_items'] as List<dynamic>? ?? [];
    return Sale(
      id: json['id'] as String? ?? json['sale_id']?.toString() ?? '',
      invoiceNumber: json['invoice_number'] as String? ?? json['invoice_no'] as String? ?? '',
      customerId: json['customer_id'] as String?,
      customerName: json['customer_name'] as String? ?? json['customers']?['name'] as String?,
      cashierId: json['cashier_id'] as String? ?? '',
      cashierName: json['cashier_name'] as String? ?? json['profiles']?['full_name'] as String?,
      totalAmount: (json['total_amount'] as num? ?? 0.0).toDouble(),
      discountAmount: (json['discount_amount'] as num? ?? 0.0).toDouble(),
      taxAmount: (json['tax_amount'] as num? ?? json['gst_amount'] as num? ?? 0.0).toDouble(),
      netAmount: (json['net_amount'] as num? ?? 0.0).toDouble(),
      paymentMethod: PaymentMethod.fromString(json['payment_method'] as String? ?? 'cash'),
      status: SaleStatus.fromString(json['status'] as String? ?? 'completed'),
      invoicePdfUrl: json['invoice_pdf_url'] as String?,
      items: rawItems.map((e) => SaleItem.fromJson(e as Map<String, dynamic>)).toList(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : (json['sale_date'] != null ? DateTime.parse(json['sale_date'] as String) : DateTime.now()),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_number': invoiceNumber,
      'customer_id': customerId,
      'cashier_id': cashierId,
      'total_amount': totalAmount,
      'discount_amount': discountAmount,
      'tax_amount': taxAmount,
      'net_amount': netAmount,
      'payment_method': paymentMethod.toValue(),
      'status': status.toValue(),
      'invoice_pdf_url': invoicePdfUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Legacy UI compatibility getters
  dynamic get saleId => id;
  DateTime get saleDate => createdAt;
  int get itemCount => items.length;
  double get gstAmount => taxAmount;
  String? get customerPhone => null;
  String get invoiceNo => invoiceNumber;

  Sale copyWith({
    String? id,
    String? invoiceNumber,
    String? customerId,
    String? customerName,
    String? cashierId,
    String? cashierName,
    double? totalAmount,
    double? discountAmount,
    double? taxAmount,
    double? netAmount,
    PaymentMethod? paymentMethod,
    SaleStatus? status,
    String? invoicePdfUrl,
    List<SaleItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Sale(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      cashierId: cashierId ?? this.cashierId,
      cashierName: cashierName ?? this.cashierName,
      totalAmount: totalAmount ?? this.totalAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      netAmount: netAmount ?? this.netAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      invoicePdfUrl: invoicePdfUrl ?? this.invoicePdfUrl,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
