/// Timezone-safe date utility functions for streak and session tracking.
///
/// All date comparisons should use these utilities to ensure consistent
/// behavior across timezone changes and edge cases.
class AppDateUtils {
  AppDateUtils._();

  /// Normalize any DateTime to midnight in local timezone.
  /// This strips the time component for date-only comparisons.
  static DateTime normalizeToMidnight(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day);
  }

  /// Check if two dates are the same calendar day.
  /// Handles timezone differences by normalizing both dates.
  static bool isSameDay(DateTime a, DateTime b) {
    return normalizeToMidnight(a) == normalizeToMidnight(b);
  }

  /// Get the difference in calendar days between two dates.
  /// Positive result means [to] is after [from].
  ///
  /// Examples:
  /// - Same day: returns 0
  /// - Next day: returns 1
  /// - Previous day: returns -1
  static int daysBetween(DateTime from, DateTime to) {
    // Use UTC to avoid DST issues where midnight-to-midnight can be
    // 23 or 25 hours, causing inDays to return wrong values.
    final fromNorm = DateTime.utc(from.year, from.month, from.day);
    final toNorm = DateTime.utc(to.year, to.month, to.day);
    return toNorm.difference(fromNorm).inDays;
  }

  /// Check if [date] is today.
  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

}
