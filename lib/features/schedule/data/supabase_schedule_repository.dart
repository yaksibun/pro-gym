import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../domain/entities/work_schedule.dart';
import '../domain/repositories/schedule_repository.dart';

OpeningHours? hoursFromRow(Map<String, dynamic> row) {
  final opens = DbTime.decode(row['opens']);
  final closes = DbTime.decode(row['closes']);
  if (opens == null || closes == null) return null;
  return OpeningHours(opens: opens, closes: closes);
}

WorkSchedule scheduleFromRows(List<Map<String, dynamic>> week, List<Map<String, dynamic>> special) =>
    WorkSchedule(
      weekly: {for (final row in week) row['weekday'] as int: hoursFromRow(row)},
      specialDays: [
        for (final row in special)
          SpecialDay(date: DbDate.decode(row['date']), hours: hoursFromRow(row), note: row['note'] as String?),
      ],
    );

class SupabaseScheduleRepository implements ScheduleRepository {
  const SupabaseScheduleRepository(this._db);

  final SupabaseClient _db;

  @override
  Future<Result<WorkSchedule>> get() => guard(() async {
        final (week, special) = await (
          _db.from('schedule_week').select('weekday, opens, closes'),
          _db.from('special_days').select('date, opens, closes, note').order('date'),
        ).wait;
        return scheduleFromRows(week, special);
      });

  @override
  Future<Result<void>> saveWeek(Map<int, OpeningHours?> weekly) => guard(() => _db.from('schedule_week').upsert([
        for (final MapEntry(key: day, value: hours) in weekly.entries)
          {'weekday': day, 'opens': DbTime.encode(hours?.opens), 'closes': DbTime.encode(hours?.closes)},
      ]));

  @override
  Future<Result<void>> saveSpecialDay(SpecialDay day) => guard(() => _db.from('special_days').upsert({
        'date': DbDate.encode(day.date),
        'opens': DbTime.encode(day.hours?.opens),
        'closes': DbTime.encode(day.hours?.closes),
        'note': day.note,
      }));

  @override
  Future<Result<void>> removeSpecialDay(DateTime date) =>
      guard(() => _db.from('special_days').delete().eq('date', DbDate.encode(date)));
}
