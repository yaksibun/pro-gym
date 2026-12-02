import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/time/date_x.dart';
import 'package:pro_gym/features/check_in/domain/entities/access_decision.dart';
import 'package:pro_gym/features/check_in/domain/entities/visit.dart';
import 'package:pro_gym/features/check_in/domain/services/access_policy.dart';
import 'package:pro_gym/features/membership/domain/entities/plan.dart';
import 'package:pro_gym/features/membership/domain/entities/subscription.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const policy = AccessPolicy();

  AccessDecision evaluate({
    DateTime? now,
    List<Subscription> subscriptions = const [],
    List<Visit> visitsToday = const [],
    List<Plan> planList = plans,
  }) =>
      policy.evaluate(
        now: now ?? tuesdayAfternoon,
        schedule: schedule,
        plans: planList,
        subscriptions: subscriptions,
        visitsToday: visitsToday,
      );

  group('opening hours', () {
    test('closed after closing time, even for an active VIP', () {
      final decision = evaluate(
        now: DateTime(2026, 12, 1, 22, 15),
        subscriptions: [vipEndingIn(23)],
      );
      expect(decision, isA<GymClosed>().having((d) => d.hasSubscription, 'hasSubscription', isTrue));
      expect(decision.adminCanOverride, isTrue);
    });

    test('closed all day on Sunday', () {
      final sunday = DateTime(2026, 12, 6, 12);
      final decision = evaluate(now: sunday);
      expect(decision, isA<GymClosed>().having((d) => d.todayHours, 'todayHours', isNull));
      expect(decision.adminCanOverride, isFalse, reason: 'a daily visitor still has to pay');
    });
  });

  group('VIP', () {
    test('active with plenty of days left lets the member in', () {
      final decision = evaluate(subscriptions: [vipEndingIn(23)]);
      expect(decision, isA<SubscriptionActive>().having((d) => d.daysLeft, 'daysLeft', 23));
      expect(decision.grantsEntry, isTrue);
      expect(decision.visitKind, VisitKind.vip);
    });

    test('3 days left or fewer is "expiring" but still lets the member in', () {
      expect(evaluate(subscriptions: [vipEndingIn(4)]), isA<SubscriptionActive>());
      final expiring = evaluate(subscriptions: [vipEndingIn(3)]);
      expect(expiring, isA<SubscriptionExpiring>().having((d) => d.daysLeft, 'daysLeft', 3));
      expect(expiring.grantsEntry, isTrue);
    });

    test('the last paid day still counts', () {
      expect(evaluate(subscriptions: [vipEndingIn(0)]), isA<SubscriptionExpiring>().having((d) => d.daysLeft, 'daysLeft', 0));
    });

    test('ended subscription asks for renewal or a daily pass', () {
      final decision = evaluate(subscriptions: [vipEndingIn(-3)]);
      expect(
        decision,
        isA<SubscriptionExpired>()
            .having((d) => d.endedOn, 'endedOn', DateTime(2026, 11, 28))
            .having((d) => d.prices.vip, 'renewal', 350000)
            .having((d) => d.prices.daily, 'daily', 30000),
      );
      expect(decision.grantsEntry, isFalse);
      expect(decision.adminCanOverride, isFalse);
    });

    test('an early renewal is counted in the days left', () {
      final current = vipEndingIn(2);
      final renewal = Subscription(
        id: 's2',
        memberId: 'm1',
        planId: 'vip',
        startDate: current.endDate.addDays(1),
        endDate: current.endDate.addDays(30),
      );
      final decision = evaluate(subscriptions: [current, renewal]);
      expect(decision, isA<SubscriptionActive>().having((d) => d.daysLeft, 'daysLeft', 32));
    });

    test('second entry on the same day needs the admin', () {
      final decision = evaluate(
        subscriptions: [vipEndingIn(23)],
        visitsToday: [visitAt(DateTime(2026, 12, 1, 9, 15))],
      );
      expect(
        decision,
        isA<AlreadyCheckedIn>()
            .having((d) => d.firstVisitAt, 'firstVisitAt', DateTime(2026, 12, 1, 9, 15))
            .having((d) => d.daysLeft, 'daysLeft', 23),
      );
      expect(decision.adminCanOverride, isTrue);
      expect(decision.visitKind, VisitKind.vip);
    });

    test('an unlimited plan allows several entries a day', () {
      const unlimited = Plan(id: 'vip', type: PlanType.vip, priceMale: 500000, durationDays: 30, visitsPerDay: null);
      final decision = evaluate(
        planList: const [dailyPlan, unlimited],
        subscriptions: [vipEndingIn(23)],
        visitsToday: [visitAt(DateTime(2026, 12, 1, 9, 15))],
      );
      expect(decision, isA<SubscriptionActive>());
    });

    test('a plan limited to some weekdays blocks the other days', () {
      const weekdaysOnly = Plan(id: 'vip', type: PlanType.vip, priceMale: 300000, durationDays: 30, allowedWeekdays: {1, 3, 5});
      final decision = evaluate(planList: const [dailyPlan, weekdaysOnly], subscriptions: [vipEndingIn(23)]);
      expect(decision, isA<DayNotAllowed>());
    });
  });

  group('daily visitors', () {
    test('without a subscription they pay per visit', () {
      final decision = evaluate();
      expect(
        decision,
        isA<DailyPassRequired>()
            .having((d) => d.price, 'price', 30000)
            .having((d) => d.prices.vip, 'vip', 350000),
      );
      expect(decision.grantsEntry, isFalse);
      expect(decision.adminCanOverride, isFalse);
    });

    test('one paid entry a day', () {
      final decision = evaluate(visitsToday: [visitAt(DateTime(2026, 12, 1, 10), kind: VisitKind.daily)]);
      expect(decision, isA<AlreadyCheckedIn>().having((d) => d.daysLeft, 'daysLeft', isNull));
      expect(decision.visitKind, VisitKind.daily);
    });
  });
}
