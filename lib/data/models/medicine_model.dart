/// Medicine model mapped from MySQL medicines table
class Medicine {
  final int medicineId;
  final String name;
  final int? categoryId;
  final String? categoryName; // Joined from categories table
  final String? brand;
  final String? composition;
  final double mrp;
  final double sellingPrice;
  final double gstPercentage;
  final int? stock; // Joined from inventory table

  const Medicine({
    required this.medicineId,
    required this.name,
    this.categoryId,
    this.categoryName,
    this.brand,
    this.composition,
    required this.mrp,
    required this.sellingPrice,
    required this.gstPercentage,
    this.stock,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      medicineId: json['medicine_id'] as int,
      name: json['name'] as String,
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String?,
      brand: json['brand'] as String?,
      composition: json['composition'] as String?,
      mrp: (json['mrp'] as num).toDouble(),
      sellingPrice: (json['selling_price'] as num).toDouble(),
      gstPercentage: (json['gst_percentage'] as num? ?? 0).toDouble(),
      stock: json['stock'] as int? ?? json['total_stock'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicine_id': medicineId,
      'name': name,
      'category_id': categoryId,
      'category_name': categoryName,
      'brand': brand,
      'composition': composition,
      'mrp': mrp,
      'selling_price': sellingPrice,
      'gst_percentage': gstPercentage,
      'stock': stock,
    };
  }

  /// Stock status helpers
  bool get isOutOfStock => (stock ?? 0) <= 0;
  bool get isLowStock => (stock ?? 0) > 0 && (stock ?? 0) <= 20;
  bool get isCriticalStock => (stock ?? 0) > 0 && (stock ?? 0) <= 5;
  bool get isInStock => (stock ?? 0) > 0;

  /// Price helpers
  double get gstAmount => (sellingPrice * gstPercentage) / 100;
  double get priceWithGst => sellingPrice + gstAmount;
  double get discount => mrp > sellingPrice ? mrp - sellingPrice : 0;
  double get discountPercentage => mrp > 0 ? (discount / mrp) * 100 : 0;

  Medicine copyWith({
    int? medicineId,
    String? name,
    int? categoryId,
    String? categoryName,
    String? brand,
    String? composition,
    double? mrp,
    double? sellingPrice,
    double? gstPercentage,
    int? stock,
  }) {
    return Medicine(
      medicineId: medicineId ?? this.medicineId,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      brand: brand ?? this.brand,
      composition: composition ?? this.composition,
      mrp: mrp ?? this.mrp,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      gstPercentage: gstPercentage ?? this.gstPercentage,
      stock: stock ?? this.stock,
    );
  }
}
