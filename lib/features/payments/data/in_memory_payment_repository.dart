import '../../../core/result/result.dart';
import '../domain/entities/payment.dart';
import '../domain/repositories/payment_repository.dart';

class InMemoryPaymentRepository implements PaymentRepository {
  InMemoryPaymentRepository([Iterable<Payment> seed = const []]) : _items = [...seed];

  final List<Payment> _items;
  int _sequence = 0;

  List<Payment> get all => List.unmodifiable(_items);

  @override
  Future<Result<List<Payment>>> forMember(String memberId, {int limit = 20}) async =>
      Ok((_items.where((p) => p.memberId == memberId).toList()..sort((a, b) => b.paidAt.compareTo(a.paidAt)))
          .take(limit)
          .toList());

  @override
  Future<Result<List<Payment>>> since(DateTime from) async =>
      Ok(_items.where((p) => !p.paidAt.isBefore(from)).toList()..sort((a, b) => b.paidAt.compareTo(a.paidAt)));

  @override
  Future<Result<Payment>> add({
    required int amount,
    required PaymentMethod method,
    required PaymentPurpose purpose,
    required DateTime paidAt,
    String? memberId,
  }) async {
    final payment = Payment(
      id: 'pay-new-${++_sequence}',
      memberId: memberId,
      amount: amount,
      method: method,
      purpose: purpose,
      paidAt: paidAt,
    );
    _items.add(payment);
    return Ok(payment);
  }
}
