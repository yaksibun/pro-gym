import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/time/app_clock.dart';
import '../../../check_in/domain/entities/access_decision.dart';
import '../../../check_in/domain/entities/check_in_outcome.dart';
import '../../../check_in/domain/entities/visit.dart';
import '../../../check_in/domain/usecases/check_in_by_code.dart';
import '../../../check_in/domain/usecases/check_in_member.dart';
import '../../../check_in/presentation/scan_gate.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/usecases/find_member_by_number.dart';

enum KioskPhase {
  /// Typing the member number.
  entering,

  /// Member found: "Bu men — kirish".
  confirming,

  /// Entry recorded.
  done,

  /// Found, but the rules say no (expired, already in...). Admin needed.
  denied,

  notFound,
}

class KioskState extends Equatable {
  const KioskState({
    this.digits = '',
    this.phase = KioskPhase.entering,
    this.selected,
    this.decision,
    this.visitAt,
    this.busy = false,
  });

  final String digits;
  final KioskPhase phase;
  final Member? selected;
  final AccessDecision? decision;
  final DateTime? visitAt;
  final bool busy;

  KioskState copyWith({
    String? digits,
    KioskPhase? phase,
    Member? selected,
    AccessDecision? decision,
    DateTime? visitAt,
    bool? busy,
  }) =>
      KioskState(
        digits: digits ?? this.digits,
        phase: phase ?? this.phase,
        selected: selected ?? this.selected,
        decision: decision ?? this.decision,
        visitAt: visitAt ?? this.visitAt,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [digits, phase, selected, decision, visitAt, busy];
}

/// Self check-in screen facing the members. Never offers overrides or
/// payments: anything unusual sends the member to the admin.
class KioskCubit extends Cubit<KioskState> {
  KioskCubit({
    required this._findByNumber,
    required this._checkInMember,
    required this._checkInByCode,
    required AppClock clock,
  })  : _scanGate = ScanGate(clock),
        super(const KioskState());

  final FindMemberByNumber _findByNumber;
  final CheckInMember _checkInMember;
  final CheckInByCode _checkInByCode;
  final ScanGate _scanGate;

  static const resetAfterSuccess = Duration(seconds: 6);
  static const resetAfterProblem = Duration(seconds: 12);

  Timer? _resetTimer;

  bool get _acceptsInput => state.phase == KioskPhase.entering && !state.busy;

  /// A card is read on the start screen and over a finished result, so the
  /// next member does not wait for the previous result to time out. Not while
  /// someone is picking their name or confirming.
  bool get _acceptsScan =>
      !state.busy &&
      switch (state.phase) {
        KioskPhase.entering || KioskPhase.done || KioskPhase.denied || KioskPhase.notFound => true,
        KioskPhase.confirming => false,
      };

  void digitPressed(String digit) {
    if (!_acceptsInput || state.digits.length >= FindMemberByNumber.length) return;
    final digits = state.digits + digit;
    emit(state.copyWith(digits: digits));
    if (digits.length == FindMemberByNumber.length) _lookup(digits);
  }

  void backspace() {
    if (!_acceptsInput || state.digits.isEmpty) return;
    emit(state.copyWith(digits: state.digits.substring(0, state.digits.length - 1)));
  }

  void reset() {
    _resetTimer?.cancel();
    emit(const KioskState());
  }

  Future<void> confirm() async {
    final member = state.selected;
    if (member == null || state.busy || state.phase != KioskPhase.confirming) return;
    emit(state.copyWith(busy: true));
    _apply(await _checkInMember.checkIn(member, method: CheckInMethod.kiosk));
  }

  Future<void> codeScanned(String code) async {
    if (!_scanGate.isFresh(code) || !_acceptsScan) return;
    _scanGate.handled(code);

    _resetTimer?.cancel();
    emit(KioskState(phase: KioskPhase.entering, busy: true));
    _apply(await _checkInByCode(code, method: CheckInMethod.kiosk));
  }

  Future<void> _lookup(String digits) async {
    emit(state.copyWith(busy: true));
    final result = await _findByNumber(digits);
    if (isClosed) return;
    switch (result) {
      case Ok(value: final member):
        emit(state.copyWith(busy: false, phase: KioskPhase.confirming, selected: member));
      case Err(failure: NotFoundFailure() || ValidationFailure()):
        emit(state.copyWith(busy: false, phase: KioskPhase.notFound));
        _scheduleReset(resetAfterProblem);
      case Err():
        // No connection is not "number not found": send them to the admin.
        emit(state.copyWith(busy: false, phase: KioskPhase.denied));
        _scheduleReset(resetAfterProblem);
    }
  }

  void _apply(Result<CheckInOutcome> result) {
    if (isClosed) return;
    switch (result) {
      case Ok(value: final outcome) when outcome.isRecorded:
        emit(state.copyWith(
          busy: false,
          phase: KioskPhase.done,
          selected: outcome.member,
          decision: outcome.decision,
          visitAt: outcome.visit!.at,
        ));
        _scheduleReset(resetAfterSuccess);
      case Ok(value: final outcome):
        emit(state.copyWith(busy: false, phase: KioskPhase.denied, selected: outcome.member, decision: outcome.decision));
        _scheduleReset(resetAfterProblem);
      case Err(failure: NotFoundFailure()):
        emit(state.copyWith(busy: false, phase: KioskPhase.notFound));
        _scheduleReset(resetAfterProblem);
      case Err():
        emit(state.copyWith(busy: false, phase: KioskPhase.denied));
        _scheduleReset(resetAfterProblem);
    }
  }

  void _scheduleReset(Duration after) {
    _resetTimer?.cancel();
    _resetTimer = Timer(after, reset);
  }

  @override
  Future<void> close() {
    _resetTimer?.cancel();
    return super.close();
  }
}
