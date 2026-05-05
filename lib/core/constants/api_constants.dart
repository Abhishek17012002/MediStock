/// API endpoint constants for MediStock backend
class ApiConstants {
  ApiConstants._();

  // Base URL - change this to your backend URL
  static const String baseUrl = 'http://localhost:8080/api';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';

  // Medicine endpoints
  static const String medicines = '/medicines';
  static const String categories = '/categories';

  // Inventory endpoints
  static const String inventory = '/inventory';

  // Sales endpoints
  static const String sales = '/sales';
  static const String saleItems = '/sale-items';

  // Purchase endpoints
  static const String purchases = '/purchases';
  static const String purchaseItems = '/purchase-items';

  // People endpoints
  static const String customers = '/customers';
  static const String suppliers = '/suppliers';
  static const String staff = '/staff';
  static const String owners = '/owners';

  // Reports endpoints
  static const String reports = '/reports';
  static const String dailyReport = '/reports/daily';
  static const String monthlyReport = '/reports/monthly';

  // Expiry endpoints
  static const String expiryTracking = '/expiry-tracking';

  // Dashboard endpoints
  static const String dashboard = '/dashboard';
  static const String dashboardSummary = '/dashboard/summary';
  static const String lowStockAlerts = '/dashboard/low-stock';
  static const String expiryAlerts = '/dashboard/expiry-alerts';

  // Timeout durations
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000;
}
