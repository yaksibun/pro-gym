import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../entities/work_schedule.dart';
import '../repositories/schedule_repository.dart';

class GetSchedule {
  const GetSchedule(this._schedule);

  final ScheduleRepository _schedule;

  Future<Result<WorkSchedule>> call() => _schedule.get();
}

bool _validHours(OpeningHours? hours) => hours == null || hours.closes > hours.opens;

class SaveWeeklySchedule {
  const SaveWeeklySchedule(this._schedule);

  final ScheduleRepository _schedule;

  static ValidationReason? validate(Map<int, OpeningHours?> weekly) =>
      weekly.values.every(_validHours) ? null : ValidationReason.hoursInvalid;

  Future<Result<void>> call(Map<int, OpeningHours?> weekly) async {
    final problem = validate(weekly);
    if (problem != null) return Err(ValidationFailure(problem));
    return _schedule.saveWeek({for (var d = 1; d <= 7; d++) d: weekly[d]});
  }
}

class SaveSpecialDay {
  const SaveSpecialDay(this._schedule);

  final ScheduleRepository _schedule;

  Future<Result<void>> call(SpecialDay day) async {
    if (!_validHours(day.hours)) return const Err(ValidationFailure(ValidationReason.hoursInvalid));
    return _schedule.saveSpecialDay(day);
  }
}

class RemoveSpecialDay {
  const RemoveSpecialDay(this._schedule);

  final ScheduleRepository _schedule;

  Future<Result<void>> call(DateTime date) => _schedule.removeSpecialDay(date);
}
