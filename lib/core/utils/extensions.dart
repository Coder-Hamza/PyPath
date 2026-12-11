import 'day.dart';

/// Calendar helpers on [DateTime] (thin wrappers around [Day]).
extension DateTimeX on DateTime {
  /// The same date at midnight.
  DateTime get dateOnly => Day.only(this);

  /// 'yyyy-mm-dd' (the key used for study days and challenges).
  String get dayKey => Day.key(this);

  /// Adds whole calendar days (safe across daylight-saving changes).
  DateTime addDays(int days) => Day.add(this, days);

  /// Whole calendar days from this date to [other] (may be negative).
  int daysUntil(DateTime other) => Day.between(this, other);

  /// e.g. 20261212: a stable number per day.
  int get daySeed => Day.seed(this);

  /// 'Mon' … 'Sun'.
  String get weekdayShort => Day.weekday(this);

  bool isSameDay(DateTime other) => Day.between(this, other) == 0;
}

/// Small text helpers.
extension StringX on String {
  /// True when empty or only whitespace.
  bool get isBlank => trim().isEmpty;

  /// First letter upper-case: 'python' → 'Python'.
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Cuts to [max] characters, ending with '…' when shortened.
  String ellipsize(int max) =>
      length <= max ? this : '${substring(0, max > 1 ? max - 1 : 0)}…';

  /// Parses a 'yyyy-mm-dd' day key (null if invalid).
  DateTime? toDay() => Day.parse(this);
}
