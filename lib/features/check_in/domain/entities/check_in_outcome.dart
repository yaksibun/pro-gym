import 'package:equatable/equatable.dart';

import '../../../members/domain/entities/member.dart';
import 'access_decision.dart';
import 'visit.dart';

/// Result of trying to check a member in.
class CheckInOutcome extends Equatable {
  const CheckInOutcome({
    required this.member,
    required this.decision,
    required this.method,
    this.visit,
  });

  final Member member;
  final AccessDecision decision;
  final CheckInMethod method;

  /// The recorded entry; `null` when the admin still has to act.
  final Visit? visit;

  bool get isRecorded => visit != null;

  CheckInOutcome copyWith({AccessDecision? decision, Visit? visit, bool clearVisit = false}) =>
      CheckInOutcome(
        member: member,
        decision: decision ?? this.decision,
        method: method,
        visit: clearVisit ? null : (visit ?? this.visit),
      );

  @override
  List<Object?> get props => [member, decision, method, visit];
}

/// A search hit with its current access status, for the result list.
class CheckInCandidate extends Equatable {
  const CheckInCandidate({required this.member, required this.decision});

  final Member member;
  final AccessDecision decision;

  @override
  List<Object?> get props => [member, decision];
}
