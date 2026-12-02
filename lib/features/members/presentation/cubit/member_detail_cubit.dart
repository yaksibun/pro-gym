import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/usecases/sell_subscription.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/member.dart';
import '../../domain/usecases/member_directory_usecases.dart';

enum MemberDetailStatus { loading, ready, failure }

class MemberDetailState extends Equatable {
  const MemberDetailState({
    this.status = MemberDetailStatus.loading,
    this.detail,
    this.busy = false,
    this.failure,
    this.soldUntil,
    this.updatedCount = 0,
  });

  final MemberDetailStatus status;
  final MemberDetail? detail;
  final bool busy;
  final Failure? failure;

  /// Set right after a VIP sale (for the confirmation message).
  final DateTime? soldUntil;

  /// Goes up after every change that the member list should reload for.
  final int updatedCount;

  MemberDetailState copyWith({
    MemberDetailStatus? status,
    MemberDetail? detail,
    bool? busy,
    Failure? failure,
    DateTime? soldUntil,
    int? updatedCount,
  }) =>
      MemberDetailState(
        status: status ?? this.status,
        detail: detail ?? this.detail,
        busy: busy ?? this.busy,
        failure: failure,
        soldUntil: soldUntil,
        updatedCount: updatedCount ?? this.updatedCount,
      );

  @override
  List<Object?> get props => [status, detail, busy, failure, soldUntil, updatedCount];
}

/// One member's card: history, VIP sale, edits.
class MemberDetailCubit extends Cubit<MemberDetailState> {
  MemberDetailCubit(
    this.memberId, {
    required this._getDetail,
    required this._sellSubscription,
    required this._updateMember,
  }) : super(const MemberDetailState());

  final String memberId;
  final GetMemberDetail _getDetail;
  final SellSubscription _sellSubscription;
  final UpdateMember _updateMember;

  Future<void> load() async {
    final result = await _getDetail(memberId);
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(state.copyWith(status: MemberDetailStatus.failure, failure: failure)),
      ok: (detail) => emit(state.copyWith(status: MemberDetailStatus.ready, detail: detail)),
    );
  }

  Future<void> sellSubscription(PlanType plan, PaymentMethod method) async {
    emit(state.copyWith(busy: true));
    final result = await _sellSubscription(memberId: memberId, type: plan, paymentMethod: method);
    if (isClosed) return;
    await result.fold(
      err: (failure) async => emit(state.copyWith(busy: false, failure: failure)),
      ok: (renewal) async {
        await load();
        emit(state.copyWith(busy: false, soldUntil: renewal.coveredUntil, updatedCount: state.updatedCount + 1));
      },
    );
  }

  /// Returns the failure, if any, so the edit dialog can show it.
  Future<Failure?> update({required String fullName, required String phone, required Gender? gender}) async {
    emit(state.copyWith(busy: true));
    final result = await _updateMember(id: memberId, fullName: fullName, phone: phone, gender: gender);
    if (isClosed) return null;
    return result.fold(
      err: (failure) {
        emit(state.copyWith(busy: false));
        return failure;
      },
      ok: (Member _) {
        emit(state.copyWith(busy: false, updatedCount: state.updatedCount + 1));
        return null;
      },
    );
  }

  /// After a check-in elsewhere: refresh the visit list.
  Future<void> visitsChanged() async {
    await load();
    emit(state.copyWith(updatedCount: state.updatedCount + 1));
  }
}
