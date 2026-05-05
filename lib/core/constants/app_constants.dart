/// App-wide constants for MediStock
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'MediStock';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Smart Medical Store Management';

  // User roles
  static const String roleOwner = 'OWNER';
  static const String roleAdmin = 'Admin';
  static const String roleCashier = 'Cashier';
  static const String roleManager = 'Manager';
  static const String roleStaff = 'STAFF';

  // Payment methods
  static const String paymentCash = 'Cash';
  static const String paymentUPI = 'UPI';
  static const String paymentCard = 'Card';

  static const List<String> paymentMethods = [
    paymentCash,
    paymentUPI,
    paymentCard,
  ];

  // Staff roles
  static const List<String> staffRoles = [
    roleAdmin,
    roleCashier,
    roleManager,
  ];

  // Medicine categories
  static const List<String> defaultCategories = [
    'Tablets',
    'Capsules',
    'Syrups',
    'Injections',
    'Drops',
    'Ointments',
    'Creams',
    'Powders',
    'Inhalers',
    'Surgical',
    'Ayurvedic',
    'OTC',
    'Supplements',
    'Others',
  ];

  // GST rates commonly used in pharma
  static const List<double> gstRates = [0, 5, 12, 18, 28];
  static const double defaultGstRate = 12.0;

  // Stock thresholds
  static const int lowStockThreshold = 20;
  static const int criticalStockThreshold = 5;

  // Expiry alert thresholds (in days)
  static const int expiryWarningDays = 90;
  static const int expiryCriticalDays = 30;
  static const int expiryExpiredDays = 0;

  // Pagination
  static const int defaultPageSize = 20;

  // Search debounce duration (ms)
  static const int searchDebounceDuration = 400;

  // Currency
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';

  // Date formats
  static const String dateFormatDisplay = 'dd MMM yyyy';
  static const String dateFormatApi = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'dd MMM yyyy, hh:mm a';

  // SharedPreferences keys
  static const String prefKeyToken = 'auth_token';
  static const String prefKeyRefreshToken = 'refresh_token';
  static const String prefKeyUserId = 'user_id';
  static const String prefKeyUserRole = 'user_role';
  static const String prefKeyUserName = 'user_name';
  static const String prefKeyShopName = 'shop_name';
  static const String prefKeyDarkMode = 'dark_mode';
  static const String prefKeyIsLoggedIn = 'is_logged_in';
}
