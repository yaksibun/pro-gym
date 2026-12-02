import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../entities/plan.dart';
import '../repositories/plan_repository.dart';

/// Saves a tariff after checking it makes sense.
class SavePlan {
  const SavePlan(this._plans);

  final PlanRepository _plans;

  static ValidationReason? validate(Plan plan) {
    if (plan.priceMale <= 0 || plan.priceFemale <= 0) return ValidationReason.priceInvalid;
    if (plan.isSubscription && (plan.durationDays ?? 0) < 1) return ValidationReason.durationInvalid;
    if (plan.type == PlanType.monthly && (plan.visitsPerPeriod ?? 0) < 1) return ValidationReason.visitsInvalid;
    if (plan.allowedWeekdays.isEmpty) return ValidationReason.weekdaysEmpty;
    return null;
  }

  Future<Result<Plan>> call(Plan plan) async {
    final problem = validate(plan);
    if (problem != null) return Err(ValidationFailure(problem));
    return _plans.save(plan);
  }
}
