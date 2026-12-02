import '../../../../core/result/result.dart';
import '../../../members/domain/repositories/member_repository.dart';
import '../entities/check_in_outcome.dart';
import '../entities/visit.dart';
import 'check_in_member.dart';

/// QR flow: resolve the scanned code to a member, then check them in.
/// An unknown code comes back as a `NotFoundFailure`.
class CheckInByCode {
  const CheckInByCode({required this._members, required this._checkInMember});

  final MemberRepository _members;
  final CheckInMember _checkInMember;

  Future<Result<CheckInOutcome>> call(String code, {required CheckInMethod method}) async {
    final member = await _members.getByCode(code.trim());
    return member.flatMap((m) => _checkInMember.checkIn(m, method: method));
  }
}
