import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/access_decision.dart';
import '../../domain/entities/check_in_outcome.dart';
import '../../domain/usecases/check_in_member.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/usecases/sell_subscription.dart';
import '../../domain/usecases/grant_first_visit.dart';
import '../../domain/usecases/sell_daily_pass.dart';
import '../../domain/usecases/visit_usecases.dart';

enum ResultMode {
  /// The decision and its actions.
  summary,

  /// Choosing how a monthly or VIP subscription ([CheckInResultState.salePlan]) is paid.
  renewing,

  /// Choosing how a daily pass is paid (expired VIP chose "today only").
  payingDaily,
}

enum ResultStatus { idle, working, cancelled }

class CheckInResultState extends Equatable {
  const CheckInResultState({
    required this.outcome,
    this.mode = ResultMode.summary,
    this.paymentMethod = PaymentMethod.cash,
    this.status = ResultStatus.idle,
    this.failure,
    this.touched = false,
    this.salePlan = PlanType.vip,
  });

  final CheckInOutcome outcome;
  final ResultMode mode;
  final PaymentMethod paymentMethod;
  final ResultStatus status;
  final Failure? failure;

  /// The admin has interacted; the dialog must not auto-close any more.
  final bool touched;

  /// The subscription being sold in [ResultMode.renewing].
  final PlanType salePlan;

  bool get isWorking => status == ResultStatus.working;

  CheckInResultState copyWith({
    CheckInOutcome? outcome,
    ResultMode? mode,
    PaymentMethod? paymentMethod,
    ResultStatus? status,
    Failure? failure,
    bool clearFailure = false,
    PlanType? salePlan,
  }) =>
      CheckInResultState(
        outcome: outcome ?? this.outcome,
        mode: mode ?? this.mode,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        status: status ?? this.status,
        failure: clearFailure ? null : (failure ?? this.failure),
        touched: true,
        salePlan: salePlan ?? this.salePlan,
      );

  @override
  List<Object?> get props => [outcome, mode, paymentMethod, status, failure, touched, salePlan];
}

/// Drives the dialog shown after a scan or a search tap.
class CheckInResultCubit extends Cubit<CheckInResultState> {
  CheckInResultCubit(
    CheckInOutcome outcome, {
    required this._checkInMember,
    required this._sellSubscription,
    required this._sellDailyPass,
    required this._grantFirstVisit,
    required this._cancelVisit,
  }) : super(CheckInResultState(outcome: outcome));

  final CheckInMember _checkInMember;
  final SellSubscription _sellSubscription;
  final SellDailyPass _sellDailyPass;
  final GrantFirstVisit _grantFirstVisit;
  final CancelVisit _cancelVisit;

  CheckInOutcome get _outcome => state.outcome;

  /// Opens the payment step for a monthly or VIP subscription.
  void startSale(PlanType plan) =>
      emit(state.copyWith(mode: ResultMode.renewing, salePlan: plan, clearFailure: true));

  void startDailyPayment() => emit(state.copyWith(mode: ResultMode.payingDaily, clearFailure: true));

  void backToSummary() => emit(state.copyWith(mode: ResultMode.summary, clearFailure: true));

  void selectPaymentMethod(PaymentMethod method) => emit(state.copyWith(paymentMethod: method));

  Future<void> enterAnyway() async {
    emit(state.copyWith(status: ResultStatus.working, clearFailure: true));
    final result = await _checkInMember.checkIn(_outcome.member, method: _outcome.method, override: true);
    _finish(result, (outcome) => outcome);
  }

  Future<void> confirmSale() async {
    emit(state.copyWith(status: ResultStatus.working, clearFailure: true));
    final sale = await _sellSubscription(
      memberId: _outcome.member.id,
      type: state.salePlan,
      paymentMethod: state.paymentMethod,
    );

    final Result<CheckInOutcome> result = switch (sale) {
      Err(:final failure) => Err(failure),
      // Already let in (it was expiring): only the status changes.
      Ok(:final value) when _outcome.isRecorded => Ok(_outcome.copyWith(
          decision: SubscriptionActive(
            subscription: value.subscription,
            plan: value.plan,
            daysLeft: value.daysLeft,
            coveredUntil: value.coveredUntil,
            visitsLeft: value.plan.visitsPerPeriod,
          ),
        )),
      // Was refused (ended, used up, wrong day): now check them in for real.
      Ok() => await _checkInMember.checkIn(_outcome.member, method: _outcome.method),
    };
    _finish(result, (outcome) => outcome);
  }

  /// The free first visit.
  Future<void> grantFreeVisit() async {
    emit(state.copyWith(status: ResultStatus.working, clearFailure: true));
    final visit = await _grantFirstVisit(_outcome.member, method: _outcome.method);
    _finish(visit, (v) => _outcome.copyWith(visit: v));
  }

  Future<void> confirmDailyPayment() async {
    emit(state.copyWith(status: ResultStatus.working, clearFailure: true));
    final sale = await _sellDailyPass(
      memberId: _outcome.member.id,
      paymentMethod: state.paymentMethod,
      checkInMethod: _outcome.method,
    );
    _finish(sale, (s) => _outcome.copyWith(visit: s.visit));
  }

  Future<void> cancelEntry() async {
    final visit = _outcome.visit;
    if (visit == null) return;
    emit(state.copyWith(status: ResultStatus.working, clearFailure: true));
    final result = await _cancelVisit(visit.id);
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(state.copyWith(status: ResultStatus.idle, failure: failure)),
      ok: (_) => emit(state.copyWith(status: ResultStatus.cancelled)),
    );
  }

  void _finish<T>(Result<T> result, CheckInOutcome Function(T value) toOutcome) {
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(state.copyWith(status: ResultStatus.idle, failure: failure)),
      ok: (value) => emit(state.copyWith(
        status: ResultStatus.idle,
        mode: ResultMode.summary,
        outcome: toOutcome(value),
      )),
    );
  }
}
