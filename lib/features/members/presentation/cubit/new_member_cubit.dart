import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../check_in/domain/entities/visit.dart';
import '../../../check_in/domain/usecases/grant_first_visit.dart';
import '../../../check_in/domain/usecases/sell_daily_pass.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/repositories/plan_repository.dart';
import '../../../membership/domain/usecases/get_plans.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../../settings/domain/gym_settings.dart';
import '../../domain/entities/member.dart';
import '../../domain/usecases/register_member.dart';

/// What the new member starts with.
enum NewMemberChoice {
  /// Free first visit (only when [NewMemberDialog] admits at once).
  trial,

  /// Pays per visit: today's visit at once when admitting, otherwise nothing yet.
  daily,
  monthly,
  vip;

  PlanType get planType => switch (this) {
        NewMemberChoice.monthly => PlanType.monthly,
        NewMemberChoice.vip => PlanType.vip,
        _ => PlanType.daily,
      };
}

enum NewMemberStatus { editing, saving, saved }

class NewMemberState extends Equatable {
  const NewMemberState({
    required this.admit,
    this.plans = const [],
    this.settings = const GymSettings(),
    this.gender,
    this.choice = NewMemberChoice.vip,
    this.paymentMethod = PaymentMethod.cash,
    this.status = NewMemberStatus.editing,
    this.failure,
    this.member,
    this.visit,
  });

  /// Opened at the door: the member enters right after being added.
  final bool admit;
  final List<Plan> plans;
  final GymSettings settings;
  final Gender? gender;
  final NewMemberChoice choice;
  final PaymentMethod paymentMethod;
  final NewMemberStatus status;
  final Failure? failure;

  /// Set once saved.
  final Member? member;

  /// The entry recorded while saving (free first visit or paid day).
  final Visit? visit;

  Plan? planOf(PlanType type) => plans.ofType(type);

  List<NewMemberChoice> get choices => [
        if (admit && settings.firstVisitFree) NewMemberChoice.trial,
        NewMemberChoice.daily,
        // Before the plans load, and for plans the gym sells.
        if (plans.isEmpty || planOf(PlanType.monthly) != null) NewMemberChoice.monthly,
        if (plans.isEmpty || planOf(PlanType.vip) != null) NewMemberChoice.vip,
      ];

  /// Price of [c] for the chosen gender; `null` until a gender is chosen.
  int? priceOf(NewMemberChoice c) => switch (c) {
        NewMemberChoice.trial => 0,
        NewMemberChoice.daily when !admit => 0,
        _ => gender == null ? null : planOf(c.planType)?.priceFor(gender),
      };

  /// Money is taken now (a subscription, or today's visit at the door).
  bool get takesPayment => switch (choice) {
        NewMemberChoice.trial => false,
        NewMemberChoice.daily => admit,
        NewMemberChoice.monthly || NewMemberChoice.vip => true,
      };

  NewMemberState copyWith({
    List<Plan>? plans,
    GymSettings? settings,
    Gender? gender,
    NewMemberChoice? choice,
    PaymentMethod? paymentMethod,
    NewMemberStatus? status,
    Failure? failure,
    bool clearFailure = false,
    Member? member,
    Visit? visit,
  }) =>
      NewMemberState(
        admit: admit,
        plans: plans ?? this.plans,
        settings: settings ?? this.settings,
        gender: gender ?? this.gender,
        choice: choice ?? this.choice,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        status: status ?? this.status,
        failure: clearFailure ? null : (failure ?? this.failure),
        member: member ?? this.member,
        visit: visit ?? this.visit,
      );

  @override
  List<Object?> get props =>
      [admit, plans, settings, gender, choice, paymentMethod, status, failure, member, visit];
}

class NewMemberCubit extends Cubit<NewMemberState> {
  NewMemberCubit({
    required this._getPlans,
    required this._getGymSettings,
    required this._registerMember,
    required this._grantFirstVisit,
    required this._sellDailyPass,
    bool admit = false,
  }) : super(NewMemberState(admit: admit, choice: admit ? NewMemberChoice.trial : NewMemberChoice.vip));

  final GetPlans _getPlans;
  final GetGymSettings _getGymSettings;
  final RegisterMember _registerMember;
  final GrantFirstVisit _grantFirstVisit;
  final SellDailyPass _sellDailyPass;

  Future<void> load() async {
    final (plans, settings) = await (_getPlans(), _getGymSettings()).wait;
    if (isClosed) return;
    if (plans case Err(:final failure)) return emit(state.copyWith(failure: failure));
    final loaded = state.copyWith(plans: plans.valueOrNull, settings: settings.valueOrNull);
    // The free visit may be switched off: fall back to a paid choice.
    emit(loaded.choices.contains(loaded.choice) ? loaded : loaded.copyWith(choice: NewMemberChoice.daily));
  }

  void selectGender(Gender gender) => emit(state.copyWith(gender: gender, clearFailure: true));

  void select(NewMemberChoice choice) => emit(state.copyWith(choice: choice, clearFailure: true));

  void selectPaymentMethod(PaymentMethod method) => emit(state.copyWith(paymentMethod: method));

  Future<void> submit({required String name, required String phone}) async {
    if (state.status != NewMemberStatus.editing) return;
    emit(state.copyWith(status: NewMemberStatus.saving, clearFailure: true));
    final choice = state.choice;
    final subscription = choice == NewMemberChoice.monthly || choice == NewMemberChoice.vip;
    final created = await _registerMember(
      fullName: name,
      phone: phone,
      gender: state.gender,
      plan: subscription ? choice.planType : null,
      paymentMethod: subscription ? state.paymentMethod : null,
    );
    if (isClosed) return;
    final member = created.valueOrNull;
    if (member == null) {
      return emit(state.copyWith(status: NewMemberStatus.editing, failure: created.failureOrNull));
    }

    // At the door, the free or paid day is recorded right away.
    Result<Visit>? entry;
    if (state.admit && choice == NewMemberChoice.trial) {
      entry = await _grantFirstVisit(member, method: CheckInMethod.search);
    } else if (state.admit && choice == NewMemberChoice.daily) {
      entry = (await _sellDailyPass(
        memberId: member.id,
        paymentMethod: state.paymentMethod,
        checkInMethod: CheckInMethod.search,
      ))
          .map((sale) => sale.visit);
    }
    if (isClosed) return;
    emit(state.copyWith(
      status: NewMemberStatus.saved,
      member: member,
      visit: entry?.valueOrNull,
      // The member is saved either way; a failed entry is shown on the card.
      failure: entry?.failureOrNull,
    ));
  }
}
