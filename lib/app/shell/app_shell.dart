import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/layout/breakpoints.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/initials_avatar.dart';
import '../../features/auth/domain/entities/admin_user.dart';
import '../auth/auth_cubit.dart';
import '../config.dart';
import '../../l10n/app_localizations.dart';
import '../locale/language_switch.dart';

class _Destination {
  const _Destination(this.branch, this.icon, this.label, {this.shortLabel});

  /// Index of the router's shell branch.
  final int branch;
  final IconData icon;
  final String label;
  final String? shortLabel;
}

/// Only what the signed-in admin may open (see the router's redirect).
List<_Destination> _destinations(AppLocalizations l, AdminUser? admin) => [
      _Destination(0, Icons.qr_code_scanner_rounded, l.navCheckIn),
      if (canOpenDashboard(admin)) _Destination(1, Icons.space_dashboard_outlined, l.navDashboard),
      _Destination(2, Icons.group_outlined, l.navMembers),
      _Destination(3, Icons.tune_rounded, l.navSchedule, shortLabel: l.navScheduleShort),
      if (canOpenAdmins(admin)) _Destination(4, Icons.shield_outlined, l.navAdmins),
    ];

bool canOpenDashboard(AdminUser? admin) => admin?.can(AdminPermission.reportsView) ?? false;

bool canOpenAdmins(AdminUser? admin) => admin?.isSuper ?? false;

/// Desktop: dark sidebar. Tablet: dark top bar with tabs. Phone: bottom bar.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final admin = context.select((AuthCubit c) => c.admin);
    final destinations = _destinations(context.l10n, admin);
    final selected = destinations.indexWhere((d) => d.branch == navigationShell.currentIndex).clamp(0, destinations.length - 1);
    void go(int i) {
      final branch = destinations[i].branch;
      navigationShell.goBranch(branch, initialLocation: branch == navigationShell.currentIndex);
    }

    // Without Supabase keys nothing is saved: say so on every screen.
    final Widget content = AppConfig.hasSupabase
        ? navigationShell
        : Column(children: [const _OfflineBanner(), Expanded(child: navigationShell)]);

    return switch (context.screenSize) {
      ScreenSize.expanded => Scaffold(
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Sidebar(destinations: destinations, selected: selected, onSelect: go),
              Expanded(child: content),
            ],
          ),
        ),
      ScreenSize.medium => Scaffold(
          body: Column(
            children: [
              _TopBar(destinations: destinations, selected: selected, onSelect: go),
              Expanded(child: content),
            ],
          ),
        ),
      ScreenSize.compact => Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.ink,
            foregroundColor: AppColors.onDark,
            titleSpacing: 16,
            title: const BrandLogo(),
            actions: const [LanguageSwitch(), _SignOutButton(), SizedBox(width: 4)],
          ),
          body: content,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selected,
            onDestinationSelected: go,
            destinations: [
              for (final d in destinations)
                NavigationDestination(icon: Icon(d.icon), label: d.shortLabel ?? d.label),
            ],
          ),
        ),
    };
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.destinations, required this.selected, required this.onSelect});

  final List<_Destination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      color: AppColors.ink,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: BrandLogo()),
            const SizedBox(height: 28),
            for (final (i, d) in destinations.indexed) ...[
              _NavItem(destination: d, selected: i == selected, onTap: () => onSelect(i)),
              const SizedBox(height: 4),
            ],
            const Spacer(),
            const LanguageSwitch(expanded: true),
            const SizedBox(height: 12),
            const _AdminCard(),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.destination, required this.selected, required this.onTap});

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : const Color(0xFFC9CDD6);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                const SizedBox(width: 12),
                Icon(destination.icon, color: fg, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.destinations, required this.selected, required this.onSelect});

  final List<_Destination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              const SizedBox(width: 24),
              const BrandLogo(),
              const SizedBox(width: 24),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: AppColors.dark2, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        for (final (i, d) in destinations.indexed)
                          _Tab(label: d.shortLabel ?? d.label, selected: i == selected, onTap: () => onSelect(i)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              const LanguageSwitch(),
              const SizedBox(width: 8),
              const _SignOutButton(),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.onDark : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.ink : AppColors.onDark,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Who is signed in, with a sign-out button (desktop sidebar).
class _AdminCard extends StatelessWidget {
  const _AdminCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final admin = context.select((AuthCubit c) => c.admin);
    if (admin == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 2, 6),
      decoration: BoxDecoration(color: AppColors.dark1, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          InitialsAvatar(
            initials: admin.initials,
            size: 36,
            background: AppColors.onDark,
            foreground: AppColors.ink,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  admin.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.onDark, fontSize: 14, fontWeight: FontWeight.w600),
                ),
                Text(
                  admin.isSuper ? l.roleSuperAdmin : l.roleAdmin,
                  style: const TextStyle(color: AppColors.onDarkMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const _SignOutButton(),
        ],
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton();

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: context.l10n.signOut,
        color: AppColors.onDarkMuted,
        onPressed: () => context.read<AuthCubit>().signOut(),
        icon: const Icon(Icons.logout),
      );
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) => Material(
        color: StatusTone.warning.bg,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.cloud_off_rounded, color: StatusTone.warning.fg, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.offlineBanner,
                  style: TextStyle(color: StatusTone.warning.strong, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      );
}
