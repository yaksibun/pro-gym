import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/app/auth/auth_cubit.dart';
import 'package:pro_gym/core/error/failure.dart';
import 'package:pro_gym/core/result/result.dart';
import 'package:pro_gym/features/auth/data/auth_repositories.dart';
import 'package:pro_gym/features/auth/domain/entities/admin_user.dart';
import 'package:pro_gym/features/auth/domain/repositories/auth_repository.dart';
import 'package:pro_gym/features/auth/domain/usecases/auth_usecases.dart';
import 'package:pro_gym/features/auth/presentation/login_cubit.dart';

const _owner = AdminUser(id: 'u1', fullName: 'Zal egasi', email: 'owner@x.uz', isSuper: true);

class _FakeAuth implements AuthRepository {
  AdminUser? session;
  final signedOutEvents = StreamController<void>.broadcast();

  @override
  Future<Result<AdminUser?>> currentAdmin() async => Ok(session);

  @override
  Future<Result<AdminUser>> signIn({required String email, required String password}) async {
    if (email == 'owner@x.uz' && password == 'secret') return Ok(session = _owner);
    if (email == 'guest@x.uz') return const Err(AuthFailure(AuthFailureReason.notAdmin));
    return const Err(AuthFailure(AuthFailureReason.invalidCredentials));
  }

  @override
  Future<Result<void>> signOut() async {
    session = null;
    return const Ok(null);
  }

  @override
  Stream<void> get signedOut => signedOutEvents.stream;
}

void main() {
  late _FakeAuth repo;

  AuthCubit authCubit() => AuthCubit(
        getCurrentAdmin: GetCurrentAdmin(repo),
        signOut: SignOut(repo),
        watchSignedOut: WatchSignedOut(repo),
      );

  setUp(() => repo = _FakeAuth());

  test('without a saved session the app asks to sign in', () async {
    final cubit = authCubit();
    expect(cubit.state, const AuthChecking());
    await cubit.start();
    expect(cubit.state, const AuthSignedOut());
    await cubit.close();
  });

  test('a saved session is restored, and signing out ends it', () async {
    repo.session = _owner;
    final cubit = authCubit();
    await cubit.start();
    expect(cubit.state, const AuthSignedIn(_owner));

    await cubit.signOut();
    expect(cubit.state, const AuthSignedOut());
    expect(repo.session, isNull);
    await cubit.close();
  });

  test('a session ended elsewhere (expired) signs the app out', () async {
    repo.session = _owner;
    final cubit = authCubit();
    await cubit.start();

    repo.signedOutEvents.add(null);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, const AuthSignedOut());
    await cubit.close();
  });

  group('LoginCubit', () {
    test('right password signs in', () async {
      final login = LoginCubit(SignIn(repo));
      await login.submit(email: ' owner@x.uz ', password: 'secret');
      expect(login.state.admin, _owner);
      await login.close();
    });

    test('wrong password and non-admin accounts explain why', () async {
      final login = LoginCubit(SignIn(repo));
      await login.submit(email: 'owner@x.uz', password: 'nope');
      expect(login.state.failure, const AuthFailure(AuthFailureReason.invalidCredentials));

      await login.submit(email: 'guest@x.uz', password: 'whatever');
      expect(login.state.failure, const AuthFailure(AuthFailureReason.notAdmin));
      await login.close();
    });

    test('empty fields are not sent', () async {
      final login = LoginCubit(SignIn(repo));
      await login.submit(email: '', password: '');
      expect(login.state.failure, isA<AuthFailure>());
      expect(repo.session, isNull);
      await login.close();
    });
  });

  test('permissions from the admins table', () {
    final admin = adminFromRow(
      {'user_id': 'u2', 'full_name': 'Aziza Mirzayeva', 'is_super': false, 'permissions': ['check_in', 'vip_sell', 'unknown']},
      email: 'aziza@x.uz',
    );
    expect(admin.can(AdminPermission.checkIn), isTrue);
    expect(admin.can(AdminPermission.vipSell), isTrue);
    expect(admin.can(AdminPermission.settingsEdit), isFalse);
    expect(_owner.can(AdminPermission.settingsEdit), isTrue, reason: 'super admin can do everything');
    expect(admin.initials, 'AM');
  });
}
