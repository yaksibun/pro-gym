import '../../../../core/time/date_x.dart';
import '../../../members/domain/entities/member.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/entities/subscription.dart';
import '../../../membership/domain/repositories/plan_repository.dart';
import '../../../schedule/domain/entities/work_schedule.dart';
import '../entities/access_decision.dart';
import '../entities/visit.dart';

/// The gym's entry rules, as a pure function of the facts.
///
/// No I/O happens here, so every rule is covered by plain unit tests.
class AccessPolicy {
  const AccessPolicy({this.expiringWithinDays = 3, this.expiringWithinVisits = 2});

  /// A subscription with this many days left (or fewer) gets the "expiring" warning.
  final int expiringWithinDays;

  /// A monthly plan with this many entries left after this one (or fewer) too.
  final int expiringWithinVisits;

  AccessDecision evaluate({
    required DateTime now,
    required WorkSchedule schedule,
    required List<Plan> plans,
    required List<Subscription> subscriptions,
    required List<Visit> visitsToday,
    Gender? gender,
    Map<String, int> usedVisits = const {},
    bool hasVisitedBefore = true,
    bool firstVisitFree = false,
  }) {
    final today = now.dateOnly;
    final prices = plans.offerFor(gender);

    // Subscriptions whose dates cover today, with what is left on them.
    final running = [
      for (final s in subscriptions)
        if (s.isActiveOn(today) && plans.byId(s.planId) != null)
          _Running(s, plans.byId(s.planId)!, usedVisits[s.id] ?? 0),
    ];
    final usable = running.where((r) => !r.usedUp && r.plan.allows(today)).toList()
      // Unlimited (VIP) first, then the one with most entries left.
      ..sort((a, b) => (b.left ?? 1 << 30).compareTo(a.left ?? 1 << 30));
    var chosen = usable.firstOrNull;

    // The current period's entries ran out but the next one is already paid:
    // it starts now instead of waiting for the old dates to end.
    if (chosen == null && running.any((r) => r.usedUp)) {
      final queued = [
        for (final s in subscriptions)
          if (s.startDate.isAfter(today) && plans.byId(s.planId) != null)
            _Running(s, plans.byId(s.planId)!, usedVisits[s.id] ?? 0),
      ]..sort((a, b) => a.subscription.startDate.compareTo(b.subscription.startDate));
      chosen = queued.where((r) => !r.usedUp && r.plan.allows(today)).firstOrNull;
    }

    // 1. Opening hours come first: nobody gets in while the gym is closed.
    if (!schedule.isOpenAt(now)) {
      return GymClosed(todayHours: schedule.hoursOn(today), subscription: chosen?.subscription, plan: chosen?.plan);
    }

    // 2. Daily entry limit (subscribers and daily visitors alike).
    final limit = chosen != null ? chosen.plan.visitsPerDay : plans.ofType(PlanType.daily)?.visitsPerDay;
    final counted = visitsToday.where((v) => !v.isRepeat).toList();
    if (limit != null && counted.length >= limit) {
      final first = counted.map((v) => v.at).reduce((a, b) => a.isBefore(b) ? a : b);
      return AlreadyCheckedIn(
        firstVisitAt: first,
        daysLeft: chosen == null ? null : today.daysUntil(subscriptions.coveredUntil(chosen.subscription)),
        plan: chosen?.plan,
      );
    }

    // 3. No usable subscription: say why, and what can be bought.
    if (chosen == null) {
      final usedUp = running.where((r) => r.usedUp).firstOrNull;
      if (usedUp != null) {
        return VisitsUsedUp(
          subscription: usedUp.subscription,
          plan: usedUp.plan,
          coveredUntil: subscriptions.coveredUntil(usedUp.subscription),
          prices: prices,
        );
      }
      final wrongDay = running.firstOrNull;
      if (wrongDay != null) {
        return DayNotAllowed(subscription: wrongDay.subscription, plan: wrongDay.plan, prices: prices);
      }
      final ended = subscriptions.lastEndedBefore(today);
      final endedPlan = ended == null ? null : plans.byId(ended.planId);
      if (ended != null && endedPlan != null) {
        return SubscriptionExpired(endedOn: ended.endDate, plan: endedPlan, prices: prices);
      }
      return DailyPassRequired(prices: prices, firstVisitFree: firstVisitFree && !hasVisitedBefore);
    }

    // 4. Valid subscription: warn when it is about to end.
    final coveredUntil = subscriptions.coveredUntil(chosen.subscription);
    final daysLeft = today.daysUntil(coveredUntil);
    final left = chosen.left;
    final visitsLeft = left == null ? null : left - 1;
    final expiring = daysLeft <= expiringWithinDays || (visitsLeft != null && visitsLeft <= expiringWithinVisits);
    return expiring
        ? SubscriptionExpiring(
            subscription: chosen.subscription,
            plan: chosen.plan,
            daysLeft: daysLeft,
            coveredUntil: coveredUntil,
            visitsLeft: visitsLeft,
            renewalPrice: prices.of(chosen.plan.type),
          )
        : SubscriptionActive(
            subscription: chosen.subscription,
            plan: chosen.plan,
            daysLeft: daysLeft,
            coveredUntil: coveredUntil,
            visitsLeft: visitsLeft,
          );
  }
}

class _Running {
  _Running(this.subscription, this.plan, this.used);

  final Subscription subscription;
  final Plan plan;
  final int used;

  /// Entries left before this one; `null` = unlimited.
  int? get left => plan.visitsPerPeriod == null ? null : plan.visitsPerPeriod! - used;

  bool get usedUp => (left ?? 1) <= 0;
}
