import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/time/app_clock.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/repositories/member_repository.dart';
import '../../../members/domain/usecases/ensure_phone_free.dart';
import '../../../members/domain/value_objects/phone_number.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/repositories/plan_repository.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../../payments/domain/repositories/payment_repository.dart';
import '../entities/visit.dart';
import '../repositories/visit_repository.dart';

class DailyPassSale extends Equatable {
  const DailyPassSale({required this.visit, required this.payment, this.member});

  final Member? member;
  final Visit visit;
  final Payment payment;

  @override
  List<Object?> get props => [member, visit, payment];
}

/// Takes payment for one daily entry and records the visit.
///
/// The visitor can be an existing member ([memberId]), a new person saved
/// as a member ([saveAsMember] with name and phone), or anonymous.
class SellDailyPass {
  const SellDailyPass({
    required this._members,
    required this._plans,
    required this._payments,
    required this._visits,
    required this._clock,
  });

  final MemberRepository _members;
  final PlanRepository _plans;
  final PaymentRepository _payments;
  final VisitRepository _visits;
  final AppClock _clock;

  Future<Result<DailyPassSale>> call({
    required PaymentMethod paymentMethod,
    required CheckInMethod checkInMethod,
    String? memberId,
    String? fullName,
    String? phone,
    Gender? gender,
    bool saveAsMember = false,
  }) async {
    final plans = await _plans.getAll();
    final dailyPlan = plans.valueOrNull?.ofType(PlanType.daily);
    if (plans case Err(:final failure)) return Err(failure);
    if (dailyPlan == null) return const Err(UnexpectedFailure('No daily plan configured'));

    final memberResult = await _resolveMember(memberId, fullName, phone, gender, saveAsMember);
    if (memberResult case Err(:final failure)) return Err(failure);
    final member = memberResult.valueOrNull;

    final now = _clock.now();
    final payment = await _payments.add(
      amount: dailyPlan.priceFor(member?.gender ?? gender),
      method: paymentMethod,
      purpose: PaymentPurpose.dailyPass,
      paidAt: now,
      memberId: member?.id,
    );
    return payment.flatMap((p) async {
      final trimmedName = fullName?.trim();
      final visit = await _visits.add(
        kind: VisitKind.daily,
        method: checkInMethod,
        at: now,
        memberId: member?.id,
        memberName: member?.fullName ?? ((trimmedName?.isEmpty ?? true) ? null : trimmedName),
      );
      return visit.map((v) => DailyPassSale(member: member, visit: v, payment: p));
    });
  }

  Future<Result<Member?>> _resolveMember(
    String? memberId,
    String? fullName,
    String? phone,
    Gender? gender,
    bool saveAsMember,
  ) async {
    if (memberId != null) return _members.getById(memberId);
    if (!saveAsMember) return const Ok(null);

    final name = fullName?.trim() ?? '';
    if (name.isEmpty) return const Err(ValidationFailure(ValidationReason.nameRequired));
    final digits = PhoneNumber.normalize(phone);
    if (digits == null) return const Err(ValidationFailure(ValidationReason.phoneInvalid));
    if (gender == null) return const Err(ValidationFailure(ValidationReason.genderRequired));
    final taken = await phoneTakenBy(_members, digits);
    if (taken != null) return Err(taken);
    return _members.create(fullName: name, phone: digits, gender: gender);
  }
}
