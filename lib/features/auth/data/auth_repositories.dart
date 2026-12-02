import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/logging/app_talker.dart';
import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../domain/entities/admin_user.dart';
import '../domain/repositories/auth_repository.dart';

AdminUser adminFromRow(Map<String, dynamic> row, {String? email}) => AdminUser(
      id: row['user_id'] as String,
      fullName: row['full_name'] as String,
      email: email,
      isSuper: row['is_super'] as bool? ?? false,
      permissions: {
        for (final code in (row['permissions'] as List?) ?? const []) ?AdminPermission.fromCode(code as String),
      },
    );

/// Email + password accounts in Supabase Auth; only users listed in the
/// `admins` table may use the app.
class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._db);

  final SupabaseClient _db;

  @override
  Stream<void> get signedOut =>
      _db.auth.onAuthStateChange.where((s) => s.event == AuthChangeEvent.signedOut).map((_) {});

  @override
  Future<Result<AdminUser?>> currentAdmin() async {
    final user = _db.auth.currentUser;
    if (user == null || _db.auth.currentSession == null) return const Ok(null);
    final admin = await _loadAdmin(user);
    if (admin case Ok(value: null)) await _db.auth.signOut();
    return admin;
  }

  @override
  Future<Result<AdminUser>> signIn({required String email, required String password}) async {
    try {
      await _db.auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e, stack) {
      appTalker.handle(e, stack, 'Sign-in failed: ${e.statusCode} ${e.code}');
      final wrongPassword = e.code == 'invalid_credentials' || e.statusCode == '400';
      return Err(AuthFailure(wrongPassword ? AuthFailureReason.invalidCredentials : AuthFailureReason.network, e.message));
    } catch (e, stack) {
      appTalker.handle(e, stack, 'Sign-in failed');
      return Err(AuthFailure(AuthFailureReason.network, '$e'));
    }

    final admin = await _loadAdmin(_db.auth.currentUser!);
    switch (admin) {
      case Ok(value: final found?):
        appTalker.info('Signed in: ${found.fullName}${found.isSuper ? ' (super admin)' : ''}');
        return Ok(found);
      case Ok():
        await _db.auth.signOut();
        return const Err(AuthFailure(AuthFailureReason.notAdmin));
      case Err(:final failure):
        await _db.auth.signOut();
        return Err(failure);
    }
  }

  @override
  Future<Result<void>> signOut() => guard(() => _db.auth.signOut());

  Future<Result<AdminUser?>> _loadAdmin(User user) async {
    try {
      final row = await _db
          .from('admins')
          .select('user_id, full_name, is_super, permissions')
          .eq('user_id', user.id)
          .maybeSingle();
      return Ok(row == null ? null : adminFromRow(row, email: user.email));
    } on PostgrestException catch (e, stack) {
      appTalker.handle(e, stack, 'Loading admin failed: ${e.code}');
      // 42P01 / PGRST205: the tables are not there (schema.sql not run).
      final missing = e.code == '42P01' || e.code == 'PGRST205';
      return Err(AuthFailure(missing ? AuthFailureReason.schemaMissing : AuthFailureReason.network, e.message));
    } catch (e, stack) {
      appTalker.handle(e, stack, 'Loading admin failed');
      return Err(AuthFailure(AuthFailureReason.network, '$e'));
    }
  }
}

/// No Supabase: a single local owner is always signed in.
class LocalAuthRepository implements AuthRepository {
  const LocalAuthRepository();

  static const owner = AdminUser(id: 'local', fullName: 'Zal egasi', isSuper: true);

  @override
  Future<Result<AdminUser?>> currentAdmin() async => const Ok(owner);

  @override
  Future<Result<AdminUser>> signIn({required String email, required String password}) async => const Ok(owner);

  @override
  Future<Result<void>> signOut() async => const Ok(null);

  @override
  Stream<void> get signedOut => const Stream.empty();
}
