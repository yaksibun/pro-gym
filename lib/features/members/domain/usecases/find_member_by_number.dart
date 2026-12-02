import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../entities/member.dart';
import '../repositories/member_repository.dart';

/// Kiosk lookup: the member types their unique member number. Numbers never
/// repeat, so a full number finds one member or none.
class FindMemberByNumber {
  const FindMemberByNumber(this._members);

  final MemberRepository _members;

  static const length = 4;

  Future<Result<Member>> call(String digits) {
    final number = int.tryParse(digits);
    if (digits.length != length || number == null) {
      return Future.value(const Err(ValidationFailure(ValidationReason.memberNumberInvalid)));
    }
    return _members.findByNumber(number);
  }
}
