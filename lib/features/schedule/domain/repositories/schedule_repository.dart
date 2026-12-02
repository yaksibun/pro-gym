import '../../../../core/result/result.dart';
import '../entities/work_schedule.dart';

abstract interface class ScheduleRepository {
  Future<Result<WorkSchedule>> get();

  /// Replaces the weekly hours; a `null` day is closed.
  Future<Result<void>> saveWeek(Map<int, OpeningHours?> weekly);

  /// Adds or replaces the special day on that date.
  Future<Result<void>> saveSpecialDay(SpecialDay day);

  Future<Result<void>> removeSpecialDay(DateTime date);
}
