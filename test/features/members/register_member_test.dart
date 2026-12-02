import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/error/failure.dart';
import 'package:pro_gym/core/result/result.dart';
import 'package:pro_gym/core/time/date_x.dart';
import 'package:pro_gym/features/check_in/data/in_memory_visit_repository.dart';
import 'package:pro_gym/features/members/data/in_memory_member_repository.dart';
import 'package:pro_gym/features/members/domain/entities/member.dart';
import 'package:pro_gym/features/members/domain/usecases/register_member.dart';
import 'package:pro_gym/features/members/domain/value_objects/search_text.dart';
import 'package:pro_gym/features/membership/data/in_memory_membership_repositories.dart';
import 'package:pro_gym/features/membership/domain/entities/plan.dart';
import 'package:pro_gym/features/membership/domain/usecases/sell_subscription.dart';
import 'package:pro_gym/features/payments/data/in_memory_payment_repository.dart';
import 'package:pro_gym/features/payments/domain/entities/payment.dart';

import '../../helpers/fixtures.dart';

void main() {
  late InMemoryMemberRepository members;
  late InMemorySubscriptionRepository subscriptions;
  late InMemoryPaymentRepository payments;
  late RegisterMember register;

  setUp(() {
    members = InMemoryMemberRepository();
    subscriptions = InMemorySubscriptionRepository();
    payments = InMemoryPaymentRepository();
    final clock = FixedClock(tuesdayAfternoon);
    register = RegisterMember(
      members: members,
      sellSubscription: SellSubscription(
        members: members,
        subscriptions: subscriptions,
        plans: InMemoryPlanRepository(plans),
        payments: payments,
        visits: InMemoryVisitRepository(),
        clock: clock,
      ),
    );
  });

  test('a daily member is saved without a subscription or payment', () async {
    final member = (await register(gender: Gender.male, fullName: '  Laziz Umarov ', phone: '93 555 00 17', plan: PlanType.daily)).valueOrNull!;

    expect(member.fullName, 'Laziz Umarov');
    expect(member.phone, '998935550017');
    expect((await subscriptions.forMember(member.id)).valueOrNull, isEmpty);
    expect(payments.all, isEmpty);
  });

  test('a VIP member gets 30 days from today and a "new VIP" payment', () async {
    final member = (await register(
      gender: Gender.male,
      fullName: 'Jasur Karimov',
      phone: '+998 90 123 45 67',
      plan: PlanType.vip,
      paymentMethod: PaymentMethod.click,
    ))
        .valueOrNull!;

    final subs = (await subscriptions.forMember(member.id)).valueOrNull!;
    expect(subs.single.startDate, tuesdayAfternoon.dateOnly);
    expect(subs.single.endDate, DateTime(2026, 12, 30));
    expect(payments.all.single.purpose, PaymentPurpose.vipNew);
    expect(payments.all.single.method, PaymentMethod.click);
  });

  test('invalid input is rejected before anything is saved', () async {
    final noName = await register(gender: Gender.male, fullName: ' ', phone: '901234567', plan: PlanType.daily);
    final badPhone = await register(gender: Gender.male, fullName: 'Aziz', phone: '12345', plan: PlanType.daily);

    expect(noName, isA<Err>().having((e) => e.failure, 'failure', const ValidationFailure(ValidationReason.nameRequired)));
    expect(badPhone, isA<Err>().having((e) => e.failure, 'failure', const ValidationFailure(ValidationReason.phoneInvalid)));
    expect((await members.search('Aziz')).valueOrNull, isEmpty);
  });

  test('search treats every Uzbek apostrophe the same', () async {
    await register(gender: Gender.male, fullName: 'Gʻayrat Oʻrinov', phone: '901112233', plan: PlanType.daily);

    expect((await members.search("g'ayrat")).valueOrNull, hasLength(1));
    expect((await members.search('o‘rin')).valueOrNull, hasLength(1));
    expect(SearchText.normalize('Oʻ Gʼ O‘ O’ O`'), "o' g' o' o' o'");
  });

  test('one member per phone number: the same number cannot be added twice', () async {
    await register(gender: Gender.male, fullName: 'Temur Aliyev', phone: '90 111 22 33', plan: PlanType.daily);

    final again = await register(gender: Gender.male, fullName: 'Temur', phone: '+998 90 111 22 33', plan: PlanType.daily);

    expect(again, isA<Err>().having((e) => e.failure, 'failure', isA<MemberExistsFailure>()
        .having((f) => f.name, 'name', 'Temur Aliyev')
        .having((f) => f.number, 'number', 1001)));
    expect(members.all, hasLength(1));
  });
}
