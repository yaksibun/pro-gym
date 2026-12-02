import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../check_in/domain/entities/visit.dart';
import '../../../check_in/domain/repositories/visit_repository.dart';
import '../../../membership/domain/entities/subscription.dart';
import '../../../membership/domain/repositories/subscription_repository.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../../payments/domain/repositories/payment_repository.dart';
import '../entities/member.dart';
import '../entities/member_overview.dart';
import '../repositories/member_directory_repository.dart';
import '../repositories/member_repository.dart';
import '../value_objects/phone_number.dart';
import 'ensure_phone_free.dart';

class ListMembers {
  const ListMembers(this._directory);

  final MemberDirectoryRepository _directory;

  Future<Result<List<MemberOverview>>> call() => _directory.list();
}

class MemberDetail extends Equatable {
  const MemberDetail({required this.subscriptions, required this.visits, required this.payments});

  /// Oldest first.
  final List<Subscription> subscriptions;

  /// Newest first.
  final List<Visit> visits;
  final List<Payment> payments;

  @override
  List<Object?> get props => [subscriptions, visits, payments];
}

/// Subscriptions, recent visits and payments of one member.
class GetMemberDetail {
  const GetMemberDetail({required this._subscriptions, required this._visits, required this._payments});

  final SubscriptionRepository _subscriptions;
  final VisitRepository _visits;
  final PaymentRepository _payments;

  static const historyLimit = 20;

  Future<Result<MemberDetail>> call(String memberId) async {
    final (subs, visits, payments) = await (
      _subscriptions.forMember(memberId),
      _visits.recentForMember(memberId, limit: historyLimit),
      _payments.forMember(memberId, limit: historyLimit),
    ).wait;
    for (final result in <Result<Object>>[subs, visits, payments]) {
      if (result case Err(:final failure)) return Err(failure);
    }
    return Ok(MemberDetail(
      subscriptions: [...subs.valueOrNull!]..sort((a, b) => a.startDate.compareTo(b.startDate)),
      visits: visits.valueOrNull!,
      payments: payments.valueOrNull!,
    ));
  }
}

/// Fixes a member's name, phone or gender.
class UpdateMember {
  const UpdateMember(this._members);

  final MemberRepository _members;

  Future<Result<Member>> call({
    required String id,
    required String fullName,
    required String phone,
    required Gender? gender,
  }) async {
    final name = fullName.trim();
    if (name.isEmpty) return const Err(ValidationFailure(ValidationReason.nameRequired));
    final digits = PhoneNumber.normalize(phone);
    if (digits == null) return const Err(ValidationFailure(ValidationReason.phoneInvalid));
    if (gender == null) return const Err(ValidationFailure(ValidationReason.genderRequired));
    final taken = await phoneTakenBy(_members, digits, exceptMemberId: id);
    if (taken != null) return Err(taken);
    return _members.update(id: id, fullName: name, phone: digits, gender: gender);
  }
}
