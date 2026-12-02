import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/error/failure.dart';
import 'package:pro_gym/core/result/result.dart';
import 'package:pro_gym/features/check_in/data/in_memory_visit_repository.dart';
import 'package:pro_gym/features/check_in/domain/entities/access_decision.dart';
import 'package:pro_gym/features/check_in/domain/entities/visit.dart';
import 'package:pro_gym/features/check_in/domain/services/access_evaluator.dart';
import 'package:pro_gym/features/check_in/domain/usecases/check_in_member.dart';
import 'package:pro_gym/features/check_in/domain/usecases/grant_first_visit.dart';
import 'package:pro_gym/features/members/data/in_memory_member_repository.dart';
import 'package:pro_gym/features/members/domain/entities/member.dart';
import 'package:pro_gym/features/membership/data/in_memory_membership_repositories.dart';
import 'package:pro_gym/features/membership/domain/entities/plan.dart';
import 'package:pro_gym/features/membership/domain/usecases/sell_subscription.dart';
import 'package:pro_gym/features/payments/data/in_memory_payment_repository.dart';
import 'package:pro_gym/features/payments/domain/entities/payment.dart';
import 'package:pro_gym/features/schedule/data/in_memory_schedule_repository.dart';
import 'package:pro_gym/features/settings/data/gym_settings_repositories.dart';
import 'package:pro_gym/features/settings/domain/gym_settings.dart';

import '../helpers/fixtures.dart';

const _malika = Member(
  id: 'f1',
  fullName: 'Malika Tursunova',
  phone: '998993104487',
  code: 'QR-F1',
  number: 1030,
  gender: Gender.female,
);

class _Gym {
  _Gym({GymSettings settings = const GymSettings()}) : settingsRepo = InMemoryGymSettingsRepository(settings);

  final clock = FixedClock(tuesdayAfternoon);
  final members = InMemoryMemberRepository(const [jasur, _malika]);
  final subscriptions = InMemorySubscriptionRepository();
  final visits = InMemoryVisitRepository();
  final payments = InMemoryPaymentRepository();
  InMemoryPlanRepository planRepo = InMemoryPlanRepository(plans);
  final InMemoryGymSettingsRepository settingsRepo;

  late final evaluator = AccessEvaluator(
    subscriptions: subscriptions,
    plans: planRepo,
    visits: visits,
    schedule: InMemoryScheduleRepository(schedule),
    clock: clock,
    settings: settingsRepo,
  );
  late final checkIn = CheckInMember(members: members, evaluator: evaluator, visits: visits, clock: clock);
  late final sell = SellSubscription(
    members: members,
    subscriptions: subscriptions,
    plans: planRepo,
    payments: payments,
    visits: visits,
    clock: clock,
  );
  late final grantFirstVisit = GrantFirstVisit(visits: visits, settings: settingsRepo, clock: clock);

  /// Checks [member] in on the next open day at 10:00.
  Future<AccessDecision> enterNextDay(Member member) async {
    final next = clock.current.add(const Duration(days: 1));
    clock.current = DateTime(next.year, next.month, next.day, 10);
    if (clock.current.weekday == DateTime.sunday) clock.current = clock.current.add(const Duration(days: 1));
    return (await checkIn.checkIn(member, method: CheckInMethod.kiosk)).valueOrNull!.decision;
  }
}

void main() {
  group('prices follow gender', () {
    test('a woman pays the women\'s price for a subscription', () async {
      final gym = _Gym();
      final sale = (await gym.sell(memberId: 'f1', type: PlanType.monthly, paymentMethod: PaymentMethod.cash)).valueOrNull!;
      expect(sale.payment.amount, 150000);
      expect(sale.payment.purpose, PaymentPurpose.monthlyNew);
    });

    test('a man pays the men\'s price', () async {
      final gym = _Gym();
      final sale = (await gym.sell(memberId: 'm1', type: PlanType.vip, paymentMethod: PaymentMethod.cash)).valueOrNull!;
      expect(sale.payment.amount, 350000);
    });

    test('offers on a decision are priced for the member', () async {
      final gym = _Gym();
      final decision = (await gym.evaluator.evaluate(_malika)).valueOrNull!;
      expect(decision, isA<DailyPassRequired>().having((d) => d.prices.daily, 'daily', 25000));
    });
  });

  group('monthly plan counts entries', () {
    test('each entry uses one of the 13; the 13th warns, the 14th is refused', () async {
      final gym = _Gym();
      await gym.sell(memberId: 'f1', type: PlanType.monthly, paymentMethod: PaymentMethod.cash);

      final first = (await gym.checkIn.checkIn(_malika, method: CheckInMethod.qrScan)).valueOrNull!;
      expect(first.decision, isA<SubscriptionActive>().having((d) => d.visitsLeft, 'left after this one', 12));
      expect(first.visit?.kind, VisitKind.monthly);
      expect(first.visit?.subscriptionId, isNotNull);

      AccessDecision last = first.decision;
      for (var i = 2; i <= 13; i++) {
        last = await gym.enterNextDay(_malika);
      }
      expect(last, isA<SubscriptionExpiring>().having((d) => d.visitsLeft, 'left', 0));

      final refused = await gym.enterNextDay(_malika);
      expect(refused, isA<VisitsUsedUp>().having((d) => d.limit, 'limit', 13));
      expect(refused.grantsEntry, isFalse);
      expect(
        (refused as VisitsUsedUp).prices.monthly,
        150000,
        reason: 'buying again is offered at her price',
      );
    });

    test('buying again after the entries ran out starts today and lets the member in', () async {
      final gym = _Gym();
      await gym.sell(memberId: 'f1', type: PlanType.monthly, paymentMethod: PaymentMethod.cash);
      for (var i = 1; i <= 13; i++) {
        await gym.enterNextDay(_malika);
      }
      expect(await gym.enterNextDay(_malika), isA<VisitsUsedUp>());

      final again = (await gym.sell(memberId: 'f1', type: PlanType.monthly, paymentMethod: PaymentMethod.card)).valueOrNull!;
      expect(again.subscription.startDate, DateTime(gym.clock.current.year, gym.clock.current.month, gym.clock.current.day));
      expect(again.payment.purpose, PaymentPurpose.monthlyRenewal);

      final entry = (await gym.checkIn.checkIn(_malika, method: CheckInMethod.qrScan)).valueOrNull!;
      expect(entry.decision, isA<SubscriptionActive>().having((d) => d.subscription.id, 'new one', again.subscription.id));
      expect(entry.isRecorded, isTrue);
    });

    test('a repeat entry on the same day does not use up an entry', () async {
      final gym = _Gym();
      await gym.sell(memberId: 'f1', type: PlanType.monthly, paymentMethod: PaymentMethod.cash);
      await gym.checkIn.checkIn(_malika, method: CheckInMethod.qrScan);
      final again = (await gym.checkIn.checkIn(_malika, method: CheckInMethod.qrScan, override: true)).valueOrNull!;
      expect(again.visit?.isRepeat, isTrue);

      final tomorrow = await gym.enterNextDay(_malika);
      expect(tomorrow, isA<SubscriptionActive>().having((d) => d.visitsLeft, 'left', 11));
    });
  });

  group('free first visit', () {
    test('a member who never came is offered it, once', () async {
      final gym = _Gym();
      final decision = (await gym.evaluator.evaluate(_malika)).valueOrNull!;
      expect(decision, isA<DailyPassRequired>().having((d) => d.firstVisitFree, 'firstVisitFree', isTrue));

      final visit = (await gym.grantFirstVisit(_malika, method: CheckInMethod.search)).valueOrNull!;
      expect(visit.kind, VisitKind.trial);

      final second = await gym.grantFirstVisit(_malika, method: CheckInMethod.search);
      expect(second, isA<Err>().having((e) => e.failure, 'failure', const ValidationFailure(ValidationReason.firstVisitUsed)));

      final later = await gym.enterNextDay(_malika);
      expect(later, isA<DailyPassRequired>().having((d) => d.firstVisitFree, 'firstVisitFree', isFalse));
    });

    test('not offered when the gym switched it off', () async {
      final gym = _Gym(settings: const GymSettings(firstVisitFree: false));
      final decision = (await gym.evaluator.evaluate(_malika)).valueOrNull!;
      expect(decision, isA<DailyPassRequired>().having((d) => d.firstVisitFree, 'firstVisitFree', isFalse));
      expect(await gym.grantFirstVisit(_malika, method: CheckInMethod.search), isA<Err>());
    });
  });

  group('member number', () {
    test('new members are numbered after the highest number', () async {
      final gym = _Gym();
      final created = (await gym.members.create(fullName: 'Sardor Aliyev', phone: '998907771502', gender: Gender.male))
          .valueOrNull!;
      expect(created.number, 1031);
      expect((await gym.members.findByNumber(1031)).valueOrNull, created);
      expect(await gym.members.findByNumber(9999), isA<Err>());
    });
  });

  group('plan can change between months', () {
    test('a VIP bought during a monthly month starts the day after it ends', () async {
      final gym = _Gym();
      final monthly = (await gym.sell(memberId: 'f1', type: PlanType.monthly, paymentMethod: PaymentMethod.cash)).valueOrNull!;
      final vip = (await gym.sell(memberId: 'f1', type: PlanType.vip, paymentMethod: PaymentMethod.cash)).valueOrNull!;

      expect(vip.subscription.startDate, monthly.subscription.endDate.add(const Duration(days: 1)));
      expect(vip.payment.amount, 250000, reason: "women's VIP price");
      expect(vip.daysLeft, 59, reason: 'the monthly month plus the VIP month');

      // Today the monthly plan is still the one used.
      final today = (await gym.checkIn.checkIn(_malika, method: CheckInMethod.qrScan)).valueOrNull!;
      expect(today.visit?.kind, VisitKind.monthly);
    });

    test('a monthly bought during a VIP month is queued after it too', () async {
      final gym = _Gym();
      final vip = (await gym.sell(memberId: 'm1', type: PlanType.vip, paymentMethod: PaymentMethod.cash)).valueOrNull!;
      final monthly = (await gym.sell(memberId: 'm1', type: PlanType.monthly, paymentMethod: PaymentMethod.cash)).valueOrNull!;
      expect(monthly.subscription.startDate, vip.subscription.endDate.add(const Duration(days: 1)));
    });

    test('when the monthly entries run out, the paid next month starts at once', () async {
      final gym = _Gym();
      await gym.sell(memberId: 'f1', type: PlanType.monthly, paymentMethod: PaymentMethod.cash);
      await gym.sell(memberId: 'f1', type: PlanType.vip, paymentMethod: PaymentMethod.cash);
      for (var i = 1; i <= 13; i++) {
        await gym.enterNextDay(_malika);
      }

      final next = await gym.enterNextDay(_malika);
      expect(next, isA<SubscriptionActive>().having((d) => d.plan.type, 'plan', PlanType.vip));
      expect(next.visitKind, VisitKind.vip);
    });
  });

  group('the gym sells only the plans it has', () {
    test('without a monthly plan nothing offers it', () async {
      final gym = _Gym()..planRepo = InMemoryPlanRepository(const [dailyPlan, vipPlan]);
      final decision = (await gym.evaluator.evaluate(_malika)).valueOrNull!;
      expect(decision, isA<DailyPassRequired>());
      final prices = (decision as DailyPassRequired).prices;
      expect(prices.sells(PlanType.monthly), isFalse);
      expect(prices.sells(PlanType.vip), isTrue);
      expect(prices.vip, 250000);

      expect(
        await gym.sell(memberId: 'f1', type: PlanType.monthly, paymentMethod: PaymentMethod.cash),
        isA<Err>(),
        reason: 'a plan that is not on the list cannot be sold',
      );
    });
  });
}
