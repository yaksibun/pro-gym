import '../../../../core/result/result.dart';
import '../entities/admin_user.dart';

abstract interface class AuthRepository {
  /// The signed-in admin, or `null` when nobody is signed in.
  Future<Result<AdminUser?>> currentAdmin();

  /// Fails with an `AuthFailure` (wrong password, not an admin, offline...).
  Future<Result<AdminUser>> signIn({required String email, required String password});

  Future<Result<void>> signOut();

  /// Fires when the session ends without the app asking (expired, revoked).
  Stream<void> get signedOut;
}
