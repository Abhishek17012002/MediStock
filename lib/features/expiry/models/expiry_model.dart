/// Expiry tracking model mapped from MySQL expiry_tracking table
class ExpiryTracking {
  final int id;
  final int medicineId;
  final String? medicineName;
  final String? brand;
  final String batchNo;
  final DateTime expiryDate;
  final int quantity;

  const ExpiryTracking({
    required this.id, required this.medicineId, this.medicineName,
    this.brand, required this.batchNo, required this.expiryDate,
    required this.quantity,
  });

  factory ExpiryTracking.fromJson(Map<String, dynamic> json) => ExpiryTracking(
    id: json['id'] as int,
    medicineId: json['medicine_id'] as int,
    medicineName: json['medicine_name'] as String?,
    brand: json['brand'] as String?,
    batchNo: json['batch_no'] as String,
    expiryDate: DateTime.parse(json['expiry_date'] as String),
    quantity: json['quantity'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'medicine_id': medicineId, 'batch_no': batchNo,
    'expiry_date': expiryDate.toIso8601String(), 'quantity': quantity,
  };

  bool get isExpired => expiryDate.isBefore(DateTime.now());
  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;
  bool get isCritical => daysUntilExpiry >= 0 && daysUntilExpiry <= 30;
  bool get isWarning => daysUntilExpiry > 30 && daysUntilExpiry <= 90;
}

/// Dashboard summary model
class DashboardSummary {
  final double todaySales;
  final double monthSales;
  final int totalMedicines;
  final int lowStockCount;
  final int expiringCount;
  final int todayTransactions;
  final List<DailySalesPoint> weeklySales;

  const DashboardSummary({
    required this.todaySales, required this.monthSales,
    required this.totalMedicines, required this.lowStockCount,
    required this.expiringCount, required this.todayTransactions,
    required this.weeklySales,
  });
}

class DailySalesPoint {
  final DateTime date;
  final double amount;
  const DailySalesPoint({required this.date, required this.amount});
}
