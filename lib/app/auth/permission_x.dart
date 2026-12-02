import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/domain/entities/admin_user.dart';
import 'auth_cubit.dart';

extension PermissionX on BuildContext {
  /// Whether the signed-in admin may do this. Buttons for actions the admin
  /// may not do are hidden; the database refuses them anyway (RLS).
  bool can(AdminPermission permission) => select((AuthCubit c) => c.admin?.can(permission) ?? false);
}
