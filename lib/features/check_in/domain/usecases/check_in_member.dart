import '../../../../core/result/result.dart';
import '../../../../core/time/app_clock.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/repositories/member_repository.dart';
import '../entities/access_decision.dart';
import '../entities/check_in_outcome.dart';
import '../entities/visit.dart';
import '../repositories/visit_repository.dart';
import '../services/access_evaluator.dart';

/// Evaluates a member and records the entry when the rules allow it.
///
/// With [override] an admin can let the member in anyway, but only for
/// decisions that allow it ([AccessDecision.adminCanOverride]); decisions
/// that need a payment are never bypassed here.
class CheckInMember {
  const CheckInMember({
    required this._members,
    required this._evaluator,
    required this._visits,
    required this._clock,
  });

  final MemberRepository _members;
  final AccessEvaluator _evaluator;
  final VisitRepository _visits;
  final AppClock _clock;

  Future<Result<CheckInOutcome>> call({
    required String memberId,
    required CheckInMethod method,
    bool override = false,
  }) async {
    final member = await _members.getById(memberId);
    return member.flatMap((m) => checkIn(m, method: method, override: override));
  }

  Future<Result<CheckInOutcome>> checkIn(
    Member member, {
    required CheckInMethod method,
    bool override = false,
  }) async {
    final decision = await _evaluator.evaluate(member);
    return decision.flatMap((d) async {
      final admit = d.grantsEntry || (override && d.adminCanOverride);
      if (!admit) {
        return Ok(CheckInOutcome(member: member, decision: d, method: method));
      }
      final visit = await _visits.add(
        kind: d.visitKind,
        method: method,
        at: _clock.now(),
        memberId: member.id,
        memberName: member.fullName,
        isRepeat: d is AlreadyCheckedIn,
        subscriptionId: d.subscriptionId,
      );
      return visit.map((v) => CheckInOutcome(member: member, decision: d, method: method, visit: v));
    });
  }
}
