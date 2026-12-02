import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/error/failure.dart';
import 'package:pro_gym/core/result/result.dart';
import 'package:pro_gym/features/check_in/data/in_memory_visit_repository.dart';
import 'package:pro_gym/features/check_in/domain/entities/access_decision.dart';
import 'package:pro_gym/features/check_in/domain/services/access_evaluator.dart';
import 'package:pro_gym/features/check_in/domain/usecases/check_in_by_code.dart';
import 'package:pro_gym/features/check_in/domain/usecases/check_in_member.dart';
import 'package:pro_gym/features/kiosk/presentation/cubit/kiosk_cubit.dart';
import 'package:pro_gym/features/members/data/in_memory_member_repository.dart';
import 'package:pro_gym/features/members/domain/entities/member.dart';
import 'package:pro_gym/features/members/domain/repositories/member_repository.dart';
import 'package:pro_gym/features/members/domain/usecases/find_member_by_number.dart';
import 'package:pro_gym/features/membership/data/in_memory_membership_repositories.dart';
import 'package:pro_gym/features/schedule/data/in_memory_schedule_repository.dart';

import '../../helpers/fixtures.dart';

const _dilnoza = Member(id: 'm2', fullName: 'Dilnoza Rahimova', phone: '998914021234', code: 'QR-2', number: 1028);
const _doniyor = Member(id: 'm3', fullName: 'Doniyor Rahimov', phone: '998901011234', code: 'QR-3', number: 1029);

KioskCubit _buildCubit() {
  final clock = FixedClock(tuesdayAfternoon);
  final members = InMemoryMemberRepository(const [jasur, _dilnoza, _doniyor]);
  final visits = InMemoryVisitRepository();
  final evaluator = AccessEvaluator(
    subscriptions: InMemorySubscriptionRepository([
      vipEndingIn(23),
      vipEndingIn(-3, memberId: 'm2', id: 's2'),
    ]),
    plans: InMemoryPlanRepository(plans),
    visits: visits,
    schedule: InMemoryScheduleRepository(schedule),
    clock: clock,
  );
  final checkIn = CheckInMember(members: members, evaluator: evaluator, visits: visits, clock: clock);
  return KioskCubit(
    findByNumber: FindMemberByNumber(members),
    checkInMember: checkIn,
    checkInByCode: CheckInByCode(members: members, checkInMember: checkIn),
    clock: clock,
  );
}

void main() {
  blocTest<KioskCubit, KioskState>(
    'a member number asks "is this you?", then records the entry',
    build: _buildCubit,
    act: (cubit) async {
      for (final d in '1027'.split('')) {
        cubit.digitPressed(d);
      }
      await Future<void>.delayed(Duration.zero);
      await cubit.confirm();
    },
    skip: 5, // four digits + busy
    expect: () => [
      isA<KioskState>()
          .having((s) => s.phase, 'phase', KioskPhase.confirming)
          .having((s) => s.selected, 'selected', jasur),
      isA<KioskState>().having((s) => s.busy, 'busy', isTrue),
      isA<KioskState>()
          .having((s) => s.phase, 'phase', KioskPhase.done)
          .having((s) => s.decision, 'decision', isA<SubscriptionActive>())
          .having((s) => s.visitAt, 'visitAt', tuesdayAfternoon),
    ],
  );

  blocTest<KioskCubit, KioskState>(
    'an expired member is sent to the admin; nothing is recorded',
    build: _buildCubit,
    act: (cubit) async {
      for (final d in '1028'.split('')) {
        cubit.digitPressed(d);
      }
      await Future<void>.delayed(Duration.zero);
      await cubit.confirm();
    },
    skip: 7, // four digits, busy, confirming, busy
    expect: () => [
      isA<KioskState>()
          .having((s) => s.phase, 'phase', KioskPhase.denied)
          .having((s) => s.decision, 'decision', isA<SubscriptionExpired>()),
    ],
  );

  blocTest<KioskCubit, KioskState>(
    'unknown digits say "not found"',
    build: _buildCubit,
    act: (cubit) async {
      for (final d in '0000'.split('')) {
        cubit.digitPressed(d);
      }
    },
    skip: 5,
    expect: () => [isA<KioskState>().having((s) => s.phase, 'phase', KioskPhase.notFound)],
  );

  blocTest<KioskCubit, KioskState>(
    'the next member\'s card is read over the previous result, without waiting for it to clear',
    build: _buildCubit,
    seed: () => KioskState(phase: KioskPhase.done, selected: _doniyor, visitAt: tuesdayAfternoon),
    act: (cubit) => cubit.codeScanned('QR-1'),
    expect: () => [
      isA<KioskState>().having((s) => s.busy, 'busy', isTrue).having((s) => s.selected, 'selected', isNull),
      isA<KioskState>()
          .having((s) => s.phase, 'phase', KioskPhase.done)
          .having((s) => s.selected, 'selected', jasur),
    ],
  );

  blocTest<KioskCubit, KioskState>(
    'a card is not read while someone is confirming their name',
    build: _buildCubit,
    seed: () => const KioskState(digits: '1029', phase: KioskPhase.confirming, selected: _doniyor),
    act: (cubit) => cubit.codeScanned('QR-1'),
    expect: () => const <KioskState>[],
  );

  blocTest<KioskCubit, KioskState>(
    'a lookup that fails for lack of connection sends the member to the admin, not "not found"',
    build: () {
      final clock = FixedClock(tuesdayAfternoon);
      final members = _OfflineMembers();
      final visits = InMemoryVisitRepository();
      final evaluator = AccessEvaluator(
        subscriptions: InMemorySubscriptionRepository(const []),
        plans: InMemoryPlanRepository(plans),
        visits: visits,
        schedule: InMemoryScheduleRepository(schedule),
        clock: clock,
      );
      final checkIn = CheckInMember(members: members, evaluator: evaluator, visits: visits, clock: clock);
      return KioskCubit(
        findByNumber: FindMemberByNumber(members),
        checkInMember: checkIn,
        checkInByCode: CheckInByCode(members: members, checkInMember: checkIn),
        clock: clock,
      );
    },
    act: (cubit) async {
      for (final d in '1027'.split('')) {
        cubit.digitPressed(d);
      }
    },
    skip: 5,
    expect: () => [isA<KioskState>().having((s) => s.phase, 'phase', KioskPhase.denied)],
  );

  blocTest<KioskCubit, KioskState>(
    'keys are ignored while a result is on screen',
    build: _buildCubit,
    seed: () => const KioskState(digits: '0000', phase: KioskPhase.notFound),
    act: (cubit) {
      cubit
        ..digitPressed('1')
        ..backspace();
    },
    expect: () => const <KioskState>[],
  );
}

/// Every call fails as if the tablet lost its connection.
class _OfflineMembers implements MemberRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Result<Never>>.value(const Err(StorageFailure('offline')));
}
