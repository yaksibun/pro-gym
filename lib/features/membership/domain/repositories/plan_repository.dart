import '../../../../core/result/result.dart';
import '../../../members/domain/entities/member.dart';
import '../entities/plan.dart';

abstract interface class PlanRepository {
  Future<Result<List<Plan>>> getAll();

  /// Updates an existing plan (matched by id).
  Future<Result<Plan>> save(Plan plan);
}

extension PlanListX on List<Plan> {
  Plan? ofType(PlanType type) {
    for (final p in this) {
      if (p.type == type) return p;
    }
    return null;
  }

  Plan? byId(String id) {
    for (final p in this) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Prices of every plan for a member of [gender].
  PriceOffer offerFor(Gender? gender) => PriceOffer(
        daily: ofType(PlanType.daily)?.priceFor(gender) ?? 0,
        monthly: ofType(PlanType.monthly)?.priceFor(gender) ?? 0,
        vip: ofType(PlanType.vip)?.priceFor(gender) ?? 0,
        available: {for (final p in this) p.type},
      );
}
