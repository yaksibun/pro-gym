import '../../../../core/result/result.dart';
import '../entities/subscription.dart';

abstract interface class SubscriptionRepository {
  Future<Result<List<Subscription>>> forMember(String memberId);

  Future<Result<Subscription>> create({
    required String memberId,
    required String planId,
    required DateTime startDate,
    required DateTime endDate,
  });
}
