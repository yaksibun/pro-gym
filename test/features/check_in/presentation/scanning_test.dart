import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/features/check_in/data/in_memory_visit_repository.dart';
import 'package:pro_gym/features/check_in/domain/entities/visit.dart';
import 'package:pro_gym/features/check_in/domain/repositories/visit_repository.dart';
import 'package:pro_gym/features/check_in/domain/services/access_evaluator.dart';
import 'package:pro_gym/features/check_in/domain/usecases/check_in_by_code.dart';
import 'package:pro_gym/features/check_in/domain/usecases/check_in_member.dart';
import 'package:pro_gym/features/check_in/domain/usecases/search_check_in_candidates.dart';
import 'package:pro_gym/features/check_in/domain/usecases/visit_usecases.dart';
import 'package:pro_gym/features/check_in/presentation/cubit/check_in_cubit.dart';
import 'package:pro_gym/features/check_in/presentation/cubit/today_visits_cubit.dart';
import 'package:pro_gym/features/check_in/presentation/scan_gate.dart';
import 'package:pro_gym/features/members/data/in_memory_member_repository.dart';
import 'package:pro_gym/features/members/domain/entities/member.dart';
import 'package:pro_gym/features/membership/data/in_memory_membership_repositories.dart';
import 'package:pro_gym/features/schedule/data/in_memory_schedule_repository.dart';

import '../../../helpers/fixtures.dart';

const _aziza = Member(id: 'm2', fullName: 'Aziza Yusupova', phone: '998935557788', code: 'QR-2');

void main() {
  group('ScanGate', () {
    test('a card held in front of the camera is handled once', () {
      final clock = FixedClock(tuesdayAfternoon);
      final gate = ScanGate(clock)..handled('QR-1');
      for (var i = 0; i < 40; i++) {
        clock.current = clock.current.add(const Duration(milliseconds: 250));
        expect(gate.isFresh('QR-1'), isFalse);
      }
    });

    test('the same card shown again after it left the camera counts again', () {
      final clock = FixedClock(tuesdayAfternoon);
      final gate = ScanGate(clock)..handled('QR-1');
      clock.current = clock.current.add(const Duration(seconds: 3));
      expect(gate.isFresh('QR-1'), isTrue);
    });

    test('another card passes at once', () {
      final gate = ScanGate(FixedClock(tuesdayAfternoon))..handled('QR-1');
      expect(gate.isFresh('QR-2'), isTrue);
    });
  });

  group('reception scanner', () {
    late FixedClock clock;
    late InMemoryVisitRepository visits;
    late CheckInCubit cubit;

    setUp(() {
      clock = FixedClock(tuesdayAfternoon);
      visits = InMemoryVisitRepository();
      final members = InMemoryMemberRepository(const [jasur, _aziza]);
      final evaluator = AccessEvaluator(
        subscriptions: InMemorySubscriptionRepository([vipEndingIn(20), vipEndingIn(20, memberId: 'm2', id: 's2')]),
        plans: InMemoryPlanRepository(plans),
        visits: visits,
        schedule: InMemoryScheduleRepository(schedule),
        clock: clock,
      );
      final checkIn = CheckInMember(members: members, evaluator: evaluator, visits: visits, clock: clock);
      cubit = CheckInCubit(
        search: SearchCheckInCandidates(members: members, evaluator: evaluator),
        checkInMember: checkIn,
        checkInByCode: CheckInByCode(members: members, checkInMember: checkIn),
        clock: clock,
      );
    });

    tearDown(() => cubit.close());

    Future<void> read(String code) async {
      clock.current = clock.current.add(const Duration(milliseconds: 250));
      await cubit.codeScanned(code);
    }

    Future<int> recorded() async => (await visits.visitsOn(clock.now())).valueOrNull!.length;

    test('a member who keeps holding their card is checked in once', () async {
      await read('QR-1');
      cubit.promptClosed();
      for (var i = 0; i < 20; i++) {
        await read('QR-1');
      }
      expect(await recorded(), 1);
      expect(cubit.state.prompt, isNull);
    });

    test('a card shown while the previous result is open is checked in once it closes', () async {
      await read('QR-1');
      await read('QR-2'); // dialog for Jasur still open: not handled yet
      expect(await recorded(), 1);

      cubit.promptClosed();
      await read('QR-2'); // Aziza is still holding her card up
      expect(await recorded(), 2);
      expect((cubit.state.prompt! as OutcomePrompt).outcome.member, _aziza);
    });
  });

  group('today list', () {
    test('a feed that ends is opened again and shows new entries', () {
      fakeAsync((async) {
        final repo = _FeedRepository();
        final cubit = TodayVisitsCubit(WatchVisitsOn(repo), FixedClock(tuesdayAfternoon))..start();
        async.flushMicrotasks();
        repo.feeds.last
          ..add([visitAt(tuesdayAfternoon)])
          ..addError(Exception('network down'))
          ..close();
        async.flushMicrotasks();
        expect(cubit.state.visits, hasLength(1), reason: 'last list stays on screen');

        async.elapse(TodayVisitsCubit.firstRetryAfter);
        expect(repo.feeds, hasLength(2));
        repo.feeds.last.add([visitAt(tuesdayAfternoon), visitAt(tuesdayAfternoon.add(const Duration(minutes: 5)))]);
        async.flushMicrotasks();
        expect(cubit.state.visits, hasLength(2));
        cubit.close();
      });
    });

    test('a device left on overnight switches to the new day', () {
      fakeAsync((async) {
        final repo = _FeedRepository();
        final clock = FixedClock(DateTime(2026, 12, 1, 23, 59, 30));
        final cubit = TodayVisitsCubit(WatchVisitsOn(repo), clock)..start();
        async.flushMicrotasks();
        repo.feeds.last.add([visitAt(DateTime(2026, 12, 1, 21))]);
        async.flushMicrotasks();

        clock.current = DateTime(2026, 12, 2, 0, 0, 30);
        async.elapse(TodayVisitsCubit.dayCheckEvery);
        expect(repo.days.last, DateTime(2026, 12, 2));
        expect(cubit.state.visits, isEmpty);
        cubit.close();
      });
    });
  });
}

/// Hands out one controllable live feed per subscription.
class _FeedRepository implements VisitRepository {
  final feeds = <StreamController<List<Visit>>>[];
  final days = <DateTime>[];

  @override
  Stream<List<Visit>> watchVisitsOn(DateTime day) {
    days.add(day);
    final feed = StreamController<List<Visit>>();
    feeds.add(feed);
    return feed.stream;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
