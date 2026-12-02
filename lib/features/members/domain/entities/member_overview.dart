import 'package:equatable/equatable.dart';

import '../../../../core/time/date_x.dart';
import '../../../membership/domain/entities/plan.dart';
import 'member.dart';

/// A member with what the list needs: VIP end and last visit.
class MemberOverview extends Equatable {
  const MemberOverview({
    required this.member,
    this.vipUntil,
    this.lastVisitAt,
    this.telegramLinked = false,
    this.planType,
  });

  final Member member;

  /// Last paid VIP day; `null` if the member never had VIP.
  final DateTime? vipUntil;
  final DateTime? lastVisitAt;
  final bool telegramLinked;

  /// Plan of the latest subscription; `null` if the member never had one.
  final PlanType? planType;

  MemberStatus statusOn(DateTime today) => MemberStatus.of(vipUntil: vipUntil, today: today);

  @override
  List<Object?> get props => [member, vipUntil, lastVisitAt, telegramLinked, planType];
}

enum MemberStatusKind { vipActive, vipExpiring, vipExpired, daily }

/// The member's standing today, for chips and filters.
class MemberStatus extends Equatable {
  const MemberStatus(this.kind, {this.daysLeft});

  /// Same warning window as the check-in rules.
  static const expiringWithinDays = 3;

  factory MemberStatus.of({required DateTime? vipUntil, required DateTime today}) {
    if (vipUntil == null) return const MemberStatus(MemberStatusKind.daily);
    final left = today.dateOnly.daysUntil(vipUntil);
    if (left < 0) return const MemberStatus(MemberStatusKind.vipExpired);
    return MemberStatus(
      left <= expiringWithinDays ? MemberStatusKind.vipExpiring : MemberStatusKind.vipActive,
      daysLeft: left,
    );
  }

  final MemberStatusKind kind;
  final int? daysLeft;

  @override
  List<Object?> get props => [kind, daysLeft];
}
