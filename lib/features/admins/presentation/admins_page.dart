import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/auth/auth_cubit.dart';
import '../../../app/di/injection.dart';
import '../../../core/error/failure.dart';
import '../../../core/l10n/l10n_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/initials_avatar.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/entities/admin_user.dart';
import 'admins_cubit.dart';

String permissionLabel(AppLocalizations l, AdminPermission p) => switch (p) {
      AdminPermission.checkIn => l.permCheckIn,
      AdminPermission.kiosk => l.permKiosk,
      AdminPermission.dailyPass => l.permDailyPass,
      AdminPermission.membersEdit => l.permMembersEdit,
      AdminPermission.vipSell => l.permVipSell,
      AdminPermission.paymentCancel => l.permPaymentCancel,
      AdminPermission.reportsView => l.permReportsView,
      AdminPermission.settingsEdit => l.permSettingsEdit,
    };

String _failureText(AppLocalizations l, Failure failure) => switch (failure) {
      ValidationFailure(reason: ValidationReason.nameRequired) => l.validationNameRequired,
      ValidationFailure(reason: ValidationReason.emailInvalid) => l.validationEmailInvalid,
      ValidationFailure(reason: ValidationReason.passwordShort) => l.validationPasswordShort,
      ValidationFailure(reason: ValidationReason.emailTaken) => l.validationEmailTaken,
      _ => l.errorGeneric,
    };

class AdminsPage extends StatelessWidget {
  const AdminsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AdminsCubit>()..load(),
      child: const _AdminsView(),
    );
  }
}

class _AdminsView extends StatelessWidget {
  const _AdminsView();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final me = context.select((AuthCubit c) => c.admin);
    return BlocConsumer<AdminsCubit, AdminsState>(
      listenWhen: (p, c) => c.failure != null && p.failure != c.failure,
      listener: (context, state) =>
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_failureText(l, state.failure!)))),
      builder: (context, state) {
        if (state.status == AdminsStatus.loading) return const Center(child: CircularProgressIndicator());
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Text(l.adminsTitle, style: Theme.of(context).textTheme.headlineMedium),
                FilledButton.icon(
                  onPressed: () => _showCreateDialog(context),
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: Text(l.addAdmin),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(l.adminsHint, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = constraints.maxWidth >= 900 ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final admin in state.admins)
                      SizedBox(width: cardWidth, child: _AdminCard(admin: admin, isMe: admin.id == me?.id)),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final cubit = context.read<AdminsCubit>();
    final created = await showDialog<bool>(context: context, builder: (_) => _CreateAdminDialog(cubit: cubit));
    if (created == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.adminCreated)));
    }
  }
}

class _AdminCard extends StatelessWidget {
  const _AdminCard({required this.admin, required this.isMe});

  final AdminUser admin;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<AdminsCubit>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                InitialsAvatar(
                  initials: admin.initials,
                  size: 44,
                  background: admin.isSuper ? AppColors.ink : AppColors.accent,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(admin.fullName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          if (isMe) StatusChip(label: l.adminYou, tone: StatusTone.info),
                        ],
                      ),
                      Text(
                        [admin.isSuper ? l.roleSuperAdmin : l.roleAdmin, ?admin.email].join(' · '),
                        style: const TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                if (!admin.isSuper)
                  PopupMenuButton<String>(
                    onSelected: (action) => action == 'password'
                        ? _setPassword(context, cubit)
                        : _delete(context, cubit),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'password', child: Text(l.setPassword)),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l.deleteAdmin, style: TextStyle(color: StatusTone.danger.fg)),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(),
            if (admin.isSuper)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.verified_user_outlined, color: StatusTone.success.fg),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l.adminAllPermissions, style: const TextStyle(fontWeight: FontWeight.w600))),
                  ],
                ),
              )
            else
              for (final p in AdminPermission.values)
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(permissionLabel(l, p), style: const TextStyle(fontSize: 14)),
                  value: admin.permissions.contains(p),
                  onChanged: (on) => cubit.togglePermission(admin, p, on),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _setPassword(BuildContext context, AdminsCubit cubit) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _PasswordDialog(onSave: (pw) => cubit.setPassword(admin.id, pw)),
    );
    if (changed == true) messenger.showSnackBar(SnackBar(content: Text(l.passwordChanged)));
  }

  Future<void> _delete(BuildContext context, AdminsCubit cubit) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteAdmin),
        content: Text(l.deleteAdminConfirm(admin.fullName)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: StatusTone.danger.fg),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final failure = await cubit.delete(admin.id);
    if (failure != null) messenger.showSnackBar(SnackBar(content: Text(_failureText(l, failure))));
  }
}

String _randomPassword() {
  const chars = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(10, (_) => chars[random.nextInt(chars.length)]).join();
}

class _CreateAdminDialog extends StatefulWidget {
  const _CreateAdminDialog({required this.cubit});

  final AdminsCubit cubit;

  @override
  State<_CreateAdminDialog> createState() => _CreateAdminDialogState();
}

class _CreateAdminDialogState extends State<_CreateAdminDialog> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController(text: _randomPassword());
  final Set<AdminPermission> _permissions = {...AdminsCubit.receptionPermissions};
  Failure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final failure = await widget.cubit.create(
      email: _email.text,
      password: _password.text,
      fullName: _name.text,
      permissions: _permissions,
    );
    if (!mounted) return;
    if (failure == null) return Navigator.of(context).pop(true);
    setState(() {
      _saving = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final failure = _failure;
    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 6, top: 12),
          child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
        );

    return AlertDialog(
      title: Text(l.addAdmin),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              label(l.fieldName),
              TextField(controller: _name, enabled: !_saving, textCapitalization: TextCapitalization.words),
              label(l.emailLabel),
              TextField(
                controller: _email,
                enabled: !_saving,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
              ),
              label(l.newPasswordLabel),
              TextField(
                controller: _password,
                enabled: !_saving,
                autocorrect: false,
                decoration: InputDecoration(
                  suffixIcon: IconButton(
                    tooltip: l.generatePassword,
                    onPressed: () => setState(() => _password.text = _randomPassword()),
                    icon: const Icon(Icons.refresh),
                  ),
                ),
              ),
              label(l.permissionsLabel),
              for (final p in AdminPermission.values)
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(permissionLabel(l, p), style: const TextStyle(fontSize: 14)),
                  value: _permissions.contains(p),
                  onChanged: _saving ? null : (on) => setState(() => on == true ? _permissions.add(p) : _permissions.remove(p)),
                ),
              if (failure != null) ...[
                const SizedBox(height: 8),
                Text(_failureText(l, failure), style: TextStyle(color: StatusTone.danger.fg, fontWeight: FontWeight.w600)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(false), child: Text(l.cancel)),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l.add),
        ),
      ],
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.onSave});

  final Future<Failure?> Function(String password) onSave;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _password = TextEditingController(text: _randomPassword());
  Failure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final failure = await widget.onSave(_password.text);
    if (!mounted) return;
    if (failure == null) return Navigator.of(context).pop(true);
    setState(() {
      _saving = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final failure = _failure;
    return AlertDialog(
      title: Text(l.setPassword),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _password,
              enabled: !_saving,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l.newPasswordLabel,
                errorText: failure == null ? null : _failureText(l, failure),
                suffixIcon: IconButton(
                  tooltip: l.generatePassword,
                  onPressed: () => setState(() => _password.text = _randomPassword()),
                  icon: const Icon(Icons.refresh),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(false), child: Text(l.cancel)),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l.memberSave)),
      ],
    );
  }
}
