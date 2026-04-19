import 'package:intl/intl.dart';

/// Date and time formatting utilities for ParkEase.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _timeFormat = DateFormat('hh:mm a');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _shortDateFormat = DateFormat('dd/MM/yy');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _dayFormat = DateFormat('EEEE');
  static final DateFormat _shortDayFormat = DateFormat('EEE');

  /// Format: 11 Apr 2026
  static String formatDate(DateTime date) => _dateFormat.format(date);

  /// Format: 02:30 PM
  static String formatTime(DateTime date) => _timeFormat.format(date);

  /// Format: 11 Apr 2026, 02:30 PM
  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);

  /// Format: 11/04/26
  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);

  /// Format: April 2026
  static String formatMonthYear(DateTime date) => _monthYearFormat.format(date);

  /// Format: Friday
  static String formatDay(DateTime date) => _dayFormat.format(date);

  /// Format: Fri
  static String formatShortDay(DateTime date) => _shortDayFormat.format(date);

  /// Returns relative time string like "2 hours ago", "Just now", etc.
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    return formatDate(date);
  }

  /// Formats duration in minutes to a readable string.
  /// e.g., 90 → "1h 30m", 60 → "1h", 30 → "30m"
  static String formatDuration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  /// Formats duration between two dates.
  static String formatDurationBetween(DateTime start, DateTime end) {
    final diff = end.difference(start);
    return formatDuration(diff.inMinutes);
  }
}
