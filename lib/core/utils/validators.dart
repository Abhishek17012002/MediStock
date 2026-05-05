/// Form validation utilities for MediStock
class Validators {
  Validators._();

  /// Required field validator
  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Email validator
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Phone number validator (Indian 10-digit)
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final phoneRegex = RegExp(r'^[6-9]\d{9}$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  /// Required phone validator
  static String? phoneRequired(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    return phone(value);
  }

  /// Password validator
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  /// Numeric validator
  static String? numeric(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    if (double.tryParse(value.trim()) == null) {
      return '$fieldName must be a number';
    }
    return null;
  }

  /// Positive number validator
  static String? positiveNumber(String? value, [String fieldName = 'Value']) {
    final numError = numeric(value, fieldName);
    if (numError != null) return numError;
    if (double.parse(value!.trim()) <= 0) {
      return '$fieldName must be greater than 0';
    }
    return null;
  }

  /// Integer validator
  static String? integer(String? value, [String fieldName = 'Quantity']) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    if (int.tryParse(value.trim()) == null) {
      return '$fieldName must be a whole number';
    }
    return null;
  }

  /// Positive integer validator
  static String? positiveInteger(String? value, [String fieldName = 'Quantity']) {
    final intError = integer(value, fieldName);
    if (intError != null) return intError;
    if (int.parse(value!.trim()) <= 0) {
      return '$fieldName must be greater than 0';
    }
    return null;
  }

  /// GST number validator (15-character Indian GST)
  static String? gstNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final gstRegex = RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$');
    if (!gstRegex.hasMatch(value.trim().toUpperCase())) {
      return 'Enter a valid GST number';
    }
    return null;
  }

  /// Batch number validator
  static String? batchNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Batch number is required';
    if (value.trim().length < 2) return 'Batch number is too short';
    return null;
  }

  /// Max length validator
  static String? maxLength(String? value, int max, [String fieldName = 'This field']) {
    if (value != null && value.length > max) {
      return '$fieldName must not exceed $max characters';
    }
    return null;
  }

  /// Price comparison validator (selling price >= cost price)
  static String? sellingPriceValid(String? sellingPrice, String? costPrice) {
    if (sellingPrice == null || costPrice == null) return null;
    final sp = double.tryParse(sellingPrice);
    final cp = double.tryParse(costPrice);
    if (sp != null && cp != null && sp < cp) {
      return 'Selling price should not be less than cost price';
    }
    return null;
  }
}
