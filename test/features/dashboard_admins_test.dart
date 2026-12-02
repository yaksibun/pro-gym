import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/error/failure.dart';
import 'package:pro_gym/core/result/result.dart';
import 'package:pro_gym/core/time/date_x.dart';
import 'package:pro_gym/features/admins/domain/admins_repository.dart';
import 'package:pro_gym/features/admins/presentation/admins_cubit.dart';
import 'package:pro_gym/features/auth/domain/entities/admin_user.dart';
import 'package:pro_gym/features/check_in/data/in_memory_visit_repository.dart';
import 'package:pro_gym/features/check_in/domain/entities/visit.dart';
import 'package:pro_gym/features/dashboard/domain/get_dashboard.dart';
import 'package:pro_gym/features/members/data/in_memory_member_repository.dart';
import 'package:pro_gym/features/members/data/member_directories.dart';
import 'package:pro_gym/features/members/domain/entities/member.dart';
import 'package:pro_gym/features/membership/data/in_memory_membership_repositories.dart';
import 'package:pro_gym/features/payments/data/in_memory_payment_repository.dart';
import 'package:pro_gym/features/payments/domain/entities/payment.dart';
import 'package:pro_gym/features/schedule/data/in_memory_schedule_repository.dart';

import '../helpers/fixtures.dart';

class _FakeAdmins implements AdminsRepository {
  _FakeAdmins(this.admins);

  List<AdminUser> admins;
  bool failNextUpdate = false;

  @override
  Future<Result<List<AdminUser>>> list() async => Ok(admins);

  @override
  Future<Result<void>> create({
    required String email,
    required String password,
    required String fullName,
    required Set<AdminPermission> permissions,
  }) async {
    if (admins.any((a) => a.email == email)) return const Err(ValidationFailure(ValidationReason.emailTaken));
    admins = [...admins, AdminUser(id: 'new', fullName: fullName, email: email, permissions: permissions)];
    return const Ok(null);
  }

  @override
  Future<Result<void>> updatePermissions(String userId, Set<AdminPermission> permissions) async {
    if (failNextUpdate) return const Err(StorageFailure('offline'));
    admins = [for (final a in admins) a.id == userId ? AdminUser(id: a.id, fullName: a.fullName, permissions: permissions) : a];
    return const Ok(null);
  }

  @override
  Future<Result<void>> setPassword(String userId, String password) async => const Ok(null);

  @override
  Future<Result<void>> delete(String userId) async {
    admins = admins.where((a) => a.id != userId).toList();
    return const Ok(null);
  }
}

void main() {
  group('GetDashboard', () {
    test('counts today, the week, active and expiring VIP, and revenue', () async {
      const a = Member(id: 'a', fullName: 'Jasur', phone: '998901234567', code: 'A');
      const b = Member(id: 'b', fullName: 'Jahongir', phone: '998935512014', code: 'B');
      final members = InMemoryMemberRepository(const [a, b]);
      final subs = InMemorySubscriptionRepository([
        vipEndingIn(20, memberId: 'a', id: 's1'),
        vipEndingIn(2, memberId: 'b', id: 's2'),
      ]);
      final visits = InMemoryVisitRepository([
        visitAt(DateTime(2026, 12, 1, 9)),
        visitAt(DateTime(2026, 12, 1, 12), kind: VisitKind.daily),
        visitAt(DateTime(2026, 12, 1, 13), isRepeat: true),
        visitAt(DateTime(2026, 11, 30, 18)),
        visitAt(DateTime(2026, 11, 20, 18)), // outside the 7 days
      ]);
      final payments = InMemoryPaymentRepository();
      await payments.add(amount: 30000, method: PaymentMethod.cash, purpose: PaymentPurpose.dailyPass, paidAt: DateTime(2026, 12, 1, 12));
      await payments.add(amount: 350000, method: PaymentMethod.click, purpose: PaymentPurpose.vipRenewal, paidAt: DateTime(2026, 12, 1, 10), memberId: 'b');
      await payments.add(amount: 30000, method: PaymentMethod.cash, purpose: PaymentPurpose.dailyPass, paidAt: DateTime(2026, 11, 30, 10));

      final data = (await GetDashboard(
        visits: visits,
        payments: payments,
        members: InMemoryMemberDirectory(members, subs, visits),
        schedule: InMemoryScheduleRepository(schedule),
        clock: FixedClock(tuesdayAfternoon),
      )())
          .valueOrNull!;

      expect(data.visitsTotal, 2, reason: 'the repeat entry is not a new visit');
      expect(data.visitsVip, 1);
      expect(data.visitsDaily, 1);
      expect(data.week, hasLength(7));
      expect(data.week.last.day, tuesdayAfternoon.dateOnly);
      expect(data.week.last.count, 2);
      expect(data.week[5].count, 1, reason: 'Monday 30 November');
      expect(data.week.where((d) => d.closed).map((d) => d.day.weekday), [DateTime.sunday]);
      expect(data.activeVip, 2);
      expect(data.expiring.map((m) => m.member.id), ['b']);
      expect(data.revenueToday, 380000, reason: 'yesterday is not counted');
      expect(data.revenueDaily, 30000);
      expect(data.revenueVip, 350000);
    });
  });

  group('AdminsCubit', () {
    const owner = AdminUser(id: 'o', fullName: 'Zal egasi', isSuper: true);
    const aziza = AdminUser(id: 'z', fullName: 'Aziza', email: 'aziza@x.uz', permissions: {AdminPermission.checkIn});
    late _FakeAdmins repo;
    late AdminsCubit cubit;

    setUp(() async {
      repo = _FakeAdmins([owner, aziza]);
      cubit = AdminsCubit(
        list: ListAdmins(repo),
        create: CreateAdmin(repo),
        updatePermissions: UpdateAdminPermissions(repo),
        setPassword: SetAdminPassword(repo),
        delete: DeleteAdmin(repo),
      );
      await cubit.load();
    });

    tearDown(() => cubit.close());

    test('a permission switch is saved', () async {
      await cubit.togglePermission(aziza, AdminPermission.vipSell, true);
      expect(repo.admins.last.permissions, {AdminPermission.checkIn, AdminPermission.vipSell});
      expect(cubit.state.admins.last.can(AdminPermission.vipSell), isTrue);
    });

    test('a failed save puts the switch back', () async {
      repo.failNextUpdate = true;
      await cubit.togglePermission(aziza, AdminPermission.vipSell, true);
      expect(cubit.state.admins.last.can(AdminPermission.vipSell), isFalse);
      expect(cubit.state.failure, isA<StorageFailure>());
    });

    test('new admin: checks the input, then appears in the list', () async {
      expect(await cubit.create(email: 'bad', password: 'secret1', fullName: 'Rustam', permissions: {}),
          const ValidationFailure(ValidationReason.emailInvalid));
      expect(await cubit.create(email: 'r@x.uz', password: '123', fullName: 'Rustam', permissions: {}),
          const ValidationFailure(ValidationReason.passwordShort));
      expect(await cubit.create(email: 'aziza@x.uz', password: 'secret1', fullName: 'Aziza 2', permissions: {}),
          const ValidationFailure(ValidationReason.emailTaken));

      expect(await cubit.create(email: ' R@x.uz ', password: 'secret1', fullName: 'Rustam', permissions: AdminsCubit.receptionPermissions), isNull);
      expect(cubit.state.admins.map((a) => a.fullName), ['Zal egasi', 'Aziza', 'Rustam']);
      expect(repo.admins.last.email, 'r@x.uz');
    });

    test('deleting removes the admin', () async {
      expect(await cubit.delete('z'), isNull);
      expect(cubit.state.admins.map((a) => a.id), ['o']);
    });
  });
}
