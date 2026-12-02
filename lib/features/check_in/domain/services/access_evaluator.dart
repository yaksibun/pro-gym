import '../../../../core/result/result.dart';
import '../../../../core/time/app_clock.dart';
import '../../../members/domain/entities/member.dart';
import '../../../membership/domain/repositories/plan_repository.dart';
import '../../../membership/domain/repositories/subscription_repository.dart';
import '../../../schedule/domain/repositories/schedule_repository.dart';
import '../../../settings/domain/gym_settings.dart';
import '../entities/access_decision.dart';
import '../repositories/visit_repository.dart';
import 'access_policy.dart';

/// Gathers the facts about one member and asks [AccessPolicy] for a decision.
class AccessEvaluator {
  const AccessEvaluator({
    required this._subscriptions,
    required this._plans,
    required this._visits,
    required this._schedule,
    required this._clock,
    this._settings,
    this._policy = const AccessPolicy(),
  });

  final SubscriptionRepository _subscriptions;
  final PlanRepository _plans;
  final VisitRepository _visits;
  final ScheduleRepository _schedule;
  final AppClock _clock;

  /// `null` = default settings (first visit free).
  final GymSettingsRepository? _settings;
  final AccessPolicy _policy;

  Future<Result<AccessDecision>> evaluate(Member member) async {
    final now = _clock.now();
    final (subscriptions, plans, visitsToday, schedule, recent, settings) = await (
      _subscriptions.forMember(member.id),
      _plans.getAll(),
      _visits.visitsOn(now, memberId: member.id),
      _schedule.get(),
      _visits.recentForMember(member.id, limit: 1),
      _settings?.get() ?? Future.value(const Ok(GymSettings())),
    ).wait;

    for (final result in <Result<Object>>[subscriptions, plans, visitsToday, schedule, recent, settings]) {
      if (result case Err(:final failure)) return Err(failure);
    }

    // Entries already used on subscriptions with an entry limit.
    final planList = plans.valueOrNull!;
    final limited = [
      for (final s in subscriptions.valueOrNull!)
        if (planList.byId(s.planId)?.visitsPerPeriod != null) s.id,
    ];
    final used = limited.isEmpty ? const Ok(<String, int>{}) : await _visits.usedBySubscriptions(limited);
    if (used case Err(:final failure)) return Err(failure);

    return Ok(_policy.evaluate(
      now: now,
      schedule: schedule.valueOrNull!,
      plans: planList,
      subscriptions: subscriptions.valueOrNull!,
      visitsToday: visitsToday.valueOrNull!,
      gender: member.gender,
      usedVisits: used.valueOrNull!,
      hasVisitedBefore: recent.valueOrNull!.isNotEmpty,
      firstVisitFree: settings.valueOrNull!.firstVisitFree,
    ));
  }
}
