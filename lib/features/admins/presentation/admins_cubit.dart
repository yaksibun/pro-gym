import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../../auth/domain/entities/admin_user.dart';
import '../domain/admins_repository.dart';

enum AdminsStatus { loading, ready, failure }

class AdminsState extends Equatable {
  const AdminsState({this.status = AdminsStatus.loading, this.admins = const [], this.failure});

  final AdminsStatus status;
  final List<AdminUser> admins;

  /// Last action that failed (shown as a message).
  final Failure? failure;

  @override
  List<Object?> get props => [status, admins, failure];
}

class AdminsCubit extends Cubit<AdminsState> {
  AdminsCubit({
    required this._list,
    required this._create,
    required this._updatePermissions,
    required this._setPassword,
    required this._delete,
  }) : super(const AdminsState());

  final ListAdmins _list;
  final CreateAdmin _create;
  final UpdateAdminPermissions _updatePermissions;
  final SetAdminPassword _setPassword;
  final DeleteAdmin _delete;

  /// What a new receptionist gets unless changed in the dialog.
  static const receptionPermissions = {
    AdminPermission.checkIn,
    AdminPermission.kiosk,
    AdminPermission.dailyPass,
    AdminPermission.membersEdit,
    AdminPermission.vipSell,
  };

  Future<void> load() async {
    final result = await _list();
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(AdminsState(status: AdminsStatus.failure, admins: state.admins, failure: failure)),
      ok: (admins) => emit(AdminsState(status: AdminsStatus.ready, admins: admins)),
    );
  }

  /// Shows the change at once and rolls it back if saving fails.
  Future<void> togglePermission(AdminUser admin, AdminPermission permission, bool on) async {
    final permissions = {...admin.permissions};
    on ? permissions.add(permission) : permissions.remove(permission);
    final previous = state.admins;
    emit(AdminsState(
      status: state.status,
      admins: [
        for (final a in previous)
          a.id == admin.id
              ? AdminUser(id: a.id, fullName: a.fullName, email: a.email, isSuper: a.isSuper, permissions: permissions)
              : a,
      ],
    ));
    final result = await _updatePermissions(admin.id, permissions);
    if (isClosed) return;
    if (result case Err(:final failure)) emit(AdminsState(status: state.status, admins: previous, failure: failure));
  }

  Future<Failure?> create({
    required String email,
    required String password,
    required String fullName,
    required Set<AdminPermission> permissions,
  }) async {
    final result = await _create(email: email, password: password, fullName: fullName, permissions: permissions);
    if (result case Err(:final failure)) return failure;
    await load();
    return null;
  }

  Future<Failure?> setPassword(String userId, String password) async {
    final result = await _setPassword(userId, password);
    return result is Err<void> ? result.failure : null;
  }

  Future<Failure?> delete(String userId) async {
    final result = await _delete(userId);
    if (result case Err(:final failure)) return failure;
    await load();
    return null;
  }
}
