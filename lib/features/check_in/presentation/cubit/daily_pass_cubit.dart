import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../members/domain/entities/member.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/repositories/plan_repository.dart';
import '../../../membership/domain/usecases/get_plans.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/visit.dart';
import '../../domain/usecases/sell_daily_pass.dart';

enum DailyPassStatus { idle, working, done }

class DailyPassState extends Equatable {
  const DailyPassState({
    this.plan,
    this.gender,
    this.saveAsMember = false,
    this.paymentMethod = PaymentMethod.cash,
    this.status = DailyPassStatus.idle,
    this.failure,
    this.sale,
  });

  /// The daily plan; `null` while loading.
  final Plan? plan;

  /// Picks the price; must be chosen.
  final Gender? gender;

  /// `null` until the plan is loaded and the gender chosen.
  int? get price => gender == null ? null : plan?.priceFor(gender);
  final bool saveAsMember;
  final PaymentMethod paymentMethod;
  final DailyPassStatus status;
  final Failure? failure;
  final DailyPassSale? sale;

  DailyPassState copyWith({
    Plan? plan,
    Gender? gender,
    bool? saveAsMember,
    PaymentMethod? paymentMethod,
    DailyPassStatus? status,
    Failure? failure,
    bool clearFailure = false,
    DailyPassSale? sale,
  }) =>
      DailyPassState(
        plan: plan ?? this.plan,
        gender: gender ?? this.gender,
        saveAsMember: saveAsMember ?? this.saveAsMember,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        status: status ?? this.status,
        failure: clearFailure ? null : (failure ?? this.failure),
        sale: sale ?? this.sale,
      );

  @override
  List<Object?> get props => [plan, gender, saveAsMember, paymentMethod, status, failure, sale];
}

/// Walk-in visitor: optional name and phone, payment, entry.
class DailyPassCubit extends Cubit<DailyPassState> {
  DailyPassCubit({required this._getPlans, required this._sellDailyPass}) : super(const DailyPassState());

  final GetPlans _getPlans;
  final SellDailyPass _sellDailyPass;

  Future<void> load() async {
    final plans = await _getPlans();
    if (isClosed) return;
    plans.fold(
      err: (failure) => emit(state.copyWith(failure: failure)),
      ok: (list) => emit(state.copyWith(plan: list.ofType(PlanType.daily))),
    );
  }

  void selectGender(Gender gender) => emit(state.copyWith(gender: gender, clearFailure: true));

  void toggleSave(bool value) => emit(state.copyWith(saveAsMember: value, clearFailure: true));

  void selectPaymentMethod(PaymentMethod method) => emit(state.copyWith(paymentMethod: method));

  Future<void> submit({required String name, required String phone}) async {
    if (state.status != DailyPassStatus.idle) return;
    emit(state.copyWith(status: DailyPassStatus.working, clearFailure: true));
    final result = await _sellDailyPass(
      paymentMethod: state.paymentMethod,
      checkInMethod: CheckInMethod.search,
      fullName: name,
      phone: phone,
      gender: state.gender,
      saveAsMember: state.saveAsMember,
    );
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(state.copyWith(status: DailyPassStatus.idle, failure: failure)),
      ok: (sale) => emit(state.copyWith(status: DailyPassStatus.done, sale: sale)),
    );
  }
}
