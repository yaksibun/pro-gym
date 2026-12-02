import 'package:equatable/equatable.dart';

import '../../../core/result/result.dart';
import '../../../core/time/app_clock.dart';
import '../../../core/time/date_x.dart';
import '../../check_in/domain/entities/visit.dart';
import '../../check_in/domain/repositories/visit_repository.dart';
import '../../members/domain/entities/member_overview.dart';
import '../../members/domain/repositories/member_directory_repository.dart';
import '../../payments/domain/entities/payment.dart';
import '../../payments/domain/repositories/payment_repository.dart';
import '../../schedule/domain/repositories/schedule_repository.dart';

class DayVisits extends Equatable {
  const DayVisits({required this.day, required this.count, required this.closed});

  final DateTime day;

  /// Entries that day; repeats (stepped out and back) are not counted.
  final int count;
  final bool closed;

  @override
  List<Object?> get props => [day, count, closed];
}

class DashboardData extends Equatable {
  const DashboardData({
    required this.today,
    required this.visitsToday,
    required this.week,
    required this.members,
    required this.paymentsToday,
  });

  final DateTime today;

  /// Newest first, repeats included (they are labelled).
  final List<Visit> visitsToday;

  /// Oldest first, ending today.
  final List<DayVisits> week;
  final List<MemberOverview> members;
  final List<Payment> paymentsToday;

  Iterable<Visit> get _counted => visitsToday.where((v) => !v.isRepeat);
  int get visitsTotal => _counted.length;
  /// Monthly and VIP entries.
  int get visitsVip => _counted.where((v) => v.kind.isSubscription).length;

  /// Paid days and free first visits.
  int get visitsDaily => _counted.where((v) => !v.kind.isSubscription).length;

  bool _hasVip(MemberOverview m) {
    final kind = m.statusOn(today).kind;
    return kind == MemberStatusKind.vipActive || kind == MemberStatusKind.vipExpiring;
  }

  int get activeVip => members.where(_hasVip).length;

  /// VIP ending within 3 days, soonest first.
  List<MemberOverview> get expiring => members
      .where((m) => m.statusOn(today).kind == MemberStatusKind.vipExpiring)
      .toList()
    ..sort((a, b) => a.vipUntil!.compareTo(b.vipUntil!));

  int get revenueToday => paymentsToday.fold(0, (sum, p) => sum + p.amount);
  int get revenueDaily =>
      paymentsToday.where((p) => p.purpose == PaymentPurpose.dailyPass).fold(0, (sum, p) => sum + p.amount);
  int get revenueVip => revenueToday - revenueDaily;

  @override
  List<Object?> get props => [today, visitsToday, week, members, paymentsToday];
}

/// Everything the owner's dashboard shows, in one round of queries.
class GetDashboard {
  const GetDashboard({
    required this._visits,
    required this._payments,
    required this._members,
    required this._schedule,
    required this._clock,
  });

  final VisitRepository _visits;
  final PaymentRepository _payments;
  final MemberDirectoryRepository _members;
  final ScheduleRepository _schedule;
  final AppClock _clock;

  static const days = 7;

  Future<Result<DashboardData>> call() async {
    final now = _clock.now();
    final today = now.dateOnly;
    final firstDay = today.addDays(-(days - 1));
    final (visits, payments, members, schedule) = await (
      _visits.since(firstDay),
      _payments.since(today),
      _members.list(),
      _schedule.get(),
    ).wait;
    for (final result in <Result<Object>>[visits, payments, members, schedule]) {
      if (result case Err(:final failure)) return Err(failure);
    }

    final allVisits = visits.valueOrNull!;
    final week = [
      for (var i = 0; i < days; i++)
        DayVisits(
          day: firstDay.addDays(i),
          count: allVisits.where((v) => !v.isRepeat && v.at.isSameDay(firstDay.addDays(i))).length,
          closed: schedule.valueOrNull!.hoursOn(firstDay.addDays(i)) == null,
        ),
    ];
    return Ok(DashboardData(
      today: today,
      visitsToday: allVisits.where((v) => v.at.isSameDay(today)).toList()..sort((a, b) => b.at.compareTo(a.at)),
      week: week,
      members: members.valueOrNull!,
      paymentsToday: payments.valueOrNull!,
    ));
  }
}
