import 'package:intl/intl.dart';

/// Display formatting shared by every feature.
abstract final class Formatters {
  static final _grouped = NumberFormat('#,##0', 'en');

  /// 350000 → "350 000" (narrow no-break spaces keep the number on one line).
  static String money(int amount) => _grouped.format(amount).replaceAll(',', ' ');

  /// "998901234567" → "+998 90 123 45 67". Unknown shapes are returned as-is.
  static String phone(String digits) {
    final d = digits.replaceAll(RegExp(r'\D'), '');
    if (d.length != 12 || !d.startsWith('998')) return digits;
    return '+998 ${d.substring(3, 5)} ${d.substring(5, 8)} '
        '${d.substring(8, 10)} ${d.substring(10, 12)}';
  }

  static String time(DateTime t) => DateFormat('HH:mm').format(t);

  /// "1-dekabr" in Uzbek, "1 декабря" in Russian.
  static String dayMonth(DateTime d, String languageCode) =>
      DateFormat(languageCode == 'ru' ? 'd MMMM' : 'd-MMMM', languageCode).format(d);

  /// "Seshanba, 1-dekabr" / "вторник, 1 декабря".
  static String weekdayDayMonth(DateTime d, String languageCode) {
    final weekday = DateFormat('EEEE', languageCode).format(d);
    final capitalized = weekday.isEmpty ? weekday : weekday[0].toUpperCase() + weekday.substring(1);
    return '$capitalized, ${dayMonth(d, languageCode)}';
  }

  /// 1 → "Dushanba" / "Понедельник" ([short]: "Dush" / "пн").
  static String weekday(int weekday, String languageCode, {bool short = false}) {
    // 1 January 2024 was a Monday.
    final name = DateFormat(short ? 'EEE' : 'EEEE', languageCode).format(DateTime(2024, 1, weekday));
    return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
  }

  /// Duration since midnight → "07:00".
  static String clock(Duration sinceMidnight) {
    final h = sinceMidnight.inHours.toString().padLeft(2, '0');
    final m = (sinceMidnight.inMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}
