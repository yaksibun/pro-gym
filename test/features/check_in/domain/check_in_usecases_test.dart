import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/error/failure.dart';
import 'package:pro_gym/core/result/result.dart';
import 'package:pro_gym/core/time/date_x.dart';
import 'package:pro_gym/features/check_in/data/in_memory_visit_repository.dart';
import 'package:pro_gym/features/check_in/domain/entities/access_decision.dart';
import 'package:pro_gym/features/check_in/domain/entities/visit.dart';
import 'package:pro_gym/features/check_in/domain/services/access_evaluator.dart';
import 'package:pro_gym/features/check_in/domain/usecases/check_in_by_code.dart';
import 'package:pro_gym/features/check_in/domain/usecases/check_in_member.dart';
import 'package:pro_gym/features/check_in/domain/usecases/grant_first_visit.dart';
import 'package:pro_gym/features/membership/domain/entities/plan.dart';
import 'package:pro_gym/features/membership/domain/usecases/sell_subscription.dart';
import 'package:pro_gym/features/settings/data/gym_settings_repositories.dart';
import 'package:pro_gym/features/check_in/domain/usecases/sell_daily_pass.dart';
import 'package:pro_gym/features/members/data/in_memory_member_repository.dart';
import 'package:pro_gym/features/members/domain/entities/member.dart';
import 'package:pro_gym/features/membership/data/in_memory_membership_repositories.dart';
import 'package:pro_gym/features/membership/domain/entities/subscription.dart';
import 'package:pro_gym/features/payments/data/in_memory_payment_repository.dart';
import 'package:pro_gym/features/payments/domain/entities/payment.dart';
import 'package:pro_gym/features/schedule/data/in_memory_schedule_repository.dart';

import '../../../helpers/fixtures.dart';

class _Harness {
  _Harness({List<Subscription> subscriptions = const [], List<Visit> visits = const []})
      : subscriptionRepo = InMemorySubscriptionRepository(subscriptions),
        visitRepo = InMemoryVisitRepository(visits);

  final clock = FixedClock(tuesdayAfternoon);
  final memberRepo = InMemoryMemberRepository(const [jasur]);
  final planRepo = InMemoryPlanRepository(plans);
  final paymentRepo = InMemoryPaymentRepository();
  final InMemorySubscriptionRepository subscriptionRepo;
  final InMemoryVisitRepository visitRepo;

  late final evaluator = AccessEvaluator(
    subscriptions: subscriptionRepo,
    plans: planRepo,
    visits: visitRepo,
    schedule: InMemoryScheduleRepository(schedule),
    clock: clock,
  );
  late final checkIn = CheckInMember(members: memberRepo, evaluator: evaluator, visits: visitRepo, clock: clock);
  late final checkInByCode = CheckInByCode(members: memberRepo, checkInMember: checkIn);
  late final sellDailyPass = SellDailyPass(
    members: memberRepo,
    plans: planRepo,
    payments: paymentRepo,
    visits: visitRepo,
    clock: clock,
  );
  late final sellSubscription = SellSubscription(
    members: memberRepo,
    subscriptions: subscriptionRepo,
    plans: planRepo,
    payments: paymentRepo,
    visits: visitRepo,
    clock: clock,
  );
  late final grantFirstVisit = GrantFirstVisit(visits: visitRepo, settings: InMemoryGymSettingsRepository(), clock: clock);

  Future<Result<SubscriptionSale>> renewVip({required String memberId, required PaymentMethod paymentMethod}) =>
      sellSubscription(memberId: memberId, type: PlanType.vip, paymentMethod: paymentMethod);

  Future<List<Visit>> visitsToday() async => (await visitRepo.visitsOn(clock.now())).valueOrNull!;
}

void main() {
  group('CheckInMember', () {
    test('records a VIP entry when the subscription is active', () async {
      final h = _Harness(subscriptions: [vipEndingIn(23)]);

      final outcome = (await h.checkIn(memberId: 'm1', method: CheckInMethod.search)).valueOrNull!;

      expect(outcome.decision, isA<SubscriptionActive>());
      expect(outcome.visit?.kind, VisitKind.vip);
      expect(outcome.visit?.method, CheckInMethod.search);
      expect(await h.visitsToday(), hasLength(1));
    });

    test('does not record an entry for an expired subscription', () async {
      final h = _Harness(subscriptions: [vipEndingIn(-3)]);

      final outcome = (await h.checkIn(memberId: 'm1', method: CheckInMethod.qrScan)).valueOrNull!;

      expect(outcome.decision, isA<SubscriptionExpired>());
      expect(outcome.isRecorded, isFalse);
      expect(await h.visitsToday(), isEmpty);
    });

    test('override never lets someone in without paying', () async {
      final h = _Harness(subscriptions: [vipEndingIn(-3)]);

      final outcome = (await h.checkIn(memberId: 'm1', method: CheckInMethod.qrScan, override: true)).valueOrNull!;

      expect(outcome.isRecorded, isFalse);
    });

    test('admin can let a member back in the same day; it is logged as a repeat', () async {
      final h = _Harness(
        subscriptions: [vipEndingIn(23)],
        visits: [visitAt(DateTime(2026, 12, 1, 9, 15))],
      );

      final first = (await h.checkIn(memberId: 'm1', method: CheckInMethod.qrScan)).valueOrNull!;
      expect(first.decision, isA<AlreadyCheckedIn>());
      expect(first.isRecorded, isFalse);

      final forced = (await h.checkIn(memberId: 'm1', method: CheckInMethod.qrScan, override: true)).valueOrNull!;
      expect(forced.visit?.isRepeat, isTrue);
    });

    test('an unknown QR code is reported as not found', () async {
      final h = _Harness();

      final result = await h.checkInByCode('NO-SUCH-CODE', method: CheckInMethod.qrScan);

      expect(result, isA<Err>().having((e) => e.failure, 'failure', isA<NotFoundFailure>()));
    });
  });

  group('SellDailyPass', () {
    test('anonymous visitor: takes the daily price and records a daily visit', () async {
      final h = _Harness();

      final sale = (await h.sellDailyPass(
        paymentMethod: PaymentMethod.cash,
        checkInMethod: CheckInMethod.search,
        fullName: 'Sardor',
      ))
          .valueOrNull!;

      expect(sale.payment.amount, 30000);
      expect(sale.payment.purpose, PaymentPurpose.dailyPass);
      expect(sale.member, isNull);
      expect(sale.visit.kind, VisitKind.daily);
      expect(sale.visit.memberName, 'Sardor');
    });

    test('saving a new member requires a name', () async {
      final h = _Harness();

      final result = await h.sellDailyPass(
        paymentMethod: PaymentMethod.cash,
        checkInMethod: CheckInMethod.search,
        phone: '90 123 45 67',
        saveAsMember: true,
      );

      expect(
        result,
        isA<Err>().having((e) => e.failure, 'failure', const ValidationFailure(ValidationReason.nameRequired)),
      );
      expect(h.paymentRepo.all, isEmpty, reason: 'nothing is charged when validation fails');
    });

    test('saves a new member with a normalised phone number', () async {
      final h = _Harness();

      final sale = (await h.sellDailyPass(
        paymentMethod: PaymentMethod.click,
        checkInMethod: CheckInMethod.search,
        fullName: 'Aziz Qodirov',
        phone: '+998 (97) 713-08-45',
        gender: Gender.female,
        saveAsMember: true,
      ))
          .valueOrNull!;

      expect(sale.member?.phone, '998977130845');
      expect(sale.member?.gender, Gender.female);
      expect(sale.payment.amount, 25000, reason: "women's daily price");
      expect(sale.visit.memberId, sale.member?.id);
    });
  });

  group('SellSubscription (VIP)', () {
    test('an expired member gets 30 days starting today', () async {
      final h = _Harness(subscriptions: [vipEndingIn(-3)]);

      final renewal = (await h.renewVip(memberId: 'm1', paymentMethod: PaymentMethod.cash)).valueOrNull!;

      expect(renewal.subscription.startDate, tuesdayAfternoon.dateOnly);
      expect(renewal.subscription.endDate, DateTime(2026, 12, 30));
      expect(renewal.daysLeft, 29);
      expect(renewal.payment.purpose, PaymentPurpose.vipRenewal);
    });

    test('renewing early adds the new month after the current one', () async {
      final h = _Harness(subscriptions: [vipEndingIn(2)]);

      final renewal = (await h.renewVip(memberId: 'm1', paymentMethod: PaymentMethod.payme)).valueOrNull!;

      expect(renewal.subscription.startDate, DateTime(2026, 12, 4));
      expect(renewal.daysLeft, 32);

      final afterwards = (await h.checkIn(memberId: 'm1', method: CheckInMethod.qrScan)).valueOrNull!;
      expect(afterwards.decision, isA<SubscriptionActive>().having((d) => d.daysLeft, 'daysLeft', 32));
    });

    test('the first VIP purchase is recorded as a new subscription', () async {
      final h = _Harness();

      final renewal = (await h.renewVip(memberId: 'm1', paymentMethod: PaymentMethod.card)).valueOrNull!;

      expect(renewal.payment.purpose, PaymentPurpose.vipNew);
      expect(renewal.payment.amount, 350000);
    });
  });
}
