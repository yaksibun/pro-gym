import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error/failure.dart';
import '../../features/auth/domain/entities/admin_user.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Restoring a saved session on start-up.
final class AuthChecking extends AuthState {
  const AuthChecking();
}

final class AuthSignedOut extends AuthState {
  const AuthSignedOut([this.failure]);

  /// Why the saved session could not be restored, if it failed.
  final Failure? failure;

  @override
  List<Object?> get props => [failure];
}

final class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.admin);

  final AdminUser admin;

  @override
  List<Object?> get props => [admin];
}

/// App-wide sign-in state; the router redirects on every change.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this._getCurrentAdmin, required this._signOut, required this._watchSignedOut})
      : super(const AuthChecking());

  final GetCurrentAdmin _getCurrentAdmin;
  final SignOut _signOut;
  final WatchSignedOut _watchSignedOut;
  StreamSubscription<void>? _subscription;

  AdminUser? get admin => switch (state) {
        AuthSignedIn(:final admin) => admin,
        _ => null,
      };

  Future<void> start() async {
    _subscription ??= _watchSignedOut().listen((_) {
      if (state is AuthSignedIn) emit(const AuthSignedOut());
    });
    final result = await _getCurrentAdmin();
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(AuthSignedOut(failure)),
      ok: (admin) => emit(admin == null ? const AuthSignedOut() : AuthSignedIn(admin)),
    );
  }

  void signedIn(AdminUser admin) => emit(AuthSignedIn(admin));

  Future<void> signOut() async {
    await _signOut();
    if (!isClosed) emit(const AuthSignedOut());
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
