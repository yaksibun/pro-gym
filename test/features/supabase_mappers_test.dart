import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/features/check_in/data/supabase_visit_repository.dart';
import 'package:pro_gym/features/check_in/domain/entities/visit.dart';
import 'package:pro_gym/features/members/data/supabase_member_repository.dart';
import 'package:pro_gym/features/membership/data/supabase_membership_repositories.dart';
import 'package:pro_gym/features/membership/domain/entities/plan.dart';
import 'package:pro_gym/features/payments/data/supabase_payment_repository.dart';
import 'package:pro_gym/features/payments/domain/entities/payment.dart';
import 'package:pro_gym/features/schedule/data/supabase_schedule_repository.dart';

/// Rows shaped exactly as PostgREST returns them for supabase/schema.sql.
void main() {
  test('member row', () {
    final m = memberFromRow({'id': 'u1', 'full_name': 'Jasur Karimov', 'phone': '998901234567', 'code': 'PG-ABC'});
    expect([m.id, m.fullName, m.phone, m.code], ['u1', 'Jasur Karimov', '998901234567', 'PG-ABC']);
  });

  test('plan rows', () {
    final vip = planFromRow({
      'id': 'vip',
      'type': 'vip',
      'price': 350000,
      'duration_days': 30,
      'visits_per_day': 1,
      'allowed_weekdays': [1, 2, 3, 4, 5, 6],
    });
    expect(vip.type, PlanType.vip);
    expect(vip.durationDays, 30);
    expect(vip.allowedWeekdays, {1, 2, 3, 4, 5, 6});

    final daily = planFromRow({'id': 'daily', 'type': 'daily', 'price': 30000, 'duration_days': null, 'visits_per_day': null});
    expect(daily.type, PlanType.daily);
    expect(daily.visitsPerDay, isNull, reason: 'null means unlimited');
    expect(daily.allowedWeekdays, hasLength(7));
  });

  test('subscription dates are calendar days', () {
    final s = subscriptionFromRow({
      'id': 's1',
      'member_id': 'u1',
      'plan_id': 'vip',
      'start_date': '2026-11-25',
      'end_date': '2026-12-24',
    });
    expect(s.startDate, DateTime(2026, 11, 25));
    expect(s.endDate, DateTime(2026, 12, 24));
  });

  test('schedule: null hours mean closed, special days override', () {
    final schedule = scheduleFromRows(
      [
        {'weekday': 2, 'opens': '07:00:00', 'closes': '22:00:00'},
        {'weekday': 7, 'opens': null, 'closes': null},
      ],
      [
        {'date': '2026-12-31', 'opens': '07:00:00', 'closes': '18:00:00', 'note': 'Qisqa kun'},
      ],
    );
    expect(schedule.isOpenAt(DateTime(2026, 12, 1, 21, 59)), isTrue);
    expect(schedule.isOpenAt(DateTime(2026, 12, 1, 22, 0)), isFalse);
    expect(schedule.isOpenAt(DateTime(2026, 12, 6, 12)), isFalse, reason: 'Sunday');
    expect(schedule.isOpenAt(DateTime(2026, 12, 31, 19)), isFalse, reason: 'short day');
  });

  test('visit row: enums and UTC timestamp become local', () {
    final v = visitFromRow({
      'id': 'v1',
      'member_id': 'u1',
      'member_name': 'Jasur Karimov',
      'kind': 'vip',
      'method': 'gym_qr',
      'visited_at': '2026-12-01T09:32:00+00:00',
      'is_repeat': true,
    });
    expect(v.kind, VisitKind.vip);
    expect(v.method, CheckInMethod.gymQr);
    expect(v.at, DateTime.utc(2026, 12, 1, 9, 32).toLocal());
    expect(v.isRepeat, isTrue);
  });

  test('payment row', () {
    final p = paymentFromRow({
      'id': 'p1',
      'member_id': null,
      'amount': 30000,
      'method': 'payme',
      'purpose': 'daily_pass',
      'paid_at': '2026-12-01T09:32:00Z',
    });
    expect(p.memberId, isNull);
    expect(p.method, PaymentMethod.payme);
    expect(p.purpose, PaymentPurpose.dailyPass);
  });

  test('every enum value has a database code', () {
    expect(checkInMethodCodes.keys, containsAll(CheckInMethod.values));
    expect(visitKindCodes.keys, containsAll(VisitKind.values));
    expect(paymentMethodCodes.keys, containsAll(PaymentMethod.values));
    expect(paymentPurposeCodes.keys, containsAll(PaymentPurpose.values));
  });
}
