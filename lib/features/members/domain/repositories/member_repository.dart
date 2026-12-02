import '../../../../core/result/result.dart';
import '../entities/member.dart';

abstract interface class MemberRepository {
  Future<Result<Member>> getById(String id);

  /// Looks a member up by the value scanned from their QR code.
  Future<Result<Member>> getByCode(String code);

  /// Case-insensitive match on the name, on phone digits or on the member number.
  Future<Result<List<Member>>> search(String query, {int limit = 5});

  /// The member with this unique number (kiosk lookup).
  Future<Result<Member>> findByNumber(int number);

  /// The member with this phone (digits with country code); phones are unique.
  Future<Result<Member>> findByPhone(String phone);

  Future<Result<Member>> create({required String fullName, required String phone, required Gender gender});

  Future<Result<Member>> update({
    required String id,
    required String fullName,
    required String phone,
    required Gender gender,
  });
}
