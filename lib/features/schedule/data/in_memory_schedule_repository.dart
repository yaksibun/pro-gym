import '../../../core/result/result.dart';
import '../../../core/time/date_x.dart';
import '../domain/entities/work_schedule.dart';
import '../domain/repositories/schedule_repository.dart';

class InMemoryScheduleRepository implements ScheduleRepository {
  InMemoryScheduleRepository(this._schedule);

  WorkSchedule _schedule;

  @override
  Future<Result<WorkSchedule>> get() async => Ok(_schedule);

  @override
  Future<Result<void>> saveWeek(Map<int, OpeningHours?> weekly) async {
    _schedule = WorkSchedule(weekly: Map.of(weekly), specialDays: _schedule.specialDays);
    return const Ok(null);
  }

  @override
  Future<Result<void>> saveSpecialDay(SpecialDay day) async {
    final others = _schedule.specialDays.where((d) => !d.date.isSameDay(day.date));
    _schedule = WorkSchedule(
      weekly: _schedule.weekly,
      specialDays: [...others, day]..sort((a, b) => a.date.compareTo(b.date)),
    );
    return const Ok(null);
  }

  @override
  Future<Result<void>> removeSpecialDay(DateTime date) async {
    _schedule = WorkSchedule(
      weekly: _schedule.weekly,
      specialDays: _schedule.specialDays.where((d) => !d.date.isSameDay(date)).toList(),
    );
    return const Ok(null);
  }
}
