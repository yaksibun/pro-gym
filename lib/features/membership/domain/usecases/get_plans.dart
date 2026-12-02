import '../../../../core/result/result.dart';
import '../entities/plan.dart';
import '../repositories/plan_repository.dart';

class GetPlans {
  const GetPlans(this._plans);

  final PlanRepository _plans;

  Future<Result<List<Plan>>> call() => _plans.getAll();
}
