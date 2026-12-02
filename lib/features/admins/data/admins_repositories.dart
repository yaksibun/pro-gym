import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/logging/app_talker.dart';
import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../../auth/data/auth_repositories.dart';
import '../../auth/domain/entities/admin_user.dart';
import '../domain/admins_repository.dart';

/// Names and permissions go straight to `admins` (RLS: super admin only);
/// logins are created and removed by the `admin-users` Edge Function.
class SupabaseAdminsRepository implements AdminsRepository {
  const SupabaseAdminsRepository(this._db);

  final SupabaseClient _db;

  @override
  Future<Result<List<AdminUser>>> list() async => (await guard(
        () => _db
            .from('admins')
            .select('user_id, full_name, email, is_super, permissions')
            .order('is_super', ascending: false)
            .order('created_at'),
      ))
          .map((rows) => rows.map((r) => adminFromRow(r, email: r['email'] as String?)).toList());

  @override
  Future<Result<void>> updatePermissions(String userId, Set<AdminPermission> permissions) => guard(
        () => _db.from('admins').update({'permissions': [for (final p in permissions) p.code]}).eq('user_id', userId),
      );

  @override
  Future<Result<void>> create({
    required String email,
    required String password,
    required String fullName,
    required Set<AdminPermission> permissions,
  }) =>
      _invoke({
        'action': 'create',
        'email': email,
        'password': password,
        'full_name': fullName,
        'permissions': [for (final p in permissions) p.code],
      });

  @override
  Future<Result<void>> setPassword(String userId, String password) =>
      _invoke({'action': 'set_password', 'user_id': userId, 'password': password});

  @override
  Future<Result<void>> delete(String userId) => _invoke({'action': 'delete', 'user_id': userId});

  Future<Result<void>> _invoke(Map<String, Object?> body) async {
    try {
      await _db.functions.invoke('admin-users', body: body);
      return const Ok(null);
    } on FunctionException catch (e, stack) {
      appTalker.handle(e, stack, 'admin-users ${body['action']} failed: ${e.status} ${e.details}');
      final code = e.details is Map ? (e.details as Map)['error'] : null;
      return Err(switch (code) {
        'email_invalid' => const ValidationFailure(ValidationReason.emailInvalid),
        'password_short' => const ValidationFailure(ValidationReason.passwordShort),
        'email_taken' => const ValidationFailure(ValidationReason.emailTaken),
        'name_required' => const ValidationFailure(ValidationReason.nameRequired),
        _ => StorageFailure('admin-users $code'),
      });
    } catch (e, stack) {
      appTalker.handle(e, stack, 'admin-users ${body['action']} failed');
      return Err(UnexpectedFailure('$e'));
    }
  }
}

/// Without Supabase there is only the local owner.
class LocalAdminsRepository implements AdminsRepository {
  const LocalAdminsRepository();

  @override
  Future<Result<List<AdminUser>>> list() async => const Ok([LocalAuthRepository.owner]);

  @override
  Future<Result<void>> create({
    required String email,
    required String password,
    required String fullName,
    required Set<AdminPermission> permissions,
  }) async =>
      const Err(StorageFailure('needs Supabase'));

  @override
  Future<Result<void>> updatePermissions(String userId, Set<AdminPermission> permissions) async =>
      const Err(StorageFailure('needs Supabase'));

  @override
  Future<Result<void>> setPassword(String userId, String password) async =>
      const Err(StorageFailure('needs Supabase'));

  @override
  Future<Result<void>> delete(String userId) async => const Err(StorageFailure('needs Supabase'));
}
