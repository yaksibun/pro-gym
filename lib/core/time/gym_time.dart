/// The gym's wall clock: Tashkent time.
///
/// Devices are often set to another time zone (a Wi-Fi tablet that never
/// picked up its zone, a laptop browser abroad). If "now" came from the
/// device's zone, a check-in could land on the wrong day or be refused as
/// "gym closed". So every time the app reasons about is Tashkent wall time,
/// whatever the device says.
///
/// Uzbekistan is UTC+5 all year (no daylight saving), so a fixed offset is
/// exact. Wall times are plain (non-UTC) [DateTime]s; convert them with
/// [toInstant] before sending them to the database, and convert timestamps
/// read from it with [fromInstant].
abstract final class GymTime {
  static const offset = Duration(hours: 5);

  static DateTime now() => fromInstant(DateTime.now());

  /// Gym wall time of an instant (a UTC or device-local [DateTime]).
  static DateTime fromInstant(DateTime instant) {
    final t = instant.toUtc().add(offset);
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second, t.millisecond, t.microsecond);
  }

  /// The UTC instant of a gym wall time.
  static DateTime toInstant(DateTime wall) => DateTime.utc(
        wall.year,
        wall.month,
        wall.day,
        wall.hour,
        wall.minute,
        wall.second,
        wall.millisecond,
        wall.microsecond,
      ).subtract(offset);

  /// A timestamp column ("2026-12-01T09:30:00+00:00") as gym wall time.
  static DateTime parse(String timestamp) => fromInstant(DateTime.parse(timestamp));

  /// A gym wall time as an ISO-8601 UTC string for a timestamp column.
  static String encode(DateTime wall) => toInstant(wall).toIso8601String();
}
