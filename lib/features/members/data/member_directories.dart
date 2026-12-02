import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../../../core/time/gym_time.dart';
import '../../check_in/data/in_memory_visit_repository.dart';
import '../../membership/data/in_memory_membership_repositories.dart';
import '../../membership/domain/entities/plan.dart';
import '../domain/entities/member_overview.dart';
import '../domain/repositories/member_directory_repository.dart';
import 'in_memory_member_repository.dart';
import 'supabase_member_repository.dart';

MemberOverview memberOverviewFromRow(Map<String, dynamic> row) => MemberOverview(
      member: memberFromRow(row),
      vipUntil: row['vip_until'] == null ? null : DbDate.decode(row['vip_until']),
      lastVisitAt: row['last_visit_at'] == null ? null : GymTime.parse(row['last_visit_at'] as String),
      telegramLinked: row['telegram_linked'] as bool? ?? false,
      planType: switch (row['plan_type']) {
        'vip' => PlanType.vip,
        'monthly' => PlanType.monthly,
        _ => null,
      },
    );

/// Reads the `member_overview` view (supabase/members_admins.sql).
class SupabaseMemberDirectory implements MemberDirectoryRepository {
  const SupabaseMemberDirectory(this._db);

  final SupabaseClient _db;

  @override
  Future<Result<List<MemberOverview>>> list() async => (await guard(
        () => _db
            .from('member_overview')
            .select('id, full_name, phone, code, member_no, gender, vip_until, last_visit_at, telegram_linked, plan_type')
            .order('full_name'),
      ))
          .map((rows) => rows.map(memberOverviewFromRow).toList());
}

/// Same list computed from the in-memory stores.
class InMemoryMemberDirectory implements MemberDirectoryRepository {
  const InMemoryMemberDirectory(this._members, this._subscriptions, this._visits);

  final InMemoryMemberRepository _members;
  final InMemorySubscriptionRepository _subscriptions;
  final InMemoryVisitRepository _visits;

  @override
  Future<Result<List<MemberOverview>>> list() async {
    DateTime? latest(Iterable<DateTime> dates) =>
        dates.isEmpty ? null : dates.reduce((a, b) => a.isAfter(b) ? a : b);
    final list = [
      for (final m in _members.all)
        MemberOverview(
          member: m,
          vipUntil: latest(_subscriptions.all.where((s) => s.memberId == m.id).map((s) => s.endDate)),
          lastVisitAt: latest(_visits.all.where((v) => v.memberId == m.id).map((v) => v.at)),
        ),
    ]..sort((a, b) => a.member.fullName.compareTo(b.member.fullName));
    return Ok(list);
  }
}
