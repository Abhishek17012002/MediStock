import 'package:intl/intl.dart';

/// Currency formatting utilities for INR (₹)
class CurrencyUtils {
  CurrencyUtils._();

  static final _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final _inrCompact = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 1,
  );

  /// Format amount as ₹1,234.56
  static String format(double amount) {
    return _inrFormat.format(amount);
  }

  /// Format as compact: ₹1.2K, ₹10L, etc.
  static String formatCompact(double amount) {
    return _inrCompact.format(amount);
  }

  /// Format without decimals: ₹1,235
  static String formatWhole(double amount) {
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    ).format(amount);
  }

  /// Calculate GST amount
  static double calculateGst(double amount, double gstPercentage) {
    return (amount * gstPercentage) / 100;
  }

  /// Calculate total with GST
  static double calculateTotalWithGst(double amount, double gstPercentage) {
    return amount + calculateGst(amount, gstPercentage);
  }

  /// Calculate profit margin percentage
  static double calculateMargin(double costPrice, double sellingPrice) {
    if (costPrice <= 0) return 0;
    return ((sellingPrice - costPrice) / costPrice) * 100;
  }
}
