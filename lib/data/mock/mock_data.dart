import '../models/people_models.dart';
import '../../features/medicines/models/medicine_model.dart';
import '../../features/medicines/models/category_model.dart';
import '../../features/sales/models/sale_model.dart';
import '../../features/purchases/models/purchase_model.dart';
import '../../features/expiry/models/expiry_model.dart';
import '../../features/staff/models/staff_model.dart';

/// Mock data for development - simulates API responses
class MockData {
  MockData._();

  static final List<Category> categories = [
    Category(categoryId: '1', categoryName: 'Tablets'),
    Category(categoryId: '2', categoryName: 'Capsules'),
    Category(categoryId: '3', categoryName: 'Syrups'),
    Category(categoryId: '4', categoryName: 'Injections'),
    Category(categoryId: '5', categoryName: 'Drops'),
    Category(categoryId: '6', categoryName: 'Ointments'),
    Category(categoryId: '7', categoryName: 'Creams'),
    Category(categoryId: '8', categoryName: 'Supplements'),
    Category(categoryId: '9', categoryName: 'Surgical'),
    Category(categoryId: '10', categoryName: 'OTC'),
  ];

  static final List<Medicine> medicines = [
    Medicine(medicineId: '1', name: 'Paracetamol 500mg', categoryId: '1', categoryName: 'Tablets', brand: 'Crocin', composition: 'Paracetamol', mrp: 35.00, sellingPrice: 30.00, gstPercentage: 12, stock: 250),
    Medicine(medicineId: '2', name: 'Amoxicillin 250mg', categoryId: '2', categoryName: 'Capsules', brand: 'Mox', composition: 'Amoxicillin', mrp: 120.00, sellingPrice: 105.00, gstPercentage: 12, stock: 80),
    Medicine(medicineId: '3', name: 'Cetirizine 10mg', categoryId: '1', categoryName: 'Tablets', brand: 'Alerid', composition: 'Cetirizine HCl', mrp: 45.00, sellingPrice: 38.00, gstPercentage: 12, stock: 150),
    Medicine(medicineId: '4', name: 'Cough Syrup', categoryId: '3', categoryName: 'Syrups', brand: 'Benadryl', composition: 'Diphenhydramine', mrp: 95.00, sellingPrice: 85.00, gstPercentage: 12, stock: 45),
    Medicine(medicineId: '5', name: 'Insulin Injection', categoryId: '4', categoryName: 'Injections', brand: 'Lantus', composition: 'Insulin Glargine', mrp: 1200.00, sellingPrice: 1100.00, gstPercentage: 5, stock: 12),
    Medicine(medicineId: '6', name: 'Eye Drops', categoryId: '5', categoryName: 'Drops', brand: 'Refresh Tears', composition: 'Carboxymethylcellulose', mrp: 180.00, sellingPrice: 160.00, gstPercentage: 12, stock: 65),
    Medicine(medicineId: '7', name: 'Betadine Ointment', categoryId: '6', categoryName: 'Ointments', brand: 'Betadine', composition: 'Povidone-Iodine', mrp: 75.00, sellingPrice: 65.00, gstPercentage: 12, stock: 8),
    Medicine(medicineId: '8', name: 'Pantoprazole 40mg', categoryId: '1', categoryName: 'Tablets', brand: 'Pan-D', composition: 'Pantoprazole + Domperidone', mrp: 160.00, sellingPrice: 140.00, gstPercentage: 12, stock: 95),
    Medicine(medicineId: '9', name: 'Azithromycin 500mg', categoryId: '1', categoryName: 'Tablets', brand: 'Azithral', composition: 'Azithromycin', mrp: 98.00, sellingPrice: 85.00, gstPercentage: 12, stock: 3),
    Medicine(medicineId: '10', name: 'Multivitamin Capsules', categoryId: '8', categoryName: 'Supplements', brand: 'Supradyn', composition: 'Multivitamins + Minerals', mrp: 75.00, sellingPrice: 65.00, gstPercentage: 12, stock: 200),
    Medicine(medicineId: '11', name: 'Dolo 650mg', categoryId: '1', categoryName: 'Tablets', brand: 'Dolo', composition: 'Paracetamol', mrp: 32.00, sellingPrice: 28.00, gstPercentage: 12, stock: 300),
    Medicine(medicineId: '12', name: 'Volini Spray', categoryId: '10', categoryName: 'OTC', brand: 'Volini', composition: 'Diclofenac Diethylamine', mrp: 220.00, sellingPrice: 195.00, gstPercentage: 18, stock: 18),
    Medicine(medicineId: '13', name: 'ORS Sachet', categoryId: '10', categoryName: 'OTC', brand: 'Electral', composition: 'ORS Powder', mrp: 22.00, sellingPrice: 20.00, gstPercentage: 5, stock: 0),
    Medicine(medicineId: '14', name: 'Ibuprofen 400mg', categoryId: '1', categoryName: 'Tablets', brand: 'Brufen', composition: 'Ibuprofen', mrp: 28.00, sellingPrice: 24.00, gstPercentage: 12, stock: 4),
    Medicine(medicineId: '15', name: 'Omeprazole 20mg', categoryId: '2', categoryName: 'Capsules', brand: 'Omez', composition: 'Omeprazole', mrp: 85.00, sellingPrice: 72.00, gstPercentage: 12, stock: 110),
  ];

  static final List<Supplier> suppliers = [
    Supplier(id: '1', name: 'MedPlus Distributors', contactPerson: '', phone: '9876543210', email: '', address: '123 Pharma Street, Mumbai', outstandingBalance: 0.0, createdAt: DateTime.now(), updatedAt: DateTime.now()),
    Supplier(id: '2', name: 'Apollo Pharma Supply', contactPerson: '', phone: '9876543211', email: '', address: '456 Health Road, Delhi', outstandingBalance: 0.0, createdAt: DateTime.now(), updatedAt: DateTime.now()),
    Supplier(id: '3', name: 'Sun Pharma Direct', contactPerson: '', phone: '9876543212', email: '', address: '789 Medical Lane, Hyderabad', outstandingBalance: 0.0, createdAt: DateTime.now(), updatedAt: DateTime.now()),
  ];

  static final List<Customer> customers = [
    Customer(id: '1', name: 'Rajesh Kumar', phone: '9123456789', email: '', address: '42 Gandhi Nagar', outstandingBalance: 0.0, createdAt: DateTime.now(), updatedAt: DateTime.now()),
    Customer(id: '2', name: 'Priya Sharma', phone: '9123456790', email: '', address: '15 MG Road', outstandingBalance: 0.0, createdAt: DateTime.now(), updatedAt: DateTime.now()),
    Customer(id: '3', name: 'Amit Patel', phone: '9123456791', email: '', address: '78 Station Road', outstandingBalance: 0.0, createdAt: DateTime.now(), updatedAt: DateTime.now()),
    Customer(id: '4', name: 'Sunita Devi', phone: '9123456792', email: '', address: '23 Nehru Colony', outstandingBalance: 0.0, createdAt: DateTime.now(), updatedAt: DateTime.now()),
    Customer(id: '5', name: 'Walk-in Customer', phone: null, email: null, address: null, outstandingBalance: 0.0, createdAt: DateTime.now(), updatedAt: DateTime.now()),
  ];

  static final List<Staff> staffMembers = [
    const Staff(staffId: 1, ownerId: 1, name: 'Vikram Singh', role: 'Admin', phone: '9988776655'),
    const Staff(staffId: 2, ownerId: 1, name: 'Neha Gupta', role: 'Cashier', phone: '9988776656'),
    const Staff(staffId: 3, ownerId: 1, name: 'Rahul Verma', role: 'Manager', phone: '9988776657'),
  ];

  static List<Sale> get recentSales {
    final now = DateTime.now();
    return [
      Sale(saleId: 1, customerId: '1', customerName: 'Rajesh Kumar', customerPhone: '9123456789', saleDate: now.subtract(const Duration(hours: 1)), totalAmount: 385.00, gstAmount: 41.22, paymentMethod: 'Cash',
        items: [SaleItem(medicineId: '1', medicineName: 'Paracetamol 500mg', quantity: 3, price: 30.00, batchNo: 'B2024A1', gstPercentage: 12), SaleItem(medicineId: '3', medicineName: 'Cetirizine 10mg', quantity: 2, price: 38.00, batchNo: 'B2024C1', gstPercentage: 12)]),
      Sale(saleId: 2, customerId: '2', customerName: 'Priya Sharma', customerPhone: '9123456790', saleDate: now.subtract(const Duration(hours: 3)), totalAmount: 1260.00, gstAmount: 55.00, paymentMethod: 'UPI',
        items: [SaleItem(medicineId: '5', medicineName: 'Insulin Injection', quantity: 1, price: 1100.00, batchNo: 'B2024I1', gstPercentage: 5)]),
      Sale(saleId: 3, customerId: '5', customerName: 'Walk-in Customer', saleDate: now.subtract(const Duration(hours: 5)), totalAmount: 215.00, gstAmount: 23.04, paymentMethod: 'Cash',
        items: [SaleItem(medicineId: '4', medicineName: 'Cough Syrup', quantity: 1, price: 85.00, batchNo: 'B2024S1', gstPercentage: 12), SaleItem(medicineId: '11', medicineName: 'Dolo 650mg', quantity: 2, price: 28.00, batchNo: 'B2024D1', gstPercentage: 12)]),
      Sale(saleId: 4, customerId: '3', customerName: 'Amit Patel', customerPhone: '9123456791', saleDate: now.subtract(const Duration(days: 1)), totalAmount: 540.00, gstAmount: 57.86, paymentMethod: 'Card',
        items: [SaleItem(medicineId: '8', medicineName: 'Pantoprazole 40mg', quantity: 2, price: 140.00, batchNo: 'B2024P1', gstPercentage: 12), SaleItem(medicineId: '6', medicineName: 'Eye Drops', quantity: 1, price: 160.00, batchNo: 'B2024E1', gstPercentage: 12)]),
    ];
  }

  static List<Purchase> get recentPurchases {
    final now = DateTime.now();
    return [
      Purchase(purchaseId: 1, supplierId: '1', supplierName: 'MedPlus Distributors', purchaseDate: now.subtract(const Duration(days: 2)), totalAmount: 12500.00,
        items: [PurchaseItem(medicineId: '1', medicineName: 'Paracetamol 500mg', batchNo: 'B2024A2', expiryDate: now.add(const Duration(days: 365)), quantity: 500, costPrice: 18.00), PurchaseItem(medicineId: '11', medicineName: 'Dolo 650mg', batchNo: 'B2024D2', expiryDate: now.add(const Duration(days: 300)), quantity: 300, costPrice: 16.00)]),
      Purchase(purchaseId: 2, supplierId: '2', supplierName: 'Apollo Pharma Supply', purchaseDate: now.subtract(const Duration(days: 5)), totalAmount: 8500.00,
        items: [PurchaseItem(medicineId: '5', medicineName: 'Insulin Injection', batchNo: 'B2024I2', expiryDate: now.add(const Duration(days: 180)), quantity: 10, costPrice: 850.00)]),
    ];
  }

  static List<ExpiryTracking> get expiryAlerts {
    final now = DateTime.now();
    return [
      ExpiryTracking(id: 1, medicineId: 9, medicineName: 'Azithromycin 500mg', brand: 'Azithral', batchNo: 'B2023Z1', expiryDate: now.add(const Duration(days: 15)), quantity: 20),
      ExpiryTracking(id: 2, medicineId: 7, medicineName: 'Betadine Ointment', brand: 'Betadine', batchNo: 'B2023B1', expiryDate: now.add(const Duration(days: 45)), quantity: 15),
      ExpiryTracking(id: 3, medicineId: 4, medicineName: 'Cough Syrup', brand: 'Benadryl', batchNo: 'B2023S2', expiryDate: now.subtract(const Duration(days: 10)), quantity: 5),
      ExpiryTracking(id: 4, medicineId: 12, medicineName: 'Volini Spray', brand: 'Volini', batchNo: 'B2023V1', expiryDate: now.add(const Duration(days: 75)), quantity: 8),
    ];
  }

  static DashboardSummary get dashboardSummary {
    final now = DateTime.now();
    return DashboardSummary(
      todaySales: 4850.00, monthSales: 142500.00,
      totalMedicines: medicines.length, lowStockCount: 5,
      expiringCount: 4, todayTransactions: 12,
      weeklySales: List.generate(7, (i) => DailySalesPoint(
        date: now.subtract(Duration(days: 6 - i)),
        amount: [3200.0, 4800.0, 2900.0, 5100.0, 4200.0, 3800.0, 4850.0][i],
      )),
    );
  }
}
