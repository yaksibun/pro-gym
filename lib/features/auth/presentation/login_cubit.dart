import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../domain/entities/admin_user.dart';
import '../domain/usecases/auth_usecases.dart';

class LoginState extends Equatable {
  const LoginState({this.submitting = false, this.failure, this.admin});

  final bool submitting;
  final Failure? failure;

  /// Set when sign-in succeeded.
  final AdminUser? admin;

  @override
  List<Object?> get props => [submitting, failure, admin];
}

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  Future<void> submit({required String email, required String password}) async {
    if (state.submitting) return;
    if (email.trim().isEmpty || password.isEmpty) {
      emit(const LoginState(failure: AuthFailure(AuthFailureReason.invalidCredentials)));
      return;
    }
    emit(const LoginState(submitting: true));
    final result = await _signIn(email: email, password: password);
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(LoginState(failure: failure)),
      ok: (admin) => emit(LoginState(admin: admin)),
    );
  }
}
