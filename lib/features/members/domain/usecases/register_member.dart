import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/usecases/sell_subscription.dart';
import '../../../payments/domain/entities/payment.dart';
import '../entities/member.dart';
import '../repositories/member_repository.dart';
import '../value_objects/phone_number.dart';
import 'ensure_phone_free.dart';

/// Adds a new member. With a monthly or VIP [plan] the first period is sold
/// at once, so [paymentMethod] is required then; `null` = pays per visit.
class RegisterMember {
  const RegisterMember({required this._members, required this._sellSubscription});

  final MemberRepository _members;
  final SellSubscription _sellSubscription;

  Future<Result<Member>> call({
    required String fullName,
    required String phone,
    required Gender? gender,
    PlanType? plan,
    PaymentMethod? paymentMethod,
  }) async {
    final name = fullName.trim();
    if (name.isEmpty) return const Err(ValidationFailure(ValidationReason.nameRequired));
    final digits = PhoneNumber.normalize(phone);
    if (digits == null) return const Err(ValidationFailure(ValidationReason.phoneInvalid));
    if (gender == null) return const Err(ValidationFailure(ValidationReason.genderRequired));
    final subscription = plan != null && plan != PlanType.daily ? plan : null;
    if (subscription != null && paymentMethod == null) {
      return const Err(UnexpectedFailure('A subscription needs a payment method'));
    }

    final taken = await phoneTakenBy(_members, digits);
    if (taken != null) return Err(taken);

    final created = await _members.create(fullName: name, phone: digits, gender: gender);
    return created.flatMap((member) async {
      if (subscription == null) return Ok(member);
      final sale = await _sellSubscription(memberId: member.id, type: subscription, paymentMethod: paymentMethod!);
      return sale.map((_) => member);
    });
  }
}
