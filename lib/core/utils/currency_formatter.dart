import 'package:intl/intl.dart';

/// Currency formatting utilities for Indian Rupee (₹).
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inrDecimalFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _compactFormat = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  /// Format: ₹50 (no decimals)
  static String format(num amount) => _inrFormat.format(amount);

  /// Format: ₹50.00 (with decimals)
  static String formatDecimal(num amount) => _inrDecimalFormat.format(amount);

  /// Format: ₹1.2K, ₹1.5L (compact)
  static String formatCompact(num amount) => _compactFormat.format(amount);

  /// Converts rupees to paise for Razorpay (₹50 → 5000).
  static int toPaise(num rupees) => (rupees * 100).round();

  /// Converts paise to rupees for display (5000 → ₹50).
  static double toRupees(int paise) => paise / 100;

  /// Formats paise amount as rupee string (5000 → "₹50").
  static String formatPaise(int paise) => format(toRupees(paise));

  /// Formats rate with per-unit suffix: "₹50/hr"
  static String formatRate(num amount, String suffix) {
    return '${format(amount)}$suffix';
  }

  /// Formats hourly rate: "₹50/hr"
  static String formatHourly(num amount) => formatRate(amount, '/hr');

  /// Formats daily rate: "₹500/day"
  static String formatDaily(num amount) => formatRate(amount, '/day');

  /// Formats monthly rate: "₹8,000/mo"
  static String formatMonthly(num amount) => formatRate(amount, '/mo');
}
