import 'package:intl/intl.dart';

/// Human-friendly date labels. [now] is injectable for tests.
abstract final class DateLabels {
  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Sticky header label: "Today", "Yesterday", "Monday", "Mon, Dec 8",
  /// or "Dec 8, 2024" for other years.
  static String dayHeader(DateTime date, {DateTime? now}) {
    final today = _day(now ?? DateTime.now());
    final day = _day(date.toLocal());
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff > 1 && diff < 7) return DateFormat.EEEE().format(day);
    if (day.year == today.year) return DateFormat('EEE, MMM d').format(day);
    return DateFormat.yMMMd().format(day);
  }

  /// Time of day, e.g. "14:05" or "2:05 PM" depending on locale.
  static String time(DateTime date) => DateFormat.jm().format(date.toLocal());

  /// Compact relative label for list rows: "now", "5m", "3h", "Tue", "Dec 8".
  static String relative(DateTime date, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final local = date.toLocal();
    final diff = n.difference(local);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (isSameDay(n, local)) return '${diff.inHours}h';
    if (diff.inDays < 7) return DateFormat.E().format(local);
    if (local.year == n.year) return DateFormat.MMMd().format(local);
    return DateFormat.yMMMd().format(local);
  }
}
