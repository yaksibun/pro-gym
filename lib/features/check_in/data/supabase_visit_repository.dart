import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../../../core/time/gym_time.dart';
import '../domain/entities/visit.dart';
import '../domain/repositories/visit_repository.dart';

const checkInMethodCodes = {
  CheckInMethod.qrScan: 'qr_scan',
  CheckInMethod.search: 'search',
  CheckInMethod.kiosk: 'kiosk',
  CheckInMethod.gymQr: 'gym_qr',
};

const visitKindCodes = {
  VisitKind.vip: 'vip',
  VisitKind.monthly: 'monthly',
  VisitKind.daily: 'daily',
  VisitKind.trial: 'trial',
};

T _decode<T>(Map<T, String> codes, Object? value) => codes.entries.firstWhere((e) => e.value == value).key;

Visit visitFromRow(Map<String, dynamic> row) => Visit(
      id: row['id'] as String,
      memberId: row['member_id'] as String?,
      memberName: row['member_name'] as String?,
      kind: _decode(visitKindCodes, row['kind']),
      method: _decode(checkInMethodCodes, row['method']),
      at: GymTime.parse(row['visited_at'] as String),
      isRepeat: row['is_repeat'] as bool? ?? false,
      subscriptionId: row['subscription_id'] as String?,
    );

class SupabaseVisitRepository implements VisitRepository {
  const SupabaseVisitRepository(this._db);

  final SupabaseClient _db;

  static const _columns = 'id, member_id, member_name, kind, method, visited_at, is_repeat, subscription_id';

  @override
  Future<Result<List<Visit>>> visitsOn(DateTime day, {String? memberId}) async {
    var query = _db.from('visits').select(_columns).eq('visit_date', DbDate.encode(day));
    if (memberId != null) query = query.eq('member_id', memberId);
    final result = await guard(() => query.order('visited_at', ascending: false));
    return result.map((rows) => rows.map(visitFromRow).toList());
  }

  @override
  Future<Result<List<Visit>>> recentForMember(String memberId, {int limit = 20}) async => (await guard(
        () => _db
            .from('visits')
            .select(_columns)
            .eq('member_id', memberId)
            .order('visited_at', ascending: false)
            .limit(limit),
      ))
          .map((rows) => rows.map(visitFromRow).toList());

  @override
  Future<Result<List<Visit>>> since(DateTime from) async => (await guard(
        () => _db
            .from('visits')
            .select(_columns)
            .gte('visited_at', GymTime.encode(from))
            .order('visited_at', ascending: false)
            .limit(5000),
      ))
          .map((rows) => rows.map(visitFromRow).toList());

  /// Live via Supabase Realtime, so every device sees new entries at once.
  @override
  Stream<List<Visit>> watchVisitsOn(DateTime day) => _db
      .from('visits')
      .stream(primaryKey: ['id'])
      .eq('visit_date', DbDate.encode(day))
      .order('visited_at')
      .map((rows) => rows.map(visitFromRow).toList());

  @override
  Future<Result<Visit>> add({
    required VisitKind kind,
    required CheckInMethod method,
    required DateTime at,
    String? memberId,
    String? memberName,
    bool isRepeat = false,
    String? subscriptionId,
  }) =>
      guard(() async {
        final row = await _db
            .from('visits')
            .insert({
              'member_id': memberId,
              'member_name': memberName,
              'kind': visitKindCodes[kind],
              'method': checkInMethodCodes[method],
              'visited_at': GymTime.encode(at),
              'visit_date': DbDate.encode(at),
              'is_repeat': isRepeat,
              'subscription_id': ?subscriptionId,
            })
            .select(_columns)
            .single();
        return visitFromRow(row);
      });

  @override
  Future<Result<Map<String, int>>> usedBySubscriptions(List<String> subscriptionIds) async {
    final result = await guard(
      () => _db
          .from('visits')
          .select('subscription_id')
          .inFilter('subscription_id', subscriptionIds)
          .eq('is_repeat', false),
    );
    return result.map((rows) {
      final used = {for (final id in subscriptionIds) id: 0};
      for (final row in rows) {
        final id = row['subscription_id'] as String;
        used[id] = (used[id] ?? 0) + 1;
      }
      return used;
    });
  }

  @override
  Future<Result<void>> remove(String visitId) async {
    final result = await guard(() => _db.from('visits').delete().eq('id', visitId).select('id'));
    return switch (result) {
      Ok(value: final rows) when rows.isEmpty => Err(NotFoundFailure('visit $visitId')),
      Ok() => const Ok(null),
      Err(:final failure) => Err(failure),
    };
  }
}
