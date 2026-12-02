import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../domain/entities/plan.dart';
import '../domain/entities/subscription.dart';
import '../domain/repositories/plan_repository.dart';
import '../domain/repositories/subscription_repository.dart';

Plan planFromRow(Map<String, dynamic> row) => Plan(
      id: row['id'] as String,
      type: switch (row['type'] as String) {
        'vip' => PlanType.vip,
        'monthly' => PlanType.monthly,
        _ => PlanType.daily,
      },
      // `price` is the men's price (kept for older app versions).
      priceMale: row['price'] as int,
      priceFemale: row['price_female'] as int? ?? row['price'] as int,
      durationDays: row['duration_days'] as int?,
      visitsPerDay: row['visits_per_day'] as int?,
      visitsPerPeriod: row['visits_per_period'] as int?,
      allowedWeekdays: ((row['allowed_weekdays'] as List?) ?? const [1, 2, 3, 4, 5, 6, 7])
          .map((d) => d as int)
          .toSet(),
    );

Subscription subscriptionFromRow(Map<String, dynamic> row) => Subscription(
      id: row['id'] as String,
      memberId: row['member_id'] as String,
      planId: row['plan_id'] as String,
      startDate: DbDate.decode(row['start_date']),
      endDate: DbDate.decode(row['end_date']),
    );

class SupabasePlanRepository implements PlanRepository {
  const SupabasePlanRepository(this._db);

  final SupabaseClient _db;

  @override
  Future<Result<List<Plan>>> getAll() async =>
      (await guard(() => _db.from('plans').select())).map((rows) => rows.map(planFromRow).toList());

  @override
  Future<Result<Plan>> save(Plan plan) => guard(() async {
        final row = await _db
            .from('plans')
            .update({
              'price': plan.priceMale,
              'price_female': plan.priceFemale,
              'duration_days': plan.durationDays,
              'visits_per_day': plan.visitsPerDay,
              'visits_per_period': plan.visitsPerPeriod,
              'allowed_weekdays': (plan.allowedWeekdays.toList()..sort()),
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            })
            .eq('id', plan.id)
            .select()
            .single();
        return planFromRow(row);
      });
}

class SupabaseSubscriptionRepository implements SubscriptionRepository {
  const SupabaseSubscriptionRepository(this._db);

  final SupabaseClient _db;

  static const _columns = 'id, member_id, plan_id, start_date, end_date';

  @override
  Future<Result<List<Subscription>>> forMember(String memberId) async => (await guard(
        () => _db.from('subscriptions').select(_columns).eq('member_id', memberId).order('start_date'),
      ))
          .map((rows) => rows.map(subscriptionFromRow).toList());

  @override
  Future<Result<Subscription>> create({
    required String memberId,
    required String planId,
    required DateTime startDate,
    required DateTime endDate,
  }) =>
      guard(() async {
        final row = await _db
            .from('subscriptions')
            .insert({
              'member_id': memberId,
              'plan_id': planId,
              'start_date': DbDate.encode(startDate),
              'end_date': DbDate.encode(endDate),
            })
            .select(_columns)
            .single();
        return subscriptionFromRow(row);
      });
}
