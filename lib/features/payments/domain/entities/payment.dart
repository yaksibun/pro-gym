import 'package:equatable/equatable.dart';

enum PaymentMethod { cash, card, click, payme }

enum PaymentPurpose { dailyPass, vipNew, vipRenewal, monthlyNew, monthlyRenewal }

class Payment extends Equatable {
  const Payment({
    required this.id,
    required this.amount,
    required this.method,
    required this.purpose,
    required this.paidAt,
    this.memberId,
  });

  final String id;

  /// `null` for an anonymous daily visitor.
  final String? memberId;
  final int amount;
  final PaymentMethod method;
  final PaymentPurpose purpose;
  final DateTime paidAt;

  @override
  List<Object?> get props => [id, memberId, amount, method, purpose, paidAt];
}
