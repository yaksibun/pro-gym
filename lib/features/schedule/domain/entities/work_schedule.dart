import 'package:equatable/equatable.dart';

import '../../../../core/time/date_x.dart';

/// Opening hours within one day, as offsets from midnight.
class OpeningHours extends Equatable {
  const OpeningHours({required this.opens, required this.closes});

  final Duration opens;
  final Duration closes;

  bool contains(DateTime moment) {
    final t = moment.timeOfDay;
    return t >= opens && t < closes;
  }

  @override
  List<Object?> get props => [opens, closes];
}

/// A holiday or short day that overrides the weekly schedule.
class SpecialDay extends Equatable {
  const SpecialDay({required this.date, this.hours, this.note});

  final DateTime date;

  /// `null` means the gym is closed that day.
  final OpeningHours? hours;
  final String? note;

  @override
  List<Object?> get props => [date, hours, note];
}

class WorkSchedule extends Equatable {
  const WorkSchedule({required this.weekly, this.specialDays = const []});

  /// [DateTime.monday] .. [DateTime.sunday] → hours; missing or `null` = closed.
  final Map<int, OpeningHours?> weekly;
  final List<SpecialDay> specialDays;

  OpeningHours? hoursOn(DateTime day) {
    for (final s in specialDays) {
      if (s.date.isSameDay(day)) return s.hours;
    }
    return weekly[day.weekday];
  }

  bool isOpenAt(DateTime moment) => hoursOn(moment)?.contains(moment) ?? false;

  @override
  List<Object?> get props => [weekly, specialDays];
}
