import '../../features/membership/domain/entities/plan.dart';
import '../../features/schedule/domain/entities/work_schedule.dart';

/// Tariffs and hours used when the app runs without Supabase (data in
/// memory only). Same values as the starting data in `supabase/schema.sql`.
abstract final class DefaultSettings {
  static const plans = [
    Plan(id: 'daily', type: PlanType.daily, priceMale: 25000, priceFemale: 20000),
    Plan(id: 'monthly', type: PlanType.monthly, priceMale: 200000, priceFemale: 150000, durationDays: 30, visitsPerPeriod: 13),
    Plan(id: 'vip', type: PlanType.vip, priceMale: 300000, priceFemale: 200000, durationDays: 30),
  ];

  static const _hours = OpeningHours(opens: Duration(hours: 7), closes: Duration(hours: 22));

  /// Monday–Saturday 07:00–22:00, Sunday closed.
  static const schedule = WorkSchedule(
    weekly: {1: _hours, 2: _hours, 3: _hours, 4: _hours, 5: _hours, 6: _hours, 7: null},
  );
}
