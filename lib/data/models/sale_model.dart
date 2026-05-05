/// Sale model mapped from MySQL sales table
class Sale {
  final int saleId;
  final int? customerId;
  final String? customerName; // Joined
  final DateTime saleDate;
  final double totalAmount;
  final double gstAmount;
  final String paymentMethod;
  final List<SaleItem>? items;

  const Sale({
    required this.saleId,
    this.customerId,
    this.customerName,
    required this.saleDate,
    required this.totalAmount,
    required this.gstAmount,
    required this.paymentMethod,
    this.items,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      saleId: json['sale_id'] as int,
      customerId: json['customer_id'] as int?,
      customerName: json['customer_name'] as String?,
      saleDate: DateTime.parse(json['sale_date'] as String),
      totalAmount: (json['total_amount'] as num).toDouble(),
      gstAmount: (json['gst_amount'] as num? ?? 0).toDouble(),
      paymentMethod: json['payment_method'] as String? ?? 'Cash',
      items: json['items'] != null
          ? (json['items'] as List).map((e) => SaleItem.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sale_id': saleId,
      'customer_id': customerId,
      'customer_name': customerName,
      'sale_date': saleDate.toIso8601String(),
      'total_amount': totalAmount,
      'gst_amount': gstAmount,
      'payment_method': paymentMethod,
      if (items != null) 'items': items!.map((e) => e.toJson()).toList(),
    };
  }

  double get subtotal => totalAmount - gstAmount;
  int get itemCount => items?.fold(0, (sum, item) => sum! + item.quantity) ?? 0;

  Sale copyWith({
    int? saleId,
    int? customerId,
    String? customerName,
    DateTime? saleDate,
    double? totalAmount,
    double? gstAmount,
    String? paymentMethod,
    List<SaleItem>? items,
  }) {
    return Sale(
      saleId: saleId ?? this.saleId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      saleDate: saleDate ?? this.saleDate,
      totalAmount: totalAmount ?? this.totalAmount,
      gstAmount: gstAmount ?? this.gstAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      items: items ?? this.items,
    );
  }
}

/// SaleItem model mapped from MySQL sale_items table
class SaleItem {
  final int? id;
  final int? saleId;
  final int medicineId;
  final String? medicineName; // Joined
  final int quantity;
  final double price;
  final String? batchNo;
  final double? gstPercentage; // Joined from medicine

  const SaleItem({
    this.id,
    this.saleId,
    required this.medicineId,
    this.medicineName,
    required this.quantity,
    required this.price,
    this.batchNo,
    this.gstPercentage,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      id: json['id'] as int?,
      saleId: json['sale_id'] as int?,
      medicineId: json['medicine_id'] as int,
      medicineName: json['medicine_name'] as String?,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
      batchNo: json['batch_no'] as String?,
      gstPercentage: (json['gst_percentage'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      'medicine_id': medicineId,
      'medicine_name': medicineName,
      'quantity': quantity,
      'price': price,
      'batch_no': batchNo,
      'gst_percentage': gstPercentage,
    };
  }

  double get lineTotal => price * quantity;
  double get lineGst => gstPercentage != null ? (lineTotal * gstPercentage!) / 100 : 0;
  double get lineTotalWithGst => lineTotal + lineGst;

  SaleItem copyWith({
    int? id,
    int? saleId,
    int? medicineId,
    String? medicineName,
    int? quantity,
    double? price,
    String? batchNo,
    double? gstPercentage,
  }) {
    return SaleItem(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      batchNo: batchNo ?? this.batchNo,
      gstPercentage: gstPercentage ?? this.gstPercentage,
    );
  }
}
