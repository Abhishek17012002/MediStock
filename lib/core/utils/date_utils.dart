import 'package:intl/intl.dart';

/// Date formatting and expiry calculation utilities
class AppDateUtils {
  AppDateUtils._();

  static final _displayFormat = DateFormat('dd MMM yyyy');
  static final _apiFormat = DateFormat('yyyy-MM-dd');
  static final _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final _timeFormat = DateFormat('hh:mm a');
  static final _monthYearFormat = DateFormat('MMM yyyy');
  static final _dayFormat = DateFormat('dd');
  static final _monthFormat = DateFormat('MMM');

  /// Format date for display: "29 Apr 2026"
  static String formatDisplay(DateTime date) => _displayFormat.format(date);

  /// Format for API: "2026-04-29"
  static String formatApi(DateTime date) => _apiFormat.format(date);

  /// Format date+time: "29 Apr 2026, 10:30 PM"
  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);

  /// Format time only: "10:30 PM"
  static String formatTime(DateTime date) => _timeFormat.format(date);

  /// Format month+year: "Apr 2026"
  static String formatMonthYear(DateTime date) => _monthYearFormat.format(date);

  /// Get day number: "29"
  static String dayNumber(DateTime date) => _dayFormat.format(date);

  /// Get month name: "Apr"
  static String monthName(DateTime date) => _monthFormat.format(date);

  /// Parse API date string
  static DateTime? parseApi(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      return _apiFormat.parse(dateStr);
    } catch (_) {
      return DateTime.tryParse(dateStr);
    }
  }

  /// Days until expiry (negative = expired)
  static int daysUntilExpiry(DateTime expiryDate) {
    return expiryDate.difference(DateTime.now()).inDays;
  }

  /// Check if expired
  static bool isExpired(DateTime expiryDate) {
    return expiryDate.isBefore(DateTime.now());
  }

  /// Check if expiring within given days
  static bool isExpiringSoon(DateTime expiryDate, {int withinDays = 90}) {
    final daysLeft = daysUntilExpiry(expiryDate);
    return daysLeft >= 0 && daysLeft <= withinDays;
  }

  /// Get expiry status text
  static String expiryStatusText(DateTime expiryDate) {
    final days = daysUntilExpiry(expiryDate);
    if (days < 0) return 'Expired ${-days} days ago';
    if (days == 0) return 'Expires today';
    if (days == 1) return 'Expires tomorrow';
    if (days <= 30) return 'Expires in $days days';
    if (days <= 90) return 'Expires in ${(days / 30).ceil()} months';
    return 'Valid until ${formatDisplay(expiryDate)}';
  }

  /// Get relative time text: "2 hours ago", "Yesterday"
  static String relativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return formatDisplay(dateTime);
  }

  /// Get today's date range (start of day to end of day)
  static (DateTime, DateTime) todayRange() {
    final now = DateTime.now();
    return (
      DateTime(now.year, now.month, now.day),
      DateTime(now.year, now.month, now.day, 23, 59, 59),
    );
  }

  /// Get this month's date range
  static (DateTime, DateTime) thisMonthRange() {
    final now = DateTime.now();
    return (
      DateTime(now.year, now.month, 1),
      DateTime(now.year, now.month + 1, 0, 23, 59, 59),
    );
  }
}
