import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/time/app_clock.dart';
import '../../../../core/time/date_x.dart';
import '../../../check_in/domain/repositories/visit_repository.dart';
import '../../../members/domain/repositories/member_repository.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../../payments/domain/repositories/payment_repository.dart';
import '../entities/plan.dart';
import '../entities/subscription.dart';
import '../repositories/plan_repository.dart';
import '../repositories/subscription_repository.dart';

class SubscriptionSale extends Equatable {
  const SubscriptionSale({
    required this.subscription,
    required this.plan,
    required this.payment,
    required this.coveredUntil,
    required this.daysLeft,
  });

  final Subscription subscription;
  final Plan plan;
  final Payment payment;
  final DateTime coveredUntil;
  final int daysLeft;

  @override
  List<Object?> get props => [subscription, plan, payment, coveredUntil, daysLeft];
}

/// Sells a monthly or VIP subscription at the member's (gender's) price.
///
/// The plan may change from one period to the next (a monthly month, then a
/// VIP month). While the member still has a usable subscription, the new one
/// is queued: it starts the day after the current one ends, so buying early
/// never loses days. With nothing usable today (ended, or a monthly plan's
/// entries used up) it starts today.
class SellSubscription {
  const SellSubscription({
    required this._members,
    required this._subscriptions,
    required this._plans,
    required this._payments,
    required this._visits,
    required this._clock,
  });

  final MemberRepository _members;
  final SubscriptionRepository _subscriptions;
  final PlanRepository _plans;
  final PaymentRepository _payments;
  final VisitRepository _visits;
  final AppClock _clock;

  Future<Result<SubscriptionSale>> call({
    required String memberId,
    required PlanType type,
    required PaymentMethod paymentMethod,
  }) async {
    if (type == PlanType.daily) return const Err(UnexpectedFailure('Daily is not a subscription'));
    final (member, plans, existing) =
        await (_members.getById(memberId), _plans.getAll(), _subscriptions.forMember(memberId)).wait;
    if (member case Err(:final failure)) return Err(failure);
    if (plans case Err(:final failure)) return Err(failure);
    if (existing case Err(:final failure)) return Err(failure);

    final planList = plans.valueOrNull!;
    final plan = planList.ofType(type);
    final duration = plan?.durationDays;
    if (plan == null || duration == null) return Err(UnexpectedFailure('No $type plan configured'));

    final history = existing.valueOrNull!;
    final now = _clock.now();
    final today = now.dateOnly;
    final sameKind = history.where((s) => planList.byId(s.planId)?.type == type).toList();

    // Subscriptions the member can still use today.
    final limited = [
      for (final s in history)
        if (planList.byId(s.planId)?.visitsPerPeriod != null) s.id,
    ];
    final used = limited.isEmpty ? const Ok(<String, int>{}) : await _visits.usedBySubscriptions(limited);
    if (used case Err(:final failure)) return Err(failure);
    final usable = history.where((s) {
      final p = planList.byId(s.planId);
      if (p == null || !s.isActiveOn(today) || !p.allows(today)) return false;
      final limit = p.visitsPerPeriod;
      return limit == null || (used.valueOrNull![s.id] ?? 0) < limit;
    }).toList();

    // Queue after the latest day already paid for, whatever its plan.
    final running = usable.isEmpty
        ? null
        : usable.reduce((a, b) => history.coveredUntil(a).isAfter(history.coveredUntil(b)) ? a : b);
    final start = running == null ? today : history.coveredUntil(running).addDays(1);

    final created = await _subscriptions.create(
      memberId: memberId,
      planId: plan.id,
      startDate: start,
      endDate: start.addDays(duration - 1),
    );
    return created.flatMap((subscription) async {
      final renewal = sameKind.isNotEmpty;
      final payment = await _payments.add(
        amount: plan.priceFor(member.valueOrNull!.gender),
        method: paymentMethod,
        purpose: switch (type) {
          PlanType.vip => renewal ? PaymentPurpose.vipRenewal : PaymentPurpose.vipNew,
          _ => renewal ? PaymentPurpose.monthlyRenewal : PaymentPurpose.monthlyNew,
        },
        paidAt: now,
        memberId: memberId,
      );
      return payment.map((p) {
        final coveredUntil = [...history, subscription].coveredUntil(running ?? subscription);
        return SubscriptionSale(
          subscription: subscription,
          plan: plan,
          payment: p,
          coveredUntil: coveredUntil,
          daysLeft: today.daysUntil(coveredUntil),
        );
      });
    });
  }
}
