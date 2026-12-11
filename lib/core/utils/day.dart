/// Calendar-day helpers (local time, no time-of-day).
class Day {
  Day._();

  static DateTime only(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Adds whole calendar days (safe across daylight-saving changes).
  static DateTime add(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  /// 'yyyy-mm-dd'
  static String key(DateTime d) {
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  static DateTime? parse(String? key) {
    if (key == null) return null;
    final p = key.split('-');
    if (p.length != 3) return null;
    final y = int.tryParse(p[0]),
        m = int.tryParse(p[1]),
        d = int.tryParse(p[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// Whole days from [a] to [b] (calendar days, may be negative).
  static int between(DateTime a, DateTime b) => DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

  /// Number from the date, e.g. 20261212 (a stable seed per day).
  static int seed(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static String weekday(DateTime d) => _weekdays[d.weekday - 1];
}
