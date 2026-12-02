import 'package:equatable/equatable.dart';

/// What an admin may do. [code] matches `admins.permissions` in the database.
enum AdminPermission {
  checkIn('check_in'),
  kiosk('kiosk'),
  dailyPass('daily_pass'),
  membersEdit('members_edit'),
  vipSell('vip_sell'),
  paymentCancel('payment_cancel'),
  reportsView('reports_view'),
  settingsEdit('settings_edit');

  const AdminPermission(this.code);

  final String code;

  static AdminPermission? fromCode(String code) {
    for (final p in values) {
      if (p.code == code) return p;
    }
    return null;
  }
}

/// The staff member who is signed in.
class AdminUser extends Equatable {
  const AdminUser({
    required this.id,
    required this.fullName,
    this.email,
    this.isSuper = false,
    this.permissions = const {},
  });

  final String id;
  final String fullName;
  final String? email;

  /// The gym owner: every permission, manages other admins.
  final bool isSuper;
  final Set<AdminPermission> permissions;

  bool can(AdminPermission permission) => isSuper || permissions.contains(permission);

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    String first(String s) => String.fromCharCode(s.runes.first);
    return (first(parts.first) + (parts.length > 1 ? first(parts[1]) : '')).toUpperCase();
  }

  @override
  List<Object?> get props => [id, fullName, email, isSuper, permissions];
}
