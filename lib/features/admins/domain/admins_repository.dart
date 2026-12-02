import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../../auth/domain/entities/admin_user.dart';

/// Staff accounts, managed by the super admin.
abstract interface class AdminsRepository {
  /// Super admin first.
  Future<Result<List<AdminUser>>> list();

  Future<Result<void>> create({
    required String email,
    required String password,
    required String fullName,
    required Set<AdminPermission> permissions,
  });

  Future<Result<void>> updatePermissions(String userId, Set<AdminPermission> permissions);

  Future<Result<void>> setPassword(String userId, String password);

  Future<Result<void>> delete(String userId);
}

class ListAdmins {
  const ListAdmins(this._admins);

  final AdminsRepository _admins;

  Future<Result<List<AdminUser>>> call() => _admins.list();
}

class CreateAdmin {
  const CreateAdmin(this._admins);

  final AdminsRepository _admins;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const minPasswordLength = 6;

  Future<Result<void>> call({
    required String email,
    required String password,
    required String fullName,
    required Set<AdminPermission> permissions,
  }) async {
    if (fullName.trim().isEmpty) return const Err(ValidationFailure(ValidationReason.nameRequired));
    if (!_email.hasMatch(email.trim())) return const Err(ValidationFailure(ValidationReason.emailInvalid));
    if (password.length < minPasswordLength) return const Err(ValidationFailure(ValidationReason.passwordShort));
    return _admins.create(
      email: email.trim().toLowerCase(),
      password: password,
      fullName: fullName.trim(),
      permissions: permissions,
    );
  }
}

class UpdateAdminPermissions {
  const UpdateAdminPermissions(this._admins);

  final AdminsRepository _admins;

  Future<Result<void>> call(String userId, Set<AdminPermission> permissions) =>
      _admins.updatePermissions(userId, permissions);
}

class SetAdminPassword {
  const SetAdminPassword(this._admins);

  final AdminsRepository _admins;

  Future<Result<void>> call(String userId, String password) async {
    if (password.length < CreateAdmin.minPasswordLength) {
      return const Err(ValidationFailure(ValidationReason.passwordShort));
    }
    return _admins.setPassword(userId, password);
  }
}

class DeleteAdmin {
  const DeleteAdmin(this._admins);

  final AdminsRepository _admins;

  Future<Result<void>> call(String userId) => _admins.delete(userId);
}
