import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/time/app_clock.dart';
import '../../../members/domain/entities/member.dart';
import '../../domain/entities/check_in_outcome.dart';
import '../../domain/entities/visit.dart';
import '../../domain/usecases/check_in_by_code.dart';
import '../../domain/usecases/check_in_member.dart';
import '../../domain/usecases/search_check_in_candidates.dart';
import '../scan_gate.dart';

/// Something the reception screen has to show in a dialog.
sealed class CheckInPrompt extends Equatable {
  const CheckInPrompt();

  @override
  List<Object?> get props => [];
}

final class OutcomePrompt extends CheckInPrompt {
  const OutcomePrompt(this.outcome);

  final CheckInOutcome outcome;

  @override
  List<Object?> get props => [outcome];
}

final class UnknownCodePrompt extends CheckInPrompt {
  const UnknownCodePrompt(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

/// Walk-in visitor without a member card.
final class DailyPassPrompt extends CheckInPrompt {
  const DailyPassPrompt();
}

enum SearchStatus { idle, loading, ready, failure }

class CheckInState extends Equatable {
  const CheckInState({
    this.query = '',
    this.searchStatus = SearchStatus.idle,
    this.candidates = const [],
    this.prompt,
    this.busy = false,
    this.error,
  });

  final String query;
  final SearchStatus searchStatus;
  final List<CheckInCandidate> candidates;
  final CheckInPrompt? prompt;

  /// A check-in request is in flight; further scans are ignored.
  final bool busy;

  /// One-off error for a snackbar.
  final Failure? error;

  CheckInState copyWith({
    String? query,
    SearchStatus? searchStatus,
    List<CheckInCandidate>? candidates,
    CheckInPrompt? prompt,
    bool clearPrompt = false,
    bool? busy,
    Failure? error,
    bool clearError = false,
  }) =>
      CheckInState(
        query: query ?? this.query,
        searchStatus: searchStatus ?? this.searchStatus,
        candidates: candidates ?? this.candidates,
        prompt: clearPrompt ? null : (prompt ?? this.prompt),
        busy: busy ?? this.busy,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [query, searchStatus, candidates, prompt, busy, error];
}

class CheckInCubit extends Cubit<CheckInState> {
  CheckInCubit({
    required this._search,
    required this._checkInMember,
    required this._checkInByCode,
    required AppClock clock,
  })  : _scanGate = ScanGate(clock),
        super(const CheckInState());

  final SearchCheckInCandidates _search;
  final CheckInMember _checkInMember;
  final CheckInByCode _checkInByCode;
  final ScanGate _scanGate;

  static const _debounce = Duration(milliseconds: 250);

  Timer? _debounceTimer;
  int _searchToken = 0;

  void queryChanged(String query) {
    emit(state.copyWith(query: query));
    _debounceTimer?.cancel();
    if (query.trim().length < SearchCheckInCandidates.minQueryLength) {
      _searchToken++;
      emit(state.copyWith(searchStatus: SearchStatus.idle, candidates: const []));
      return;
    }
    _debounceTimer = Timer(_debounce, () => _runSearch(query));
  }

  void clearQuery() => queryChanged('');

  Future<void> _runSearch(String query) async {
    final token = ++_searchToken;
    emit(state.copyWith(searchStatus: SearchStatus.loading));
    final result = await _search(query);
    if (isClosed || token != _searchToken) return;
    result.fold(
      err: (_) => emit(state.copyWith(searchStatus: SearchStatus.failure)),
      ok: (candidates) => emit(state.copyWith(searchStatus: SearchStatus.ready, candidates: candidates)),
    );
  }

  Future<void> codeScanned(String code) async {
    if (!_scanGate.isFresh(code) || state.busy || state.prompt != null) return;
    _scanGate.handled(code);

    emit(state.copyWith(busy: true));
    final result = await _checkInByCode(code, method: CheckInMethod.qrScan);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(busy: false, prompt: OutcomePrompt(value)));
      case Err(failure: NotFoundFailure()):
        emit(state.copyWith(busy: false, prompt: UnknownCodePrompt(code)));
      case Err(:final failure):
        emit(state.copyWith(busy: false, error: failure));
    }
  }

  Future<void> checkInCandidate(Member member) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    final result = await _checkInMember.checkIn(member, method: CheckInMethod.search);
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(state.copyWith(busy: false, error: failure)),
      ok: (outcome) => emit(state.copyWith(busy: false, prompt: OutcomePrompt(outcome))),
    );
  }

  void sellDailyPassRequested() {
    if (state.prompt != null) return;
    emit(state.copyWith(prompt: const DailyPassPrompt()));
  }

  /// Called when the dialog is gone. Statuses in the list may have changed.
  void promptClosed() {
    emit(state.copyWith(clearPrompt: true));
    if (state.query.trim().length >= SearchCheckInCandidates.minQueryLength) {
      _runSearch(state.query);
    }
  }

  void errorShown() => emit(state.copyWith(clearError: true));

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
