import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../domain/entities/plan.dart';
import '../domain/entities/subscription.dart';
import '../domain/repositories/plan_repository.dart';
import '../domain/repositories/subscription_repository.dart';

class InMemoryPlanRepository implements PlanRepository {
  InMemoryPlanRepository(List<Plan> plans) : _plans = [...plans];

  final List<Plan> _plans;

  @override
  Future<Result<List<Plan>>> getAll() async => Ok(List.unmodifiable(_plans));

  @override
  Future<Result<Plan>> save(Plan plan) async {
    final index = _plans.indexWhere((p) => p.id == plan.id);
    if (index < 0) return Err(NotFoundFailure('plan ${plan.id}'));
    _plans[index] = plan;
    return Ok(plan);
  }
}

class InMemorySubscriptionRepository implements SubscriptionRepository {
  InMemorySubscriptionRepository([Iterable<Subscription> seed = const []]) : _items = [...seed];

  final List<Subscription> _items;
  int _sequence = 0;

  List<Subscription> get all => List.unmodifiable(_items);

  @override
  Future<Result<List<Subscription>>> forMember(String memberId) async =>
      Ok(_items.where((s) => s.memberId == memberId).toList());

  @override
  Future<Result<Subscription>> create({
    required String memberId,
    required String planId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final subscription = Subscription(
      id: 'sub-new-${++_sequence}',
      memberId: memberId,
      planId: planId,
      startDate: startDate,
      endDate: endDate,
    );
    _items.add(subscription);
    return Ok(subscription);
  }
}
