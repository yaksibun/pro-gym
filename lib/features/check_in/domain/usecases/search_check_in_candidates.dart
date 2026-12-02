import '../../../../core/result/result.dart';
import '../../../members/domain/repositories/member_repository.dart';
import '../entities/check_in_outcome.dart';
import '../services/access_evaluator.dart';

/// Search for the reception screen: each hit carries its access status,
/// so the admin sees "VIP · 23 kun qoldi" or "VIP tugagan" before tapping.
class SearchCheckInCandidates {
  const SearchCheckInCandidates({required this._members, required this._evaluator});

  final MemberRepository _members;
  final AccessEvaluator _evaluator;

  static const minQueryLength = 2;

  Future<Result<List<CheckInCandidate>>> call(String query) async {
    final q = query.trim();
    if (q.length < minQueryLength) return const Ok([]);

    final found = await _members.search(q);
    return found.flatMap((members) async {
      final candidates = <CheckInCandidate>[];
      for (final member in members) {
        final decision = await _evaluator.evaluate(member);
        if (decision case Err(:final failure)) return Err(failure);
        candidates.add(CheckInCandidate(member: member, decision: decision.valueOrNull!));
      }
      return Ok(candidates);
    });
  }
}
