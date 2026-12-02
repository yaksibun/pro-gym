import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/time/app_clock.dart';
import '../../domain/entities/member_overview.dart';
import '../../domain/usecases/member_directory_usecases.dart';
import '../../domain/value_objects/search_text.dart';

enum MemberFilter { all, vipActive, expiring, expired, daily }

enum MembersStatus { loading, ready, failure }

class MembersState extends Equatable {
  const MembersState({
    required this.today,
    this.status = MembersStatus.loading,
    this.members = const [],
    this.query = '',
    this.filter = MemberFilter.all,
    this.selectedId,
    this.failure,
  });

  final DateTime today;
  final MembersStatus status;
  final List<MemberOverview> members;
  final String query;
  final MemberFilter filter;
  final String? selectedId;
  final Failure? failure;

  static bool _matches(MemberFilter filter, MemberStatusKind kind) => switch (filter) {
        MemberFilter.all => true,
        MemberFilter.vipActive => kind == MemberStatusKind.vipActive,
        MemberFilter.expiring => kind == MemberStatusKind.vipExpiring,
        MemberFilter.expired => kind == MemberStatusKind.vipExpired,
        MemberFilter.daily => kind == MemberStatusKind.daily,
      };

  int count(MemberFilter f) => members.where((m) => _matches(f, m.statusOn(today).kind)).length;

  List<MemberOverview> get visible {
    final q = SearchText.normalize(query.trim());
    final digits = query.replaceAll(RegExp(r'\D'), '');
    return members.where((m) {
      if (!_matches(filter, m.statusOn(today).kind)) return false;
      if (q.isEmpty) return true;
      return SearchText.normalize(m.member.fullName).contains(q) ||
          (digits.length >= 2 && m.member.phone.contains(digits));
    }).toList();
  }

  MemberOverview? get selected {
    for (final m in members) {
      if (m.member.id == selectedId) return m;
    }
    return null;
  }

  MembersState copyWith({
    MembersStatus? status,
    List<MemberOverview>? members,
    String? query,
    MemberFilter? filter,
    String? selectedId,
    bool clearSelection = false,
    Failure? failure,
  }) =>
      MembersState(
        today: today,
        status: status ?? this.status,
        members: members ?? this.members,
        query: query ?? this.query,
        filter: filter ?? this.filter,
        selectedId: clearSelection ? null : (selectedId ?? this.selectedId),
        failure: failure,
      );

  @override
  List<Object?> get props => [today, status, members, query, filter, selectedId, failure];
}

class MembersCubit extends Cubit<MembersState> {
  MembersCubit(this._listMembers, AppClock clock) : super(MembersState(today: clock.now()));

  final ListMembers _listMembers;

  Future<void> load({String? select}) async {
    if (state.members.isEmpty) emit(state.copyWith(status: MembersStatus.loading));
    final result = await _listMembers();
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(state.copyWith(status: MembersStatus.failure, failure: failure)),
      ok: (members) => emit(state.copyWith(status: MembersStatus.ready, members: members, selectedId: select)),
    );
  }

  void setQuery(String query) => emit(state.copyWith(query: query));

  void setFilter(MemberFilter filter) => emit(state.copyWith(filter: filter));

  void select(String memberId) => emit(state.copyWith(selectedId: memberId));

  void clearSelection() => emit(state.copyWith(clearSelection: true));
}
