import 'package:equatable/equatable.dart';

import '../../../../core/time/date_x.dart';

/// A paid VIP period. Both dates are calendar days and inclusive.
class Subscription extends Equatable {
  const Subscription({
    required this.id,
    required this.memberId,
    required this.planId,
    required this.startDate,
    required this.endDate,
  });

  final String id;
  final String memberId;
  final String planId;
  final DateTime startDate;
  final DateTime endDate;

  bool isActiveOn(DateTime day) {
    final d = day.dateOnly;
    return !d.isBefore(startDate) && !d.isAfter(endDate);
  }

  bool hasEndedBy(DateTime day) => day.dateOnly.isAfter(endDate);

  int get totalDays => startDate.daysUntil(endDate) + 1;

  /// Days already used, counting [day] itself.
  int daysUsed(DateTime day) => (startDate.daysUntil(day) + 1).clamp(0, totalDays);

  @override
  List<Object?> get props => [id, memberId, planId, startDate, endDate];
}

extension SubscriptionListX on List<Subscription> {
  /// The subscription covering [day], if any.
  Subscription? activeOn(DateTime day) {
    for (final s in this) {
      if (s.isActiveOn(day)) return s;
    }
    return null;
  }

  /// The most recent subscription that ended before [day].
  Subscription? lastEndedBefore(DateTime day) {
    Subscription? latest;
    for (final s in this) {
      if (s.hasEndedBy(day) && (latest == null || s.endDate.isAfter(latest.endDate))) {
        latest = s;
      }
    }
    return latest;
  }

  /// Last day of [from] after following renewals that start right after it.
  DateTime coveredUntil(Subscription from) {
    var end = from.endDate;
    var extended = true;
    while (extended) {
      extended = false;
      for (final s in this) {
        if (s.startDate.isSameDay(end.addDays(1))) {
          end = s.endDate;
          extended = true;
        }
      }
    }
    return end;
  }
}
