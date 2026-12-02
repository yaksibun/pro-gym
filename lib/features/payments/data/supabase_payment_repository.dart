import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../../../core/time/gym_time.dart';
import '../domain/entities/payment.dart';
import '../domain/repositories/payment_repository.dart';

const paymentMethodCodes = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.card: 'card',
  PaymentMethod.click: 'click',
  PaymentMethod.payme: 'payme',
};

const paymentPurposeCodes = {
  PaymentPurpose.dailyPass: 'daily_pass',
  PaymentPurpose.vipNew: 'vip_new',
  PaymentPurpose.vipRenewal: 'vip_renewal',
  PaymentPurpose.monthlyNew: 'monthly_new',
  PaymentPurpose.monthlyRenewal: 'monthly_renewal',
};

T _decode<T>(Map<T, String> codes, Object? value) => codes.entries.firstWhere((e) => e.value == value).key;

Payment paymentFromRow(Map<String, dynamic> row) => Payment(
      id: row['id'] as String,
      memberId: row['member_id'] as String?,
      amount: row['amount'] as int,
      method: _decode(paymentMethodCodes, row['method']),
      purpose: _decode(paymentPurposeCodes, row['purpose']),
      paidAt: GymTime.parse(row['paid_at'] as String),
    );

class SupabasePaymentRepository implements PaymentRepository {
  const SupabasePaymentRepository(this._db);

  final SupabaseClient _db;

  static const _columns = 'id, member_id, amount, method, purpose, paid_at';

  @override
  Future<Result<List<Payment>>> forMember(String memberId, {int limit = 20}) async => (await guard(
        () => _db
            .from('payments')
            .select(_columns)
            .eq('member_id', memberId)
            .order('paid_at', ascending: false)
            .limit(limit),
      ))
          .map((rows) => rows.map(paymentFromRow).toList());

  @override
  Future<Result<List<Payment>>> since(DateTime from) async => (await guard(
        () => _db
            .from('payments')
            .select(_columns)
            .gte('paid_at', GymTime.encode(from))
            .order('paid_at', ascending: false)
            .limit(5000),
      ))
          .map((rows) => rows.map(paymentFromRow).toList());

  @override
  Future<Result<Payment>> add({
    required int amount,
    required PaymentMethod method,
    required PaymentPurpose purpose,
    required DateTime paidAt,
    String? memberId,
  }) =>
      guard(() async {
        final row = await _db
            .from('payments')
            .insert({
              'member_id': memberId,
              'amount': amount,
              'method': paymentMethodCodes[method],
              'purpose': paymentPurposeCodes[purpose],
              'paid_at': GymTime.encode(paidAt),
            })
            .select('id, member_id, amount, method, purpose, paid_at')
            .single();
        return paymentFromRow(row);
      });
}
