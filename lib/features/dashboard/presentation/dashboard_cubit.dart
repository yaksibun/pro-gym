import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../domain/get_dashboard.dart';

class DashboardState extends Equatable {
  const DashboardState({this.data, this.loading = true, this.failure});

  final DashboardData? data;
  final bool loading;
  final Failure? failure;

  @override
  List<Object?> get props => [data, loading, failure];
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._getDashboard) : super(const DashboardState());

  final GetDashboard _getDashboard;

  Future<void> load() async {
    emit(DashboardState(data: state.data));
    final result = await _getDashboard();
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(DashboardState(data: state.data, loading: false, failure: failure)),
      ok: (data) => emit(DashboardState(data: data, loading: false)),
    );
  }
}
