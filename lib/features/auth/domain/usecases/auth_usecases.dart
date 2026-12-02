import '../../../../core/result/result.dart';
import '../entities/admin_user.dart';
import '../repositories/auth_repository.dart';

class GetCurrentAdmin {
  const GetCurrentAdmin(this._auth);

  final AuthRepository _auth;

  Future<Result<AdminUser?>> call() => _auth.currentAdmin();
}

class SignIn {
  const SignIn(this._auth);

  final AuthRepository _auth;

  Future<Result<AdminUser>> call({required String email, required String password}) =>
      _auth.signIn(email: email.trim(), password: password);
}

class SignOut {
  const SignOut(this._auth);

  final AuthRepository _auth;

  Future<Result<void>> call() => _auth.signOut();
}

class WatchSignedOut {
  const WatchSignedOut(this._auth);

  final AuthRepository _auth;

  Stream<void> call() => _auth.signedOut;
}
