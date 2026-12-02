extension DateOnlyX on DateTime {
  /// The same calendar day at 00:00 local time.
  DateTime get dateOnly => DateTime(year, month, day);

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Whole calendar days from this date to [other] (negative if earlier).
  /// Computed in UTC so daylight-saving shifts never skew the result.
  int daysUntil(DateTime other) => DateTime.utc(other.year, other.month, other.day)
      .difference(DateTime.utc(year, month, day))
      .inDays;

  DateTime addDays(int days) => DateTime(year, month, day + days);

  /// Time of day as a duration since midnight.
  Duration get timeOfDay => Duration(hours: hour, minutes: minute);
}
