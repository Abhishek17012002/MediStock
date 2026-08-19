/// Medicine model mapped from PostgreSQL public.medicines table
class Medicine {
  final String id;
  final String name;
  final String? genericName;
  final String? sku;
  final String? barcode;
  final String? categoryId;
  final String? categoryName; // Joined from categories table or view
  final String? manufacturer;
  final String unit;
  final double purchasePrice;
  final double sellingPrice;
  final int reorderLevel;
  final String? imageUrl;
  final int? totalStock; // Computed from view or joined batches
  final DateTime createdAt;
  final DateTime updatedAt;

  Medicine({
    String? id,
    dynamic medicineId,
    String? name,
    String? genericName,
    String? composition,
    this.sku,
    this.barcode,
    this.categoryId,
    this.categoryName,
    String? manufacturer,
    String? brand,
    this.unit = 'strip',
    double? purchasePrice,
    double? sellingPrice,
    double? price,
    double? mrp,
    double? gstPercentage,
    this.reorderLevel = 10,
    this.imageUrl,
    int? totalStock,
    int? stock,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? medicineId?.toString() ?? '',
        name = name ?? '',
        genericName = genericName ?? composition,
        manufacturer = manufacturer ?? brand,
        purchasePrice = purchasePrice ?? 0.0,
        sellingPrice = sellingPrice ?? price ?? mrp ?? 0.0,
        totalStock = totalStock ?? stock,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'] as String? ?? json['medicine_id'] as String? ?? '',
      name: json['name'] as String? ?? json['medicine_name'] as String? ?? '',
      genericName: json['generic_name'] as String?,
      sku: json['sku'] as String?,
      barcode: json['barcode'] as String?,
      categoryId: json['category_id'] as String?,
      categoryName: json['category_name'] as String?,
      manufacturer: json['manufacturer'] as String?,
      unit: json['unit'] as String? ?? 'strip',
      purchasePrice: (json['purchase_price'] as num? ?? 0.0).toDouble(),
      sellingPrice: (json['selling_price'] as num? ?? 0.0).toDouble(),
      reorderLevel: json['reorder_level'] as int? ?? 10,
      imageUrl: json['image_url'] as String?,
      totalStock: json['total_stock_quantity'] as int? ?? json['total_stock'] as int?,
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
      'name': name,
      'generic_name': genericName,
      'sku': sku,
      'barcode': barcode,
      'category_id': categoryId,
      'manufacturer': manufacturer,
      'unit': unit,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'reorder_level': reorderLevel,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Legacy compatibility getters for existing UI components
  dynamic get medicineId => int.tryParse(id) ?? id.hashCode;
  int get stock => totalStock ?? 0;
  double get price => sellingPrice;
  double get mrp => sellingPrice;
  double get gstPercentage => 0.0;
  String? get brand => manufacturer;
  String? get composition => genericName;

  bool get isOutOfStock => (totalStock ?? 0) <= 0;
  bool get isLowStock => (totalStock ?? 0) > 0 && (totalStock ?? 0) <= reorderLevel;
  bool get isCriticalStock => (totalStock ?? 0) > 0 && (totalStock ?? 0) <= 5;
  bool get isInStock => (totalStock ?? 0) > 0;
  double get profitMargin => sellingPrice - purchasePrice;
  double get gstAmount => (sellingPrice * gstPercentage) / 100;
  double get priceWithGst => sellingPrice + gstAmount;
  double get discount => mrp > sellingPrice ? mrp - sellingPrice : 0;
  double get discountPercentage => mrp > 0 ? (discount / mrp) * 100 : 0;

  Medicine copyWith({
    String? id,
    String? name,
    String? genericName,
    String? sku,
    String? barcode,
    String? categoryId,
    String? categoryName,
    String? manufacturer,
    String? unit,
    double? purchasePrice,
    double? sellingPrice,
    int? reorderLevel,
    String? imageUrl,
    int? totalStock,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      genericName: genericName ?? this.genericName,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      manufacturer: manufacturer ?? this.manufacturer,
      unit: unit ?? this.unit,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      imageUrl: imageUrl ?? this.imageUrl,
      totalStock: totalStock ?? this.totalStock,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
