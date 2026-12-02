import '../../../../core/result/result.dart';
import '../entities/payment.dart';

abstract interface class PaymentRepository {
  Future<Result<Payment>> add({
    required int amount,
    required PaymentMethod method,
    required PaymentPurpose purpose,
    required DateTime paidAt,
    String? memberId,
  });

  /// A member's latest payments, newest first.
  Future<Result<List<Payment>>> forMember(String memberId, {int limit = 20});

  /// Every payment from [from] (inclusive) to now, for reports.
  Future<Result<List<Payment>>> since(DateTime from);
}
