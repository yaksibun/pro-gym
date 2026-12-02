import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/error/failure.dart';
import 'package:pro_gym/core/result/result.dart';
import 'package:pro_gym/core/time/date_x.dart';
import 'package:pro_gym/features/check_in/data/in_memory_visit_repository.dart';
import 'package:pro_gym/features/check_in/domain/entities/visit.dart';
import 'package:pro_gym/features/members/data/in_memory_member_repository.dart';
import 'package:pro_gym/features/members/data/member_directories.dart';
import 'package:pro_gym/features/members/domain/entities/member.dart';
import 'package:pro_gym/features/members/domain/entities/member_overview.dart';
import 'package:pro_gym/features/members/domain/usecases/member_directory_usecases.dart';
import 'package:pro_gym/features/members/presentation/cubit/members_cubit.dart';
import 'package:pro_gym/features/membership/data/in_memory_membership_repositories.dart';
import 'package:pro_gym/features/payments/data/in_memory_payment_repository.dart';
import 'package:pro_gym/features/payments/domain/entities/payment.dart';

import '../../helpers/fixtures.dart';

const _active = Member(id: 'a', fullName: 'Jasur Karimov', phone: '998901234567', code: 'A');
const _expiring = Member(id: 'b', fullName: 'Jahongir Rasulov', phone: '998935512014', code: 'B');
const _expired = Member(id: 'c', fullName: 'Javlon Saidov', phone: '998998703309', code: 'C');
const _daily = Member(id: 'd', fullName: 'Gʻayrat Oʻrinov', phone: '998901112233', code: 'D');

void main() {
  final today = tuesdayAfternoon.dateOnly;

  group('MemberStatus', () {
    test('follows the same 3-day warning as check-in', () {
      expect(MemberStatus.of(vipUntil: today.addDays(4), today: today).kind, MemberStatusKind.vipActive);
      expect(MemberStatus.of(vipUntil: today.addDays(3), today: today), const MemberStatus(MemberStatusKind.vipExpiring, daysLeft: 3));
      expect(MemberStatus.of(vipUntil: today, today: today).kind, MemberStatusKind.vipExpiring);
      expect(MemberStatus.of(vipUntil: today.addDays(-1), today: today).kind, MemberStatusKind.vipExpired);
      expect(MemberStatus.of(vipUntil: null, today: today).kind, MemberStatusKind.daily);
    });
  });

  group('MembersCubit', () {
    late MembersCubit cubit;

    setUp(() async {
      final members = InMemoryMemberRepository(const [_active, _expiring, _expired, _daily]);
      final subs = InMemorySubscriptionRepository([
        vipEndingIn(20, memberId: 'a', id: 's1'),
        vipEndingIn(2, memberId: 'b', id: 's2'),
        vipEndingIn(-5, memberId: 'c', id: 's3'),
      ]);
      final visits = InMemoryVisitRepository();
      cubit = MembersCubit(ListMembers(InMemoryMemberDirectory(members, subs, visits)), FixedClock(tuesdayAfternoon));
      await cubit.load();
    });

    tearDown(() => cubit.close());

    test('counts each filter; the filters do not overlap', () {
      final s = cubit.state;
      expect(s.count(MemberFilter.all), 4);
      expect(s.count(MemberFilter.vipActive), 1);
      expect(s.count(MemberFilter.expiring), 1);
      expect(s.count(MemberFilter.expired), 1);
      expect(s.count(MemberFilter.daily), 1);
    });

    test('filter and search narrow the list', () {
      cubit.setFilter(MemberFilter.expired);
      expect(cubit.state.visible.map((m) => m.member.id), ['c']);

      cubit
        ..setFilter(MemberFilter.all)
        ..setQuery("g'ayrat");
      expect(cubit.state.visible.map((m) => m.member.id), ['d'], reason: 'apostrophe variants match');

      cubit.setQuery('93 551');
      expect(cubit.state.visible.map((m) => m.member.id), ['b'], reason: 'phone digits match');
    });

    test('keeps the selection after a reload', () async {
      cubit.select('b');
      await cubit.load(select: 'b');
      expect(cubit.state.selected?.member, _expiring);
    });
  });

  group('member detail and edits', () {
    test('history comes newest first', () async {
      final visits = InMemoryVisitRepository([
        visitAt(DateTime(2026, 11, 28, 18)),
        visitAt(DateTime(2026, 12, 1, 9)),
      ]);
      final payments = InMemoryPaymentRepository();
      await payments.add(amount: 350000, method: PaymentMethod.cash, purpose: PaymentPurpose.vipNew, paidAt: DateTime(2026, 11, 25), memberId: 'm1');
      final detail = (await GetMemberDetail(
        subscriptions: InMemorySubscriptionRepository([vipEndingIn(23)]),
        visits: visits,
        payments: payments,
      )('m1'))
          .valueOrNull!;

      expect(detail.visits.map((v) => v.at.day), [1, 28]);
      expect(detail.visits.first.kind, VisitKind.vip);
      expect(detail.payments.single.amount, 350000);
      expect(detail.subscriptions, hasLength(1));
    });

    test('editing checks name and phone', () async {
      final repo = InMemoryMemberRepository(const [_active]);
      final update = UpdateMember(repo);

      expect(
        await update(id: 'a', fullName: '', phone: '901234567', gender: Gender.male),
        isA<Err>().having((e) => e.failure, 'failure', const ValidationFailure(ValidationReason.nameRequired)),
      );
      final saved = (await update(id: 'a', fullName: 'Jasur Karimov', phone: '90 765 43 21', gender: Gender.male)).valueOrNull!;
      expect(saved.phone, '998907654321');
      expect(saved.code, 'A', reason: 'the QR code never changes');

      // Keeping one's own number is fine; taking someone else's is not.
      expect(await update(id: 'a', fullName: 'Jasur', phone: '90 765 43 21', gender: Gender.male), isA<Ok>());
    });
  });
}
