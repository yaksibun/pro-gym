import 'package:pro_gym/core/time/app_clock.dart';
import 'package:pro_gym/core/time/date_x.dart';
import 'package:pro_gym/features/check_in/domain/entities/visit.dart';
import 'package:pro_gym/features/members/domain/entities/member.dart';
import 'package:pro_gym/features/membership/domain/entities/plan.dart';
import 'package:pro_gym/features/membership/domain/entities/subscription.dart';
import 'package:pro_gym/features/schedule/domain/entities/work_schedule.dart';

class FixedClock implements AppClock {
  FixedClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

/// Tuesday, 1 December 2026, 14:30.
final tuesdayAfternoon = DateTime(2026, 12, 1, 14, 30);

const dailyPlan = Plan(id: 'daily', type: PlanType.daily, priceMale: 30000, priceFemale: 25000);
const monthlyPlan = Plan(
  id: 'monthly',
  type: PlanType.monthly,
  priceMale: 200000,
  priceFemale: 150000,
  durationDays: 30,
  visitsPerPeriod: 13,
);
const vipPlan = Plan(id: 'vip', type: PlanType.vip, priceMale: 350000, priceFemale: 250000, durationDays: 30);
const plans = [dailyPlan, monthlyPlan, vipPlan];

const _hours = OpeningHours(opens: Duration(hours: 7), closes: Duration(hours: 22));
const schedule = WorkSchedule(
  weekly: {1: _hours, 2: _hours, 3: _hours, 4: _hours, 5: _hours, 6: _hours, 7: null},
);

const jasur = Member(
  id: 'm1',
  fullName: 'Jasur Karimov',
  phone: '998901234567',
  code: 'QR-1',
  number: 1027,
  gender: Gender.male,
);

/// A 30-day VIP subscription with [daysLeft] days left on [today].
Subscription vipEndingIn(int daysLeft, {DateTime? today, String memberId = 'm1', String planId = 'vip', String id = 's1'}) {
  final end = (today ?? tuesdayAfternoon).dateOnly.addDays(daysLeft);
  return Subscription(id: id, memberId: memberId, planId: planId, startDate: end.addDays(-29), endDate: end);
}

Visit visitAt(DateTime at, {VisitKind kind = VisitKind.vip, bool isRepeat = false}) => Visit(
      id: 'v-${at.millisecondsSinceEpoch}',
      memberId: 'm1',
      memberName: 'Jasur Karimov',
      kind: kind,
      method: CheckInMethod.qrScan,
      at: at,
      isRepeat: isRepeat,
    );
